# Member API and web server (app.multitecua.com, api.multitecua.com)

One image (root `Dockerfile`), two Cloud Run services:

| Host | Service | `MT_AUTH_MODE` | Who | Serves |
|---|---|---|---|---|
| `app.multitecua.com` | `mt-app`, behind Google IAP | `iap` (default) | browsers | web build at `/`, API at `/api/v1/*` |
| `api.multitecua.com` | `mt-api`, public, no IAP | `firebase` | Android/iOS apps | API at `/api/v1/*` and `/salud` only |

Python 3.12, FastAPI, uvicorn. The `app` build rolls each image out to both
(ADR 0117 and 0118 in quantumpc-management-agent).

## Deploy and rollback (audit R4 security 2)

A push to `main` runs the `mt-app` trigger as its own `mt-app-build-sa`. It
builds `app:<short sha>`, pushes it, and deploys **the digest it just pushed**
to both services: `…/mt-app/app:<sha>@sha256:<digest>`. Cloud Run pulls the
digest; the tag is there so a revision still names its commit.
(`multitec-terrafrom`, `digest_deploy: true` on the `app` build.)

- The `mt-app` registry has **immutable tags**, and only `mt-app-build-sa`
  writes to it. The shared `run-cloudbuild-sa`, which builds 15 other
  repositories, can still push a *new* tag (project-wide role), but it cannot
  move an existing one, and nothing deploys a tag.
- No `:latest` is pushed any more. The old `app:latest` is a stale image from
  before this change: never deploy it.
- **Roll back by revision**, which is pinned to its digest:
  `gcloud run services update-traffic mt-app --region europe-west1 --to-revisions <revision>=100`
  (and the same for `mt-api`). Or deploy by digest:
  `--image …/mt-app/app@sha256:<digest>`. Never `--image …/app:<sha>`.
- **How far back a rollback can go** (audit R5 security 2026-11-30): only to a
  revision whose image is still in the registry. Cloud Run keeps its own copy
  of an image only while a revision *serves*, and a revision you roll back to
  serves nothing until you move the traffic. The `mt-app` registry keeps the
  20 newest images and every image younger than 30 days (`artifact_cleanup`
  on the `app` service in `multitec-terrafrom`); older ones are deleted. So
  check before you roll back:

  ```sh
  d=$(gcloud run revisions describe <revision> --project multitecweb \
        --region europe-west1 \
        --format='value(status.imageDigest)')
  gcloud artifacts docker images list \
    europe-west1-docker.pkg.dev/multitecweb/mt-app/app --project multitecweb \
    --format='value(version)' | grep -qx "${d#*@}" && echo ok || echo GONE
  ```

  `GONE`: do not move traffic there. Revert the bad commit and push instead.
- **Re-running a build of the same commit fails at the push** (the tag exists
  and cannot move). To redeploy, roll back by revision, or push a new commit.
- Check what runs: `gcloud run services describe mt-app --region europe-west1
  --format='value(spec.template.spec.containers[0].image)'` shows the commit
  and the digest. The digest must equal
  `gcloud artifacts docker images describe …/mt-app/app:<sha> --format='value(image_summary.digest)'`.

## Identity on api.multitecua.com (`MT_AUTH_MODE=firebase`)

Only `Authorization: Bearer <Firebase ID token>` of `FIREBASE_PROJECT_ID`
(`multitecweb`). `FirebaseVerifier` checks: RS256 only; signature with Google's
securetoken keys (cached, refetched hourly, last good keys kept); `aud` = the
project; `iss` = `https://securetoken.google.com/<project>`; `exp`, `iat`,
`auth_time` (10 s skew); a `sub`; `email_verified` literally `true`; the email
is exactly `<local>@multitecua.com` (a constant, not configurable);
`firebase.sign_in_provider` is `google.com` (the same project has
email/password users for icaroRS: they never count).

- An `X-Goog-IAP-JWT-Assertion` on this host refuses the request (no IAP in
  front: the caller wrote it).
- Every failure is the same `401 {"code":"unauthenticated"}`.
- Web files are not served: any non-API path is JSON 404.
- Rate limit per Firebase uid: 120/min, burst 60, per instance; `429
  {"code":"rate_limited"}`.
- `GET /api/v1/events/<id>/image` needs no token here (a phone's image widget
  sends none; the photos are public and only those named in events.json are
  served), under one shared anonymous limit (600/min).
- Without `FIREBASE_PROJECT_ID` every personal call is 401. With
  `MT_INSECURE_FAKE_IAP` the server refuses to start in this mode.
- **Known accounts only** (audit R2 security 3). Firebase tokens carry no
  Workspace `hd`, so a consumer Google account holding an `@multitecua.com`
  address that is not a Workspace user would pass every token check. Past the
  token, the email must also be a row in `member-membership` or
  `member-subscription`, or be in `ADMINS_FILE`; anything else is
  `403 {"code":"not_member"}` on every personal path (the anonymous event
  photos and `/salud` are not affected). When the feeds cannot be read the
  token alone decides (the caller still sees only their own address's data).
  A brand-new member is let in once the house's next feed run lists them.
  The phone app (M-18) shows such an account the visitor screens: `/me` stands
  for a visitor with no features, no application, no Claude accounts
  (`add_blocked: not_member`); any other path's error card says the account is
  not on the member list yet instead of "Prohibido".

## Identity on app.multitecua.com (`MT_AUTH_MODE=iap`)

`Authorization` is never read for identity here. Every personal endpoint reads the email ONLY from the signed
`X-Goog-IAP-JWT-Assertion` (ES256, Google IAP keys, audience `IAP_AUDIENCE`,
issuer `https://cloud.google.com/iap`). The plain
`X-Goog-Authenticated-User-Email` header, query strings and bodies are never
read for identity. Without `IAP_AUDIENCE` every personal call answers 401.

`MT_INSECURE_FAKE_IAP=1` accepts `fake:<email>` for local smoke tests only;
the server refuses to start with it when `K_SERVICE` is set (Cloud Run).

**Writes from another site are refused** (audit R2 security 1, CSRF). The
browser adds the IAP cookie by itself, and a hostile page's
`<form method="post">` is a "simple" request that CORS never checks first.
So, on this host only, every non-GET `/api/` request is `403
{"code":"forbidden"}`, before identity and before any Stripe call, when:

- `Sec-Fetch-Site` is present and is not `same-origin` (every current
  browser sends it), or
- there is no `Sec-Fetch-Site` and `Origin` is present and is neither this
  host nor `PUBLIC_BASE_URL`.

A request with neither header is not from a browser page (curl, the house
service account) and passes. A request body must also be sent as
`Content-Type: application/json` (an HTML form cannot send that), else 400
`bad_request`; an empty body needs no type. The app's own requests are
same-origin and already send JSON, so nothing changes for it.

## Environment

| Variable | What | Needed |
|---|---|---|
| `MT_AUTH_MODE` | `iap` (default) or `firebase`; anything else refuses to start | no |
| `IAP_AUDIENCE` | `/projects/<number>/locations/<region>/services/app` | iap mode |
| `FIREBASE_PROJECT_ID` | `multitecweb` | firebase mode |
| `FEED_DIR` | read-only mount of `gs://mt-portal-feeds` (the portal's bundles, written by `qpc-portal-feed --to gcs`) | yes (primary feed source) |
| `ADMINS_FILE` | the portal's `admins.json` (`{"members": [...]}`), the same GCS volume the portal mounts; decides role `junta` | for the board tab |
| `STRIPE_SECRET_KEY` | secret `claude-seats-stripe-key` today; a dedicated restricted key `mt-app-member` is the target (Customers read, Subscriptions write, Invoices read, Customer portal write, Prices and Products read). With a key that only reads subscriptions, cancel and resume open Stripe's portal instead (see below) | for live billing |
| `PUBLIC_BASE_URL` | default `https://app.multitecua.com` (billing portal return) | no |
| `EVENTS_URL`, `EVENTS_FALLBACK_URL` | multiweb `i18n/events.json`. Default: GitHub raw of MultiWeb (200); `multitecua.com/i18n/events.json` is 404, so it is no longer tried. No fallback by default | no |
| `MT_FEATURE_<NAME>` | `1`/`0` to switch an action on or off (see below) | no |

## Endpoints and sources

| Endpoint | Source |
|---|---|
| `GET /salud` | nothing external |
| `GET /api/v1/me` | feeds `member-membership`, `member-subscription` (row keyed by the email, case-insensitive, like the portal's `/feed/me`), `ADMINS_FILE`; `features` per caller |
| `GET /api/v1/membership` | live Stripe (product `prod_TL62rjjzyfFv4c`, ADR 0059), degrading to the feed's copy |
| `GET /api/v1/membership/application`, `/cancel-info` | feeds |
| `POST /api/v1/membership/cancel`, `/resume` | Stripe `cancel_at_period_end` on the caller's own membership subscription |
| `POST /api/v1/membership/portal` | Stripe billing portal session for the caller's own customer |
| `POST /api/v1/membership/renew` | the portal's renewal link (`renovarUrl` from the feed, n8n keeps the paid days) or the Payment Link; 409 when a live subscription exists |
| `POST /api/v1/membership/join` | the membership Payment Link, visitors only |
| `GET /api/v1/claude/seat` | Stripe, the same reads as claude-seats (Customer by email, seat prices, capacity 150) |
| `POST /api/v1/claude/seat/subscribe` | claude-seats' own page (it owns the Checkout) |
| `POST /api/v1/claude/seat/cancel`, `/resume` | Stripe `cancel_at_period_end` on the caller's own seat |
| `POST /api/v1/claude/seat/portal` | Stripe billing portal for the customer that pays the caller's seat (often not the membership's customer); gated by `seat_portal` |
| `GET /api/v1/minecraft` | feeds `minecraft`, `member-minecraft`; changes on minecraft.multitecua.com |
| `GET /api/v1/events` | multiweb events JSON (see "Events" below); `?include=tentative` adds provisional and month-only events |
| `GET /api/v1/events/<id>/image` | the photo of a listed event, fetched from multitecua.com and served from this origin (CORS-safe), cached; only images named in events.json |
| `GET /api/v1/links` | `app/data/links.json` (board links only for junta) |
| `GET /api/v1/notifications` | the caller's fee and the next 7 days of agenda |
| `GET /api/v1/junta/*` | aggregates only, 403 unless junta |

Ownership on writes: a Stripe customer counts as the caller's only when its
`email`, `metadata.multitec_email` or `description` equals the verified email,
or it is the `stripeCliente` the house join put in the caller's own feed row.
The subscription is re-read right before the write and its customer checked
again.

## API shapes added in audit round 1 (all backward compatible)

The app (lane F2) reads every new field as optional.

- `POST /membership/cancel`, `/membership/resume`, `/claude/seat/cancel`,
  `/claude/seat/resume`: on success the old body plus `"action": "done"`.
  When Stripe refuses the write for lack of permission (HTTP 403,
  `stripe.PermissionError`, e.g. a restricted key with Subscriptions: read),
  200 `{"action": "redirect", "url": "https://billing.stripe.com/..."}`: a
  portal session for the caller's OWN customer, on the `subscription_cancel`
  flow of that subscription for a cancel, the plain portal for a resume. The
  ownership check on the fresh copy runs before either path. Any other Stripe
  failure stays 503 `billing_unavailable`.
- `GET /claude/seat`: `tiers: {standard|premium: {price_cents, currency, available}}`
  and `prices: {standard, premium}` (cents), read from the two seat prices
  claude-seats charges, cached 10 min. `null` when a price cannot be read: the
  app then shows no amount.
- `GET /membership`: `invoices_unavailable: true` when the receipts could not
  be read (the production key gets 403 on invoices today), so the app must not
  say "no payments".
- `GET /events`: `all_day` per event. For all-day events `starts_at` stays
  `YYYY-MM-DDT00:00` and `ends_at` is the LAST day (inclusive) at `T23:59`.
  `attendees_count`, `attending` and `free` are `null` (unknown: RSVP is on
  the event page). `image_url` is the relative `/api/v1/events/<id>/image`.
- `GET /links`, `/junta/services`, `/notifications`: the language comes from
  `?lang=` then `Accept-Language` (`en*` = English, anything else Spanish).
  Same keys, translated values (`title_en`/`description_en` in
  `app/data/links.json`).
- `GET /junta/summary`: `seats_used` is the seats-in-use count below, plus
  `seats_source: "stripe" | "feed" | null`.
- Any body that is not JSON: 400 `{"code": "bad_request"}`, and only after
  the caller is identified (401 first). No framework detail is echoed.

## Claude accounts, several per member (design round D3)

| Endpoint | Answer |
|---|---|
| `GET /claude/seats` | Every seat subscription of the caller's own Stripe customers, the espacio of each, what a new account would cost, and whether one can be added. Field names are in `docs/redesign/mockups-v2/DESIGN-V2.md`. |
| `POST /claude/seats` `{tier}` | `{"checkout_url": "https://claude.multitecua.com/?lang=es&tier=<tier>"}` (the tier rides along and claude-seats preselects that card, claude-seats 1766f0e; the app adds `tier` itself if an older server leaves it out). Tier must be `standard` or `premium` (400 `bad_request`). 403 `not_member`; 409 `all_workspaces_taken`, `programme_full`, `no_workspace`. claude-seats owns the Checkout and picks the espacio with the same rule. Feature `seat_request`. |
| `POST /claude/seats/{id}/cancel` | `{action, access_until}`. Cancels at period end, the other accounts are untouched. Feature `seat_cancel`. |
| `POST /claude/seats/{id}/resume` | `{action, state}`. 409 `already_ended` once `access_until` has come. Feature `seat_resume`. |
| `POST /claude/seats/{id}/portal` | `{url}` of Stripe's billing portal for that subscription's customer. Feature `seat_portal`. |

The old `/claude/seat*` endpoints keep working until the app stops calling them.

- **Ownership.** A seat is the caller's when its customer is one of theirs and
  `metadata.member_email`, if present, is their email. `{id}` must match
  `^sub_[A-Za-z0-9]{1,64}$` (checked before any Stripe call) and be one of the
  caller's own seats, re-read from Stripe. Malformed, unknown and someone
  else's id all give the same `404 {"code":"no_seat"}`. Writes re-check the
  customer and the metadata email on a fresh copy, and fall back to the
  billing portal on a Stripe 403, as the membership does.
- **Tier** follows claude-seats `tier_for_refs`: the price paid, then the
  product, then `metadata.seat_tier`, then Premium.
- **Espacio** is `metadata.org_uuid` looked up in the registry in
  `app/seatlogic.py` (copy of claude-seats `workspaces.DEFAULT_ORGS`).
  Missing or unknown means main (MultitecUA).
- **State.** `past_due` for Stripe `past_due` and `unpaid`
  (`payment_failed_at` is the date of the newest open invoice, or the period
  start when invoices cannot be read; `amount_due_cents` only when known).
  `cancelling` when `cancel_at_period_end`: `next_charge` is null and
  `access_until` is the day before the charge (ADR 0037). `requested` is a
  rule of this server, because claude-seats' request state lives in its
  Firestore and cannot be read here: **the subscription is active or
  trialing, was created less than 24 hours ago, and its metadata has no
  `seat_assigned`.** Everything else is `active`.
- **Card** is null unless Stripe sent the default card expanded (it does not
  today: no extra calls).
- `month_total_cents` and `upcoming` leave out cancelling seats. A past_due
  seat adds a first entry dated `payment_failed_at` with `"due": true`.
- **Where a new account goes** is claude-seats `choose_workspace` with multiple
  espacios on: the first one, in order, where the member has no seat, is not
  in the mirror's `members_sha256` and has a charge day. `add_blocked` is
  `not_member`, else `all_workspaces_taken` or `no_workspace`, else
  `programme_full` (that order). `add_frees_on` is the earliest
  `access_until` of a cancelling seat. `first_charge` uses claude-seats
  `first_charge_plan` with Madrid today and the target espacio's day.
- **Feed `claude-workspaces`** (house bundle `app.json`), read for the
  espacio day and who is already inside:
  `{"workspaces": [{"key": "main", "uuid": "...", "name": "MultitecUA",
  "order": 1, "next_charge_at": "2026-12-26T07:16:40Z" | null,
  "members_sha256": ["<sha256 of lowercase email>", ...]}]}`. Matched to the
  registry by `uuid`. Main is always sold with day 28. Another espacio needs
  a readable `next_charge_at` (its day); without the feed, or without a date,
  it is not for sale (`no_workspace`).
  `scripts/check-seatlogic-against-claude-seats.py` compares the ported rules
  with the real claude-seats modules.

## Member photo

`/me` carries `name`, `photo` (`{"url": "/api/v1/me/photo?v=<v>", "has_photo":
true}` or `{"url": null, "has_photo": false}`) and `change_photo_url`
(`https://myaccount.google.com/personal-info`), for members and visitors.

Source: feed `member-photo` in the same bundle,
`{"<lowercase email>": {"url": "https://lh3.googleusercontent.com/...", "v":
"<8 hex>"}}`, read with the same row rule as the other member feeds.

`GET /me/photo` serves the verified caller's photo and nothing else: no
email or id parameter is read (a `v` in the query only busts the app's
cache). It works on both hosts and is personal (401 without identity). The
server fetches the feed URL itself, and refuses anything but `https://` on a
host ending `.googleusercontent.com` (default port, no credentials, every
redirect hop checked again). 5 s timeout, 512 KB at most, content type
`image/jpeg|png|webp|gif`. A URL ending `=s<number>` or `=s<number>-c` is
asked as `=s192-c`; other URLs are fetched as they are. Answers are cached in
memory per (email, `v`) for 1 hour, 200 entries (a failure for 60 s). The
response has `Cache-Control: private, max-age=86400` and `X-Content-Type-Options:
nosniff`. No photo, or a failed fetch: `404 {"code":"no_photo"}`. The URL and
the email are never logged.

## Seats in use: one definition

Stripe subscriptions on either seat price (`SEAT_PRICES`) whose status still
holds the seat: `active`, `trialing`, `past_due`, `unpaid` (claude-seats
`seats.py`). A `past_due` seat keeps its place until Stripe gives up, so it
counts. `/claude/seat` shows `capacity.free = 150 - that`, and the board's
`seats_used` is the same number (`MemberService.seats_in_use`). Only when
Stripe cannot be read do both fall back to the hourly claude-seats feed
(`usuarios`, people).

## Dates

Every date a member reads is a Madrid calendar date: Stripe timestamps
(`next_charge`, `ends_on`, `access_until`, `started_at`, receipts) are cut in
`Europe/Madrid`, and so is "today" for `renew_keeps_days`. Event times are
Madrid wall-clock as multiweb writes them.

## Events

Only events that have not ended are listed (in progress and upcoming,
ascending); the filter runs on every request, so a cached copy never brings a
past event back. A date without a time is all-day; an end date is inclusive.
An event without an end is over when its start day is over.

Every event carries `tentative` (bool) and `date_precision` (`"day"` or
`"month"`). By default the list is what it always was: confirmed events with
a day. With `?include=tentative` (audit R2 functional 5) it also has:

- provisional events (`"tentative": true` in multiweb, shown there as "por
  confirmar"), with the date as published;
- month-only events (`"start": "2027-01"`): `date_precision: "month"`,
  `all_day: true`, `starts_at` the 1st at `T00:00`, `ends_at` the last day of
  the month at `T23:59`; listed until that month is over.

All in one list, ascending by `starts_at`. The app should label both "Fecha
por confirmar" (no time, no calendar button). `/notifications` never
announces them. Their photos are served like any listed event's. The JSON is cached
5 min; an old copy is served at once while ONE background refresh runs, and a
failed refresh is not retried for 60 s, so a source that is down never makes a
request (events, notifications) wait. Only a cold start waits, at most 2.5 s
per source.

## Logging

No personal data in logs. `httpx`, `httpcore` and `stripe` are held at
WARNING (they log every request URL, and Stripe URLs carry the member's email
and customer ids). Stripe errors are logged by error type only (the
stripe-python names: `PermissionError`, `APIConnectionError`…), never
Stripe's message. uvicorn runs with `--no-access-log`: Cloud Run's own request
log already records every request, and uvicorn's copy kept the query string. Test:
`tests/test_stripe_http.py::test_no_email_or_stripe_id_in_logs`.

## Web serving

- Paths without a dot (`/fee/manage`) get `index.html`: they are app routes.
  Missing files with an extension are 404; unknown `/api/*` is JSON 404.
- The Dockerfile writes a `.gz` copy of every compressible file; it is sent
  with `Content-Encoding: gzip` and `Vary: Accept-Encoding` when accepted.
- Full CSP (`app/main.py` `CSP`): `'self'` plus exactly what the Flutter
  CanvasKit build needs (`'wasm-unsafe-eval'`, inline styles, `blob:`/`data:`
  images and workers, `fonts.gstatic.com` fallback fonts). It allows
  nothing from `accounts.google.com` (M-10: the IAP build loads no Google
  sign-in script).
- IAP keys: refetched hourly outside the lock; on a failed fetch the last
  good keys stay in use and the next try is in 60 s; a forced refetch (unknown
  key id) is also limited to one per 60 s. With no keys at all: 401.

## Actions and flags

On: `portal`, `cancel`, `resume`, `renew`, `join`, `seat_request`,
`seat_cancel`, `seat_resume`, `seat_portal`. Off (no source or API yet, the app hides the
button): `waitlist`, `minecraft_allow` (link to minecraft.multitecua.com),
`rsvp` (events link out), `junta_decide`. `renew_keeps_days` is per member:
true only with a valid personal renewal link.

## Stripe client

`StripeBilling` speaks Stripe's HTTP API with httpx, pinned to API version
`2024-12-18.acacia` (the one stripe-python 11.4.1 used). Not the SDK: its
import took 2 s of CPU at every cold start. One retry on a lost connection,
409, 429 and 5xx (writes keep their idempotency key, so a retry is a replay).
HTTP 403 is `BillingForbidden`; any other failure `BillingUnavailable`.

- A 403 on invoices is remembered for an hour (the production key cannot
  read them; asking on every `/membership` cost about 1 s).
- Seats in use: the eight Stripe lists run side by side. The count is fresh
  for 60 s; up to 10 min old it is answered at once while one background
  refresh runs.
- Seat prices: cached 10 min.

## Cold start

Scale to zero, no minimum instance (`min_instances: 1` with `cpu_idle` would
cost about 9 EUR a month for one idle instance of 1 vCPU and 512 MiB, over
the 3 EUR budget). What keeps the first request short instead:

- no Stripe SDK (above); `uvicorn` without the `[standard]` extras it never
  uses (websockets, watchfiles, PyYAML, dotenv); no pip in the image;
  bytecode compiled at build time;
- no network at import time; at startup ONE background thread imports the
  JWT library, fetches the signing keys, reads the feeds and the admins file,
  and loads the events, so the first request finds them ready;
- the feeds directory is read once per minute for every feed (it was one full
  read of the GCS mount per feed name, five or six for a cold `/me`);
- Cloud Run: startup CPU boost, startup probe every second (Terraform).

## Tests

```bash
docker build -t mt-app-server-test -f server/Dockerfile.test server
docker run --rm -v $PWD/server:/s mt-app-server-test python -m pytest -q
(cd server && sh scripts/prove-negative-controls.sh)   # each guard broken in turn must fail tests
docker run --rm -v $PWD/server:/r python:3.12-slim sh -c \
  "pip install -q pip-audit && pip-audit -r /r/requirements.txt -r /r/requirements-dev.txt"
```

`tests/fake_stripe.py` is a fake Stripe HTTP server for the real
`StripeBilling` client: it honours idempotency keys (a reused key replays the
saved response), answers 403 like a restricted key, and records portal
sessions.

## Live check of api.multitecua.com with real Firebase tokens

`scripts/e2e-api-host.py` (Sergio's interactive gcloud only, never a cron): creates a
throw-away `m6-e2e-<random>@multitecua.com` user in multitecweb's Identity Platform
(email verified, password provider), signs it in for a REAL ID token, checks the live
host refuses it (provider is not Google) along with no token, a tampered signature and an
IAP header, checks the web files are not served, and, with `--local-image`, that the
real image accepts the genuine token past identity when the test alone widens the
provider list. The user is deleted at the end. No token is printed.

```bash
KEY=$(gcloud services api-keys get-key-string \
  projects/882854291514/locations/global/keys/89977bd8-183c-4dfd-8fab-cd1d0d991271 --format='value(keyString)')
python3 -I server/scripts/e2e-api-host.py --api-key "$KEY" \
  --local-image europe-west1-docker.pkg.dev/multitecweb/mt-app/app:<sha>
```

## Local smoke test of the image

```bash
docker build -t mt-app .
docker run --rm -p 8080:8080 -e MT_INSECURE_FAKE_IAP=1 mt-app
curl -s localhost:8080/salud
curl -s -H 'X-Goog-IAP-JWT-Assertion: fake:someone@multitecua.com' localhost:8080/api/v1/me
```

# Member API and web server (app.multitecua.com, api.multitecua.com)

One image (root `Dockerfile`), two Cloud Run services:

| Host | Service | `MT_AUTH_MODE` | Who | Serves |
|---|---|---|---|---|
| `app.multitecua.com` | `mt-app`, behind Google IAP | `iap` (default) | browsers | web build at `/`, API at `/api/v1/*` |
| `api.multitecua.com` | `mt-api`, public, no IAP | `firebase` | Android/iOS apps | API at `/api/v1/*` and `/salud` only |

Python 3.12, FastAPI, uvicorn. The `app` build rolls each image out to both
(ADR 0117 and 0118 in quantumpc-management-agent).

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

## Identity on app.multitecua.com (`MT_AUTH_MODE=iap`)

`Authorization` is never read for identity here. Every personal endpoint reads the email ONLY from the signed
`X-Goog-IAP-JWT-Assertion` (ES256, Google IAP keys, audience `IAP_AUDIENCE`,
issuer `https://cloud.google.com/iap`). The plain
`X-Goog-Authenticated-User-Email` header, query strings and bodies are never
read for identity. Without `IAP_AUDIENCE` every personal call answers 401.

`MT_INSECURE_FAKE_IAP=1` accepts `fake:<email>` for local smoke tests only;
the server refuses to start with it when `K_SERVICE` is set (Cloud Run).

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
| `GET /api/v1/events` | multiweb events JSON (see "Events" below) |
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
An event without an end is over when its start day is over. Entries without a
day (`"2027-01"`) are skipped and counted in the log. The JSON is cached
5 min; an old copy is served at once while ONE background refresh runs, and a
failed refresh is not retried for 60 s, so a source that is down never makes a
request (events, notifications) wait. Only a cold start waits, at most 2.5 s
per source.

## Logging

No personal data in logs. `httpx`, `httpcore` and `stripe` are held at
WARNING (they log every request URL, and Stripe URLs carry the member's email
and customer ids). Stripe errors are logged by exception type only. Test:
`tests/test_stripe_http.py::test_no_email_or_stripe_id_in_logs`.

## Web serving

- Paths without a dot (`/fee/manage`) get `index.html`: they are app routes.
  Missing files with an extension are 404; unknown `/api/*` is JSON 404.
- The Dockerfile writes a `.gz` copy of every compressible file; it is sent
  with `Content-Encoding: gzip` and `Vary: Accept-Encoding` when accepted.
- Full CSP (`app/main.py` `CSP`): `'self'` plus exactly what the Flutter
  CanvasKit build needs (`'wasm-unsafe-eval'`, inline styles, `blob:`/`data:`
  images and workers, `fonts.gstatic.com` fallback fonts). It also allows
  `https://accounts.google.com/gsi/client`, which the google_sign_in web
  plugin still loads in the IAP build; remove it when the app stops
  registering that plugin.
- IAP keys: refetched hourly outside the lock; on a failed fetch the last
  good keys stay in use and the next try is in 60 s; a forced refetch (unknown
  key id) is also limited to one per 60 s. With no keys at all: 401.

## Actions and flags

On: `portal`, `cancel`, `resume`, `renew`, `join`, `seat_request`,
`seat_cancel`, `seat_resume`, `seat_portal`. Off (no source or API yet, the app hides the
button): `waitlist`, `minecraft_allow` (link to minecraft.multitecua.com),
`rsvp` (events link out), `junta_decide`. `renew_keeps_days` is per member:
true only with a valid personal renewal link.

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

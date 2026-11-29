# Member API and web server (app.multitecua.com)

One container (root `Dockerfile`): the Flutter web build at `/` and the member
API at `/api/v1/*`, behind Google IAP. Python 3.12, FastAPI, uvicorn.

## Identity

Every personal endpoint reads the email ONLY from the signed
`X-Goog-IAP-JWT-Assertion` (ES256, Google IAP keys, audience `IAP_AUDIENCE`,
issuer `https://cloud.google.com/iap`). The plain
`X-Goog-Authenticated-User-Email` header, query strings and bodies are never
read for identity. Without `IAP_AUDIENCE` every personal call answers 401.

`MT_INSECURE_FAKE_IAP=1` accepts `fake:<email>` for local smoke tests only;
the server refuses to start with it when `K_SERVICE` is set (Cloud Run).

## Environment

| Variable | What | Needed |
|---|---|---|
| `IAP_AUDIENCE` | `/projects/<number>/locations/<region>/services/app` | yes |
| `FEED_DIR` | read-only mount of `gs://mt-portal-feeds` (the portal's bundles, written by `qpc-portal-feed --to gcs`) | yes (primary feed source) |
| `DB_URL` | Neon `multitec_feeds` (secret `mt-portal-db-url`); used only when `FEED_DIR` is unset. The publisher no longer writes it | fallback |
| `ADMINS_FILE` | the portal's `admins.json` (`{"members": [...]}`), the same GCS volume the portal mounts; decides role `junta` | for the board tab |
| `STRIPE_SECRET_KEY` | secret `claude-seats-stripe-key` | for live billing |
| `PUBLIC_BASE_URL` | default `https://app.multitecua.com` (billing portal return) | no |
| `EVENTS_URL`, `EVENTS_FALLBACK_URL` | multiweb `i18n/events.json`; multitecua.com does not serve it, GitHub raw does | no |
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
| `GET /api/v1/minecraft` | feeds `minecraft`, `member-minecraft`; changes on minecraft.multitecua.com |
| `GET /api/v1/events` | multiweb events JSON, cached 5 min, stale copy on failure |
| `GET /api/v1/links` | `app/data/links.json` (board links only for junta) |
| `GET /api/v1/notifications` | the caller's fee and the next 7 days of agenda |
| `GET /api/v1/junta/*` | aggregates only, 403 unless junta |

Ownership on writes: a Stripe customer counts as the caller's only when its
`email`, `metadata.multitec_email` or `description` equals the verified email,
or it is the `stripeCliente` the house join put in the caller's own feed row.
The subscription is re-read right before the write and its customer checked
again.

## Actions and flags

On: `portal`, `cancel`, `resume`, `renew`, `join`, `seat_request`,
`seat_cancel`, `seat_resume`. Off (no source or API yet, the app hides the
button): `waitlist`, `minecraft_allow` (link to minecraft.multitecua.com),
`rsvp` (events link out), `junta_decide`. `renew_keeps_days` is per member:
true only with a valid personal renewal link.

## Tests

```bash
docker run --rm -v $PWD/server:/s -w /s python:3.12-slim \
  sh -c "pip install -q -r requirements-dev.txt && python -m pytest -q"
sh server/scripts/prove-negative-controls.sh   # from server/: each guard broken in turn must fail tests
```

## Local smoke test of the image

```bash
docker build -t mt-app .
docker run --rm -p 8080:8080 -e MT_INSECURE_FAKE_IAP=1 mt-app
curl -s localhost:8080/salud
curl -s -H 'X-Goog-IAP-JWT-Assertion: fake:someone@multitecua.com' localhost:8080/api/v1/me
```

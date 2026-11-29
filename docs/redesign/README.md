# Multitec app v2: the redesign branch

Branch `redesign/app-v2`. One app for members: **subscriptions first** (the Multitec fee and
the Claude Team seat: days left, pay, renew without losing days, cancel), then agenda,
services, Minecraft, profile and the board tab.

## What is here

| Path | What |
|---|---|
| `research/01-app-architecture.md` | How this codebase works and how to add a feature |
| `research/02-portal-inventory.md` | Everything socios.multitecua.com shows, and where it comes from |
| `research/03-design-language.md` | The Multitec design system (from multitecua.com and the Stripe pages) mapped to Flutter |
| `research/04-services-and-integrations.md` | Every Multitec service, the membership lifecycle and the planned `mt-app-api` |
| `05-product-plan.md` | Principles, roles, tabs, phases, backlog |
| `mockups/` | HTML mockups, PNG renders, `DESIGN-DECISIONS.md` (incl. the **backend contract**), `AUDIT.md` |
| `app-shots/` | Real screenshots of the Flutter web build |
| `APP-AUDIT.md` | Audit of the built app against the mockups |
| `MOBILE.md` | Android and iOS pipelines, and why mobile cannot reach the member API yet |

## Run it

The app runs in **demo mode** with invented data and no Firebase:

```bash
flutter run -d chrome -t lib/main_development.dart --dart-define=MT_DEMO=true
```

URL parameters in the web build: `?scenario=` (`active`, `expiring`, `expired`, `programmeFull`, `applicationRejected`, `applicationRefunded`,
`pendingApproval`, `noAutoRenew`, `notMember`, `feePaymentFailed`, `seatPaymentFailed`,
`junta`) and `?theme=dark`. Long-press the avatar to switch scenario inside the app.

With `--dart-define=MT_API_BASE_URL=https://...` the app uses the HTTP repositories against
that member API.

**Production web** (`app.multitecua.com`, Cloud Run `mt-app` behind IAP): the root `Dockerfile`
builds `lib/main_web.dart` with `--dart-define=MT_WEB_IAP=true` (same-origin `/api`, no Firebase,
no sign-in screen, sign out through `/_gcp_iap/clear_login_cookie`) and serves it with the
Python member API in `server/` (see `server/README.md`: sources, identity, flags). Actions the
server cannot do yet arrive as `features: {name: false}` in `/api/v1/me` and the app hides their
buttons. Deploy = push to `main`.

Codegen runs with the locked packages (M-16: build_runner 2.15, freezed 3.2.5,
json_serializable 6.15, source_gen 4.2, analyzer 10.2): `dart run build_runner build`. Commit
the generated files; a run on unchanged sources must leave `git status` clean.

## Gates (verified on this branch)

`flutter analyze`: 0 errors, 0 warnings (20 old infos). `flutter test`: 353 pass.
`flutter build web --release --dart-define=MT_DEMO=true -t lib/main_development.dart`: ok.

## Phase B backlog (what makes it real)

Each item ships with a deterministic check and a negative control.

| # | Item | Where | Unblocks |
|---|---|---|---|
| B1 | `mt-app-api` on Cloud Run, Terraform, Firebase ID-token auth, App Check | multitec-terrafrom + new repo | everything |
| B2 | Firebase project decision (`multitec-app-prod` into Terraform, or `multitecweb`) | Sergio | sign-in |
| B3 | Member card mirror `app_member_card/{sha256(email)}`, name-free | quantumpc publisher | `/v1/me` |
| B4 | Stripe restricted key; portal configuration with **cancel disabled** | Stripe + Secret Manager | card, invoices |
| B5 | Fix early-renewal day loss + duplicate guard; webhook `app-renew` (trial_end = old expiry) | n8n-multitec | Renovar |
| B6 | `cancel` / `resume` (`cancel_at_period_end`) for fee and seat | mt-app-api | Cancelar, Reactivar |
| B7 | `/api/v1/seat*` JSON companion, tiers with prices, waitlist | claude-seats | Claude screens |
| B8 | `/api/v1/register|revoke|mine` | minecraft-allowlist | Minecraft |
| B9 | `events.json` published with CORS | multiweb (develop first) | Agenda |
| B10 | `app-index.json` | mt-info | Avisos / info |
| B11 | FCM push sender + device registration | mt-app-api | notifications |
| B12 | Store payment rules check (Apple 3.1.1/3.1.3, Play billing) before publishing | Sergio | store release |

## Open decisions for Sergio

1. Home variant A, B or C (A is built; the cards live in one widget, so B or C is a swap).
2. The first tab name "Planes".
3. B2 (Firebase project) and whether visitors may sign in with any Google account.

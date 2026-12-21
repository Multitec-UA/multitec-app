# Deploy mission: Multitec app v2 on the web for every member

Sergio, 2026-11-29: home variant **A** chosen. *"Continue all the development autonomously.
Build pipelines for web, Android and iOS, but focus on web first: deploy it so every member
can use it. Do everything pending and planned, verify, keep deploying, and do not stop until
no auditor has any objection."*

## Target

| Thing | Decision |
|---|---|
| URL | `https://app.multitecua.com` |
| Where | Cloud Run service `app` in GCP project `multitecweb` (europe-west1, like `info`) |
| Who gets in | IAP, `domain:multitecua.com` (every member has a Workspace account) + `serviceAccount:quantumpc-agent@sergio-conejero.iam.gserviceaccount.com` (for automated verification) |
| Identity inside | The IAP header `X-Goog-Authenticated-User-Email`, and the signed `X-Goog-IAP-JWT-Assertion` verified by the server (audience from env). Nothing reaches the container without IAP (`ingress: INGRESS_TRAFFIC_ALL` + IAP, same as `info` and `junta`). |
| Shape | ONE container: a small Python (FastAPI or Starlette) server that serves the Flutter web build at `/` and the member API at `/api/v1/*`. Same origin, so no CORS and no second login. Root `Dockerfile`, multi-stage: `ghcr.io/cirruslabs/flutter:stable` builds web (`--dart-define=MT_API_BASE_URL=/api` or a web-IAP mode), then a slim Python runtime, non-root, port 8080, `/salud` health. |
| Pipeline (web) | Terraform `cloudbuild` block on repo `multitec-app`, `branch_pattern: ^main$`, `inline: true`, like `info`. Deploy = push to `main`. `redesign/app-v2` is merged to `main` once the gates pass (Sergio gave full authority over this app). |
| Pipelines (Android, iOS) | GitHub Actions in `multitec-app`: Android builds a release APK/AAB as an artifact; iOS builds on macOS with `--no-codesign`. Build-only until store accounts exist. After web. |
| Infra changes | Only through Terraform (`~/code/multitec-terrafrom`, `settings/multitecweb.yaml`). `terraform apply` is autonomous: announce on Telegram + chat first, `plan -out`, apply the file, re-plan to `No changes`, check with `gcloud`. Destroys or replacements of stateful resources: stop and ask. Expired Google credential: `bin/qpc-gcloud-auth start --why "..."` (sends Sergio a BUTTON, never a link). |

## Data sources for the API (real data, never another member's)

Every personal endpoint is keyed ONLY by the verified IAP email. The server never accepts an
email from the client.

| Endpoint | Source today |
|---|---|
| `/api/v1/me`, `/api/v1/membership` | The portal's member feeds in Neon (`multitec_feeds`, feed `member-membership`, `member-subscription`; secret `mt-portal-db-url`), filtered by email exactly as the portal's `/feed/me/<name>` does. Role junta: the same groups export the portal reads. Read `~/code/mt-private-portal` (MULTITEC.md, the feed API) and `docs/portal/` in quantumpc-management-agent. |
| Live subscription, portal session, cancel / resume | Stripe with the secret `claude-seats-stripe-key` (already shared by claude-seats and the portal). `Customer.list(email)` then the member's OWN subscription only. Billing portal session for card and receipts. Cancel = `cancel_at_period_end=true` on the member's own membership subscription; resume = false. Product filtering per ADR 0059 (one Stripe account, several products: membership vs Claude seat). |
| Renew | The renewal link logic the portal already has (`/api/subscription`): reuse it. Never invent a Checkout that skips the n8n custom fields (risk R4 in research/04). If the "no days lost" fix is not live in n8n, the screen must not promise it (feature flag). |
| Claude seat | claude-seats (`~/code/claude-seats`): read its data store the same way its own page does, or add a small JSON endpoint there. Request a seat = its Checkout flow URL. |
| Minecraft | feed `member-minecraft` (Neon) for status and my addresses; "allow my IP" = minecraft-allowlist's own flow (link out if no API yet). |
| Events | multiweb `i18n/events.json` (public): fetch from the live site or GitHub raw, cache 5 min. |
| Links, info hub | static JSON in the app repo + info hub index if available. |
| Junta summary | aggregates only, role-gated server-side. |

Anything that cannot be wired for real yet: the button is hidden or says what happens instead.
No demo data in the production build. The demo flavour stays for tests and screenshots.

## Gates (every lane, every push)

- `flutter analyze` 0 errors 0 warnings; `flutter test` all pass; `flutter build web` ok.
- Server: pytest all pass, including NEGATIVE controls: a request without the IAP header gets
  401; an email cannot read another member's data; a member cannot cancel a subscription that
  is not theirs; the junta endpoint refuses a socio.
- Deployed: the revision serves the image of the latest `main` commit (check the image tag, not
  the page); `https://app.multitecua.com/salud` 200 through IAP with the house service account
  (`bin/qpc-gcp` / an OIDC token for the IAP client id); `/api/v1/me` for the SA returns
  `visitor`, never another member's data.
- No secret in git, logs or transcripts. Never `set -x` / `curl -v` on anything with a token.

## Auditors (loop until none has an objection)

1. Security and privacy (IAP, JWT check, email filtering, Stripe writes, secrets, headers).
2. Live functional audit through IAP with the house SA (every endpoint, every screen route).
3. Design and copy audit of the live web app (screenshots of the deployed URL) against the
   approved mockups and the rules: Spanish first, no long dash, no first person plural, light
   and dark.

Each auditor writes `docs/redesign/audits/<n>-<topic>.md`; fixes land; the auditor re-checks.
Done = every auditor's last verdict is PASS with zero open findings.

## Rules from the house

- Commit by path, never `git add -A`; messages end with
  `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never force-push.
- Machine changes on quantumpc (crons, files outside repos) need a `CHANGELOG.md` entry in
  quantumpc-management-agent (`server-changelog` skill).
- Flutter runs only through `~/.cache/flutter-docker/run.sh <dir> "<cmd>"`. One Flutter
  container at a time (15 GiB RAM, Minecraft no longer here but other agents are).
- Workers end with `RESULT: VERIFIED|UNVERIFIED|BLOCKED` and the evidence; the orchestrator
  re-runs the checks.

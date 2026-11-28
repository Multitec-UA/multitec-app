# 04. Services and integrations for Multitec app v2

Research date: 2026-11-28. Read-only. Scope: every Multitec service except the members' portal
(`socios.multitecua.com`, covered elsewhere) and the visual design. Sources are the quantumpc memory
store, the repos under `~/code`, `multitec-terrafrom/settings/*.yaml` and the ADRs. Anything I did
not verify first-hand is marked **UNVERIFIED**. No member names, emails, DNIs, phones, keys or
per-person prices appear here; only shapes.

## 0. Summary in ten lines

1. **One identity runs everything: the `@multitecua.com` Google Workspace account.** It exists only
   for a member with a paid fee, and every service checks it (IAP header, domain `multitecua.com`).
   The app should sign in with that same account (Google Sign-In through Firebase Auth).
2. **IAP blocks native apps.** Every member service is Cloud Run with `allow_unauthenticated: false`
   plus IAP. A Flutter client cannot pass IAP without an OAuth web client and a browser flow. So the
   app never calls those services; it calls **one new public Cloud Run BFF, `mt-app-api`**, that
   verifies a Firebase ID token itself. Precedents in this estate: `claude-webhook` (public, verifies
   a Stripe signature), `compapp-back` (public API, Firebase), `plan-entrenamiento` (verifies the IAP JWT).
3. **Almost nothing has a member-facing JSON API today.** The systems are HTML pages (claude-seats,
   minecraft-allowlist), n8n webhooks, a Google Sheet (the census), or static sites. What does exist
   as personalised JSON is the portal feeds `member-membership`, `member-subscription`,
   `member-minecraft` in Neon table `multitec_feeds`, keyed by corporate email. That is the fastest
   data source for phase 1.
4. **The census (Libro de Miembros) is a Google Sheet read with Sergio's OAuth on quantumpc.** Nothing
   unattended in the cloud may use that credential (ADR 0016). The cloud sees it only through
   whitelisted mirrors (ADR 0075 pattern: Firestore doc id = `sha256(email.lower())`).
5. **Membership logic lives in n8n, not in code that an app can import.** Signup, approval, renewal and
   readmission are one n8n workflow plus a Google Apps Script. The app must call into n8n (new
   authenticated webhook) rather than re-implement it, or two systems will disagree (the lesson of ADR 0037).
6. **Two live defects affect any app renewal button**: the generic Stripe link loses days on early
   renewal, and has no duplicate-subscription guard (section 2.5). Fix before the app promotes renewal.
7. **Events have two unrelated sources**: the website calendar (`multiweb/i18n/events.json`, 140 rows,
   bilingual, auto-updated daily) and the old Flutter app's Firestore `schedule` collection. The website file wins; it is not
   published as JSON today (it is rendered into HTML at build time).
8. **Minecraft access depends on the member's current IP** (router allowlist, max 10 per user). A mobile
   app is the ideal client for "allow my current address", but the BFF must forward the real client IP.
9. **WhatsApp is deliberately one-way and never writes first** (no Meta, no cost, ban risk accepted by the
   board). The app complements it: wa.me deep links out, FCM push instead of unprompted WhatsApp.
10. **Existing code to reuse or retire**: `~/code/multitec-app` already has Flutter + Firebase
    (project id `multitec-app-prod`, **not in Terraform**, UNVERIFIED whether ever published) with
    schedule/attendees in Firestore. Decide: adopt into Terraform or move to `multitecweb`'s Identity Platform (section 5.2).

---

## 1. Identity and access facts that shape every integration

| Fact | Evidence |
|---|---|
| Member = holder of an active `@multitecua.com` account. The account is created when the board approves and is removed when the paid year ends (baja). Mail, 1 TB Drive, groups go with it. | mt-knowledge `cuenta-multitecua-y-portal-de-socios`, `que-pasa-si-no-renuevo`; claude-seats `member_email()` docstring |
| Services trust `X-Goog-Authenticated-User-Email` only because Cloud Run refuses unauthenticated calls and IAP sits in front. | `claude-seats/app/main.py`, terraform `iap.members: domain:multitecua.com` |
| IAP admits `domain:multitecua.com` (any account in the domain, not a group). Roles inside a service (junta vs socio) come from `roles.yaml` (mt-info) or admin lists, synced from a Workspace group with `bin/sync-roles`. | `mt-info/roles.yaml`, memory `mt-info-hub-de-socios` |
| Gmail users (non-members, clients) only pass IAP in project `mt-general-reseller` (custom OAuth client, `*.apps.multitecua.com`). Not relevant for members, relevant for pre-members. | memory `apps-externas-mt-general-reseller` |
| Firebase and Identity Platform were enabled by hand on `multitecweb` on 2026-09-09; state is adopted in `gcp.firebase-identity.tf`, but **no web app is registered, no sign-in provider is enabled, and `authorized_domains` lacks the real sites**. | `multitec-terrafrom/gcp.firebase-identity.tf`, `gcp.firebase-apikey.tf` |
| Nothing unattended may hold Sergio's Google credential (ADR 0016). Crons use service accounts; the Workspace domain-wide key held by claude-seats is already flagged as over-powered in `app/admins.py`. | ADR 0016, 0075 |
| Domains: association services are plain `<x>.multitecua.com` in project `multitecweb`; direct Cloud Run domain mapping, no load balancer; DNS wildcard exists, so no DNS change. | memory `dominio-por-servicio-cloud-run` |
| Terraform is the only way to change GCP. `multitecweb` plan drift: on 2026-09-04 a full plan was "1 to add, 1 to change, 56 to destroy" (ADR 0051). **UNVERIFIED whether still true**; re-plan before relying on `multitecweb` for new infra. | ADR 0051 |

Consequence for the app's login: a **pre-member** (paid on the website, awaiting board approval, or a
renewing ex-member) has no corporate account yet. The first-run flow therefore cannot require it. Two
tiers of user: (a) *visitor* with any Google/Apple/email identity (public content, signup, renewal by
DNI link) and (b) *member* with the corporate account (everything else). Firebase Auth supports both;
the BFF decides the tier from the token's `email` domain plus the live membership check.

---

## 2. Membership lifecycle (the core of the app)

### 2.1 Systems involved

| Piece | What it is | Where | Auth |
|---|---|---|---|
| Website `inscripcion.html` | Spanish/English page with the **Stripe Payment Link** for the annual fee and the Stripe **customer portal login** link ("Gestionar suscripción") | `multitecua.com` (Cloud Run `run-web-mt`, repo `multiweb`), public | none |
| Stripe | One account, several products (ADR 0059): **membership** (annual, 12 EUR/year, product `prod_TL62...`) and **Claude seat** (monthly, 45 EUR, standard + premium tier prices). Every webhook consumer filters by product in its own code. | Stripe | n/a |
| n8n `Manage members with Stripe subscriptions` | Stripe trigger `invoice.payment_succeeded` -> product gate -> classify new / renewal / readmission -> email, Telegram, WhatsApp-Junta rows, Libro write, refund on rejection | n8n on `multitec-vm`, public ingress `n8n.multitecua.com/webhook/*`, admin UI behind IAP | webhooks public (Stripe signature / secret paths) |
| Libro de Miembros (NEW) | Google Sheet in the Dirección shared drive; **first tab is the book** (gid 0), second tab `Bajas`, plus tab `Avisos WhatsApp`. Header names include: member number (`ber`), First/Last Name, Employee ID (DNI), Personal Email, Google Email, Google Account, University relationship, Telegram, Phone, Status, Org Unit, Entry date, Last payment, Member until, T-shirt size, delivered flag. | Drive | Sergio's OAuth via `bin/qpc-gws` only |
| Apps Script bound to the Libro | Runs every few minutes, creates/renames the Workspace account from each row, sends "solicitud aceptada" with credentials | Google | script owner |
| `Bajas` tab | Append-only record of everyone who left (written by `qpc-members-bajas`, n8n, `qpc-members-clean apply`). Drives automatic readmission. | Libro | same |
| Renewal campaign | `bin/qpc-members-renewal` (waves) + tracking sheet with a personal code per member + n8n workflow `renewal-checkout-link` (`GET/POST /webhook/renovar`, `/renovar-gracias`) | quantumpc + n8n | code in URL |
| `mt-whatsapp` | WhatsApp Business bot: welcome and community group link, raffle replies | quantumpc only | n/a |

### 2.2 Signup (inscripcion), as it works today

1. Visitor pays the **Payment Link** on `inscripcion.html`. Stripe Checkout collects, as mandatory
   custom fields: name and surname, personal email, phone, DNI, relationship with the University of
   Alicante (degree, graduate...), UA email. No separate form.
2. `invoice.payment_succeeded` reaches n8n. If the product is not the membership (`Es una membresia?`)
   the flow ends there (the ADR 0059 product gate; this is what stops Claude-seat payments entering the book).
3. n8n normalises the DNI (upper case, only `[0-9A-Z]`) and looks it up in the Libro and in `Bajas`:
   - unknown -> **new**: welcome mail, Junta gets Telegram + mail + WhatsApp-Junta row, and a Gmail
     `sendAndWait` approve/reject mail to the board. **Approval happens in that mail** (an execution can wait on one thing).
   - in the book -> **renewal** (no approval); book dates move.
   - in `Bajas` with "Readmision automatica: SI" -> **readmission without approval**; doubtful cases go to the Junta.
4. Approved: n8n appends the row (since 2026-11-16 it assigns the member number itself: max of Libro and
   Bajas + 1, gaps never reused), the Apps Script creates the corporate account and mails credentials, WhatsApp welcome phrase is offered.
5. Rejected: Stripe refund of the last payment (3 working days), customer deleted, "Estado de tu solicitud" mail.

Implication for the app: **signup is a Stripe payment first, approval second.** The app cannot create a
member; it can only (a) start the same payment and (b) show the application state.

### 2.3 What the app can and cannot reach today

| Need | Existing source | Reachable by a native app? |
|---|---|---|
| "Am I a member? number? paid until?" | Libro row, mirrored daily into portal feed `member-membership` (`numero`, first `nombre`, `cuotaHasta`, `ultimoPago`, `cuentaActiva`, plus derived label/colour/`diasRestantes`/`alDia`). Feed TTL 2880 min (48 h). | No. Feed lives in Neon `multitec_feeds`; served only by the Homarr fork behind IAP (`/api/multitec/feed/me/<x>`) |
| "Subscription state, next charge, renewal link, portal" | feed `member-subscription` (Stripe customer and membership subscription joined by corporate email, TTL 180 min), and Homarr `/api/subscription` | Same: no |
| Open Stripe billing portal | claude-seats `GET /portal` creates a portal session for the customer behind `member_email` | IAP only, returns an HTTP redirect |
| Renew | n8n `GET /webhook/renovar?code=...` shows a button; `POST` creates a Checkout session (trial_end = old expiry so no days are lost) or redirects an existing subscriber to the portal | Public webhook, but the code is a per-member secret from the tracking sheet; the app has no way to know it |
| Phone mirror | Firestore `multitec_member_phones/{sha256(email)}` -> `{phone(E.164), changed_at}` | Cloud only; used by claude-seats for Telegram |
| Baja | No self-service. Member cancels the Stripe subscription (portal); membership continues to the end of the paid year; board processes baja afterwards and removes account/Drive/groups | Via Stripe portal URL |

### 2.4 Stripe model (ADR 0059) and what the app must respect

- One account (`acct_1SOOxm...`), two product families. **Never subscribe the app to Stripe webhooks
  directly**: endpoints filter by event type only, so any new endpoint receives seat and membership events alike.
  If the BFF needs events, filter by `prod_...` / `is_seat()` in code, exactly like claude-seats and n8n do.
- Membership price is annual, 12 EUR. Seat prices are monthly with `billing_cycle_anchor_config.day_of_month=28`
  and `proration_behavior=create_prorations` (Anthropic bills the association on the 28th).
- Stripe customers carry the **personal** email, the Workspace account is the **corporate** one. Matching, strongest first:
  `metadata.multitec_email`, customer `description` == corporate address, email == corporate address, email ==
  personal address from the tracking sheet; among several, the one with a live membership subscription wins
  (code: `collect_member_subscription` in `bin/qpc-portal-feed`). The BFF should **reuse that join, not rewrite it**.
- Keys on quantumpc: seats keys do **not** read subscriptions; a full **read-only** key exists
  (`~/.config/qpc-stripe/live-readonly-all.key`) and a narrow write key for fixes. The cloud has only
  `claude-seats-stripe-key` (Secret Manager, `multitecweb`). The BFF needs its **own restricted key** (decision for Sergio).

### 2.5 Renewal links and the early-renewal day loss

State on 2026-11-02 (memory `early-renewal-loses-days`), **check before shipping a renew button**:

- n8n node `Edit Date Suscription Fields` sets `Member until` from the Stripe period end. A member who pays the
  **generic Payment Link before expiry** gets today + 1 year and **loses the remaining days** (real losses of 9 to 93
  days measured). Only the personal campaign link (`renewal-checkout-link`, `trial_end` = old expiry) preserves them.
  Differences of 1 to 2 days are Stripe's 48 h minimum trial.
- The generic path has **no active-subscription check**: one member was charged twice (cancelled and refunded
  2026-11-02). Proposed fix, **not confirmed applied**: new `until = max(old until, today) + 1 year`, align the billing
  date, flag a second active subscription.
- Early renewal also triggers the new-member welcome mail (Libro/n8n side).
- `qpc-members-renewal` marks `Renovado` any row with `Member until >= today` (a trap; do not run `report --write`).
  "Renewed" truth = a live Stripe subscription.
- Mail-scanner lesson (2026-09-29): **never a side effect on a GET of a link that travels by email**; the renew
  webhook now shows a button on GET and creates the payment on POST; redirects that answer a POST use **303**
  (307 re-POSTs to Stripe and CloudFront returns 403). Test with a real browser, not curl. Also: restarting n8n
  (import + reload) breaks clicks in flight; change n8n off hours or after the 05:00 restart.

**Design for the app**: implement renew as `POST /v1/membership/renew` in the BFF, which calls a **new
authenticated n8n webhook** (shared secret or Google ID token from `mt-app-api-sa`), passing the *already verified*
corporate email. n8n looks up the member, applies the same rules as `renewal-checkout-link` (existing subscriber ->
portal session; otherwise Checkout with `trial_end` = old expiry; else generic link) and returns a URL. The app
opens the URL in a browser (Custom Tab / SFSafariViewController). One implementation of the rules, two front doors.

### 2.6 Census, hashed mirror (ADR 0075) and what else may leave the house

- The Libro is read with Sergio's OAuth; Cloud Run must not hold it. `bin/qpc-member-phones publish` (cron 05:40)
  mirrors **one whitelisted column** to Firestore (`multitec_member_phones`, project `multitecweb`): doc id
  `sha256(email.lower())`, fields `phone`, `changed_at` only. A dump is a list of numbers belonging to nobody.
- The portal feeds (ADR 0051/0064) publish by whitelist too (`MEMBER_FIELDS`); never postal addresses, phones,
  Libro comments or anything from `/mnt/Raid6`.
- **Rule for the app**: add a second mirror, `app_member_card/{sha256(email)}` in `multitecweb` Firestore, written by
  a quantumpc cron (service account `quantumpc-agent`), whitelist: `number`, `first_name`, `member_until`,
  `last_payment`, `account_active`, `stripe_customer_id`, `status`, `role` (socio/junta), `updated_at`. No DNI,
  no phone, no personal email, no surname. The BFF reads by hash of the verified email. Interim shortcut: read the same
  data from `multitec_feeds` (Neon, secret `mt-portal-db-url` already in `multitecweb`).
- Staleness is the weak point: `member-membership` TTL is **48 h**. After a renewal the app would say "expired" for
  up to two days. Fixes, cheapest first: (1) n8n writes the mirror row in the same workflow run as the Libro update
  (needs a Firestore node/credential; n8n lives on a GCP VM), (2) BFF overrides `member_until` with the live Stripe
  subscription period end when a customer id is known, (3) lower the collector TTL to 15 min using the already-cached
  Libro read (the quota issue is Sergio's Google token, not Stripe).
- Book numbers: `ber` is the member number; rows without one mean n8n broke (policy since 2026-11-16).
- Growth rules for counts (not per-person): active member = fee in force (quorum definition), not the "Miembro" label.
  The app's "members count" widget must use that definition (`collect_members` aggregate is already name-free).

### 2.7 Bajas

- Member-initiated: cancel in the Stripe portal; stays a member to the end of the paid year; no refund.
- Board-initiated: expiry -> administrative baja -> account, Drive, Multicasa, private groups removed. The old
  48 h campaign is obsolete. Not verified: what happens when a renewal **charge fails** (retry count, notices).
- `Bajas` tab: append-only archive; **the app never reads it** (it holds names and DNIs of 170+ people). It matters
  only because it makes a returning payer a readmission, not a new signup. Show the user "welcome back" based on the
  n8n outcome, not on the tab.
- Claude seat is separate: leaving does not cancel the seat; seat removal happens the day before the 28th on positive
  Stripe evidence only (ADR 0037). The app should warn a lapsing member that the seat needs cancelling separately.

### 2.8 App screens this implies

`Estado de membresia` (number, paid until, days left, colour, account active), `Renovar` (button -> URL),
`Pagos y tarjeta` (portal URL), `Mi solicitud` (pending, approved, rejected, refunded), `Darse de baja` (explains, then portal),
`Unirme` (for visitors: opens Payment Link; later native Checkout with the same custom fields, see risk R3).

---

## 3. Service catalogue

Columns: what a member does, URL, auth, data, existing API, gap for a mobile app.

### 3.1 Claude seats (`claude.multitecua.com`, repo `claude-seats`)

- **Member does**: buys a discounted Claude Team seat (standard or premium tier), manages billing, waits for the seat invite email (page promises 24 h on purpose; real handling is automatic and mostly minutes).
- **Auth**: IAP `domain:multitecua.com`; board pages (`/board`, `/extension`) restricted to admins (Workspace group `claude-admins`, board). Webhook and internal endpoints live on a **separate public service `claude-webhook.multitecua.com`** (`/stripe/webhook`, `/internal/automation`, `/internal/invite`, `/telegram/callback`, `/relay/claude-session`; signature or Google ID token for `quantumpc-agent`).
- **Data**: Firestore (`multitecweb`) `claude_seats_requests` (member_email, seat_tier, status, automation_state, org_uuid, lang, anchor_day, buy_approved/rejected), `claude_seats_events` (dedupe), workspace/capacity docs; Stripe for money; Cloud Run job `seats-ops` (poll every 2 min, due 06:15/18:15) drives claude.ai through a browser on quantumpc (session renewed by cron 04:40, cannot leave home). Anthropic Team has no API.
- **Endpoints today (HTML/redirect)**: `GET /` (page, capacity), `POST /subscribe` (form `tier`, creates Checkout Session, 303 to Stripe), `GET /portal` (billing portal redirect), `GET /done`, `GET /health`.
- **Gap**: no JSON. Add `/api/v1/seat` (status: none/requested/granted/removing, tier, next charge, capacity free/total) and `/api/v1/seat/subscribe` (returns Checkout URL) to the **public webhook service**, accepting a Google ID token from `mt-app-api-sa` plus the verified email (signed, ADR 0051 pattern). Do not duplicate Stripe logic in the BFF. "Buying a seat for the association" stays a board tap (ADR 0047), never in the app.
- Policy: seats may be sold only to members; the product gate is `is_seat()`.

### 3.2 Minecraft: access (`minecraft.multitecua.com`, repo `minecraft-allowlist`) and game

- **Member does**: registers the IP address they will play from (own or a friend's), up to `MAX_PER_USER` = 10, with a label; sees whether the router has accepted it (pending, accepted, unknown); sees players, notes, plan. Plays Java at `mc.multitecua.com:25565` or Bedrock at `:19132`; Switch 2 uses router DNS "The Hive" (BedrockConnect fails); Bedrock 26.60+ needs TCP 19132.
- **Auth**: IAP, domain; admins by list. Game port is closed to every address not on the router's `minecraft-allow` list, so **nothing in the cloud can ping the game** (BFF cannot do a Server List Ping).
- **Data**: allowlist object in GCS (`EXPORT_BUCKET`), router state mirror written back by the home sync (`STATUS_BUCKET`, `SYNC_STATE_BUCKET`), players and plan objects in the same bucket; quantumpc/MikroTik pulls and reconciles (a compromise of the service cannot write the router).
- **Endpoints**: `POST /register` (form `ip,label,source`), `POST /revoke`, `GET /api/sync-state`, `GET /api/allowlist` (admin full list, member gets a count), `GET /players`, `POST /players/note`, `GET /plan/*`, `GET /media/banner`, `/healthz`.
- **Gap**: add `POST /api/v1/register`, `/revoke`, `GET /api/v1/mine` taking the BFF identity. The BFF must pass the **client IP** from `X-Forwarded-For` (the mobile's current public address) as `source=request`, and keep the "measured by the member's own browser" rule (same validation as typed IPs, `validate_ip`). Mobile networks change IP often; UX is "Allow this network" with auto-expiry reminders. Server status and online players must come from a **home-published JSON** (feed `member-minecraft`, TTL 30 min), not a live ping.
- `mcmap.multitecua.com` (BlueMap 3D/2D, static behind IAP, repo `mc-map`): in-app WebView cannot hold an IAP session. Options: open in system browser (member has a Google session), or serve a BFF-signed short-lived proxy. Start with the external link.
- Server lag work: a move to Oracle is planned (test copy live 2026-11-28); never suggest lower view distance. Keep the server address configurable in the app (remote config).

### 3.3 Info hub (`info.multitecua.com`, repo `mt-info`)

- **Member does**: reads announcements, documents, guides, links; board reads Junta-only pages; raffle pages opened to members on a schedule (cron `mt-whatsapp/bin/raffle-site-sync` flips both pages by itself).
- **Auth**: IAP domain; nginx maps `X-Goog-Authenticated-User-Email` to role `junta` or `socio` via `roles.yaml` (closed by default; fail-closed).
- **Data**: prerendered static pages from `pages/<slug>/page.yaml` (`audience: junta|socios`, optional `also: [group]`). No runtime code.
- **Gap**: no machine index. Add a build step that emits `app-index.json` (slug, title es/en, audience, updated, summary, URL) to a private GCS object (or a `/_/index.json` the BFF can read with a service identity). BFF filters by role. Pages themselves open in an external browser (IAP) in phase 1; later render the Markdown/HTML source in-app.
- Roles for the app come from the same `roles.yaml` groups. Do not copy the file; read the Workspace group (Directory API with a *read-only* delegated service account, or mirror the role into `app_member_card.role`).

### 3.4 Public website, events wheel, inscripcion (`multitecua.com`, repo `multiweb`)

- **Member does**: browses; signs up (section 2); sees the events wheel.
- **Auth**: public Cloud Run `run-web-mt`; `main` publishes to the internet, `develop` auto-deploys to IAP-gated `dev.multitecua.com`. The agent for this site never lands on `main` without approval.
- **Events data**: `multiweb/i18n/events.json`, one row per event: `id, series, category (hackathon|jam|taller|charla|jornada|social), role, audience, start, end, tentative, image, image_kind, link, title{es,en}, summary{es,en}, location{es,en}, image_alt{es,en}`. 140 rows. Rendered into HTML by `i18n/events.py` (validated), **not exposed as JSON**. Updated daily by the unattended `qpc-events-scan` (WhatsApp groups plus GDG Alicante platform via `bin/qpc-gdg`).
- **Gap**: one change in the website build: copy `events.json` (public data, already public on the homepage) to `multitecua.com/api/events.json` with CORS and ETag. The app reads it directly (no BFF hop) and caches; or the BFF proxies it for offline versioning. Images are `assets/events/*.webp` under the same host.
- **RSVP**: the website has none; the old app stores attendees in Firestore `schedule/{id}/attendees/{uid}`. Recommend BFF `POST/DELETE /v1/events/{id}/rsvp` in the new Firestore. External registration stays external (Eventbrite for the game jam, Google Forms for others).
- Spanish first, English second; both languages are in the data. Respect the Spanish-default policy for pages members read.

### 3.5 Game Jam Alicante (`gamejam.multitecua.com`, repo `gamejam-web`)

- Public static site (Cloud Run `run-gamejam-web-mt`), `/editions` page. Registration is **Eventbrite** (organised from the association's admin account by copying last year's event). Official **Global Game Jam** site (account `multitecua`). 2027 edition: weekend Fri 29 to Sun 31 Jan 2027, in person at the Parque Cientifico, 18+, paid entry, 48 h.
- **Gap**: none technical. App shows the event card from `events.json`, deep-links to Eventbrite, adds a calendar entry. Capacity/sales data (e.g. 52/73 in 2026) is board-only and should not appear.

### 3.6 Cohetes, rocket telemetry, Icaro

- `cohetes.multitecua.com` (repo `mt-cohetes`): public static, es/en, pages from `content/pages.json`. Every change pre-approved by Sergio (verify, push main, tell him).
- `rocket-flight-telemetry.multitecua.com` (MT1 telemetry panel): **IAP deliberately off since 2026-11-06** for the public launch; anyone may open it. Data from the Pi/field station (container DNS trap after uplink switch, see memory `mt1-pi-container-dns`).
- `icaro.multitecua.com` / Icaro API (repo `icaroRS`): public rocket simulator (CLI, REST API, web). Firebase sign-in in `icaro-web` is **half-configured** (authorized domains lack the real site).
- **App value**: link tiles; optional live telemetry card on launch day via the panel's own JSON (UNVERIFIED endpoint shape). A "my simulations" feature would need Icaro's REST API (UNVERIFIED auth).

### 3.7 Autodespliegue MT ("Cloud services for members", `deploy.multitecua.com`)

- **Member does**: connects a GitHub repo once; every push to the chosen branch builds and deploys a Cloud Run service at `<app>.run.multitecua.com`, no card, no GCP knowledge. Quota 3 apps per member. Cost and abuse policy enforced by a reconciler job.
- **Auth**: panel behind IAP (`domain:multitecua.com`, then must be `members/{email}.active`); **MCP server `mcp.deploy.multitecua.com` with bearer tokens** so members' agents can drive it; `autodespliegue-skills` repo (public) and a template repo.
- **Data**: Firestore in project `mt-autodespliegue` (desired state, `members/{email}`, per-app status); Terraform root `tenant/` applied only by the reconciler (Cloud Run job, `bin/qpc-autodespliegue` cron 05:35 on quantumpc side). Billing accounts are at their project quota (a quota increase was requested 2026-10-07, answer not recorded here: **UNVERIFIED**).
- **Gap**: no REST for members. Phase 1: link out. Phase 2: BFF reads the member's apps and statuses from Firestore (read-only SA, filtered by verified email; isolation was proven with IAM Troubleshooter). Creating/deleting apps stays in the web panel or MCP; not in the app (it needs a GitHub App install flow).
- External/non-member apps (Gmail users) live in `mt-general-reseller` at `*.apps.multitecua.com`; irrelevant for the app except the "Compapp" API precedent (section 5.3).

### 3.8 n8n (`n8n.multitecua.com` public ingress, `n8n-admin.multitecua.com` IAP)

- Not member-facing except through the renewal webhooks. Database is on the VM (Neon Free rejected, ADR 0062; real backup exists, Supabase named as target, ADR 0064). Workflows live in git `n8n-multitec/workflows` and are operated with `bin/qpc-n8n` through an IAP tunnel.
- Other workflows relevant to the app: `send-renovation-email`, `send-elections-emails` (board elections mail), `membership-errors-notify`, `get-member-row-by-dni`, `whatsapp-notifications`.
- **Gap**: add the two authenticated webhooks the BFF needs (`app-renew`, `app-application-status`), and a Firestore write node for the mirror (or keep the cron). Observe the "no GET side effects, 303 on POST" rules.

### 3.9 WhatsApp (`mt-whatsapp`, WAHA GOWS on quantumpc, no Meta, no cost)

- **Member does**: opens the chat with a `wa.me` link carrying the exact welcome phrase (name, member number, "quiero entrar en la comunidad de WhatsApp de MultitecUA"); the bot replies with the group link when name, number and fee match the Libro. Raffle (sorteo) participation by replying to the number; confirmed raffle tickets are never lost.
- **Rules that bind the app**: the number never writes first (a member who wrote in the last 7 days or an allow-listed group only); a manual burst of 46 to 60 first messages got the number restricted for 24 h and the linked device removed; campaigns go in batches of 3 every 2 h. Unprompted bot messages happen only in a chat the member started (payment, seat, account problems).
- **Data**: board group id, guard state and session in git-ignored `local/` (never in git); raffle config `raffle.json` (book id, `require_paid_up`, `daily_ceiling` 200); Libro tab `Avisos WhatsApp` is the n8n -> Junta group relay.
- **Gap and design**: no API, by decision. The app gives a **button with the exact `wa.me` link** and uses FCM push for anything that WhatsApp would send unprompted. Do not propose the Cloud API or paid providers again.

### 3.10 Junta (board) side (`junta.multitecua.com`, repos `mt-junta-web`, `mt-junta-directiva`)

- Page for the board: procedures, files opened against them (expedientes), step timeline; data published to the cloud by a publisher (`junta-portal` job) and a worker that handles requests made from the page. IAP, board only.
- **App value (phase 3, junta role)**: pending applications counter, today's renewals, quorum count, push for "member pending approval". The approve/reject action **cannot move into the app** without redesigning n8n (`Admin Aproval` is a Gmail `sendAndWait`). Telegram bot `@mt_junta_directiva_bot` already notifies.
- Board decisions needing people-specific data stay out of the app.

### 3.11 Lixa assistant and knowledge base (`mt-knowledge`)

- Corpus of ~70 documents (areas 00-asociacion to 60-tecnologia, sensitive data stripped) built into three tiers: `lixsa-publico`, `lixsa-socios`, `lixsa-junta` (`dist/*.md`, `index.json`). Chatbot "Lixa" answers website visitors from it. Where Lixa runs, its API and its model are **UNVERIFIED** (not found in terraform settings or in the website source).
- **App value**: in-app help with the right tier by role. Needs a Lixa HTTP endpoint with a tier parameter, or the BFF hosts a thin retrieval-plus-LLM call over `dist/lixsa-<tier>.md`. Decision for Sergio; it depends on where Lixa's inference runs (cost).
- Honest state of the old app in the corpus: "UNVERIFIED if published on Google Play or the App Store".

### 3.12 Other member-visible items (links, not integrations)

| Item | URL / location | Auth | App treatment |
|---|---|---|---|
| Socios shared Drive folders (15) | Google Drive | Workspace | deep links (`drive.google.com/...`) |
| Community: Discord, Telegram, WhatsApp, Twitch, YouTube, Instagram, LinkedIn, X | channels list in mt-knowledge `canales-oficiales` | public/private | static list from remote config |
| Linktree | linktr.ee/MultitecUA | public | link |
| EPS video extractor | `eps-video-extractor.multitecua.com` | IAP | link (opens in browser) |
| Books library | `books.multitecua.com` (Calibre-Web; owner unclear: **UNVERIFIED** if association or personal) | own | omit or label as "extra" |
| VPN / remote access | Tailscale subnet router (WireGuard UDP lost on mobile data) | n/a | home-only, omit |
| Admin CMS `admin.multitecua.com` | retired (no response 2026-09-15) | n/a | omit |
| Raffle (sorteo) | `info.multitecua.com/p/sorteo/` (bases) + WhatsApp number | IAP page, WhatsApp | card with link and `wa.me` prefilled text |
| Elections to the board | by mail (`send-elections-emails`); online voting only a roadmap line of the old app | n/a | future: needs census eligibility + secret ballot design |
| Estado de Cuentas / treasury | board only, reconciled daily by `qpc-treasury` | n/a | out of scope, never member-facing |
| Home panels (`apps.local`, `home.local`, `router.local`) | LAN only | n/a | out of scope |

---

## 4. The integration map at a glance

```
                  Flutter app (Android / iOS / web)
                  Google Sign-In -> Firebase Auth -> ID token (1 h)
                              |
                              | HTTPS, Authorization: Bearer <Firebase ID token>
                              v
        +------------------------------------------------------+
        |  mt-app-api   (Cloud Run, public, multitecweb)       |
        |  verifies token, email_verified, hd/domain,          |
        |  loads member card, applies role, rate limits        |
        +--+--------+---------+----------+----------+---------+
           |        |         |          |          |
           v        v         v          v          v
    Firestore   claude-    n8n new     minecraft-   GCS/HTTP static
    app_member_ webhook    authed      allowlist    (events.json,
    card +      service    webhooks    API v1       info index,
    app_*       /api/v1    (renew,     (public      member-minecraft
    (hashed)    (seat)     status)     svc or IAP   JSON)
       ^                                 SA call)
       |  daily/15-min publish (SA quantumpc-agent)
   quantumpc: Libro (Sergio OAuth), Stripe read key, router sync
```

Calls into IAP-gated services (claude-seats UI, minecraft-allowlist UI, mt-info, mcmap) from the BFF are possible
with a **service-account ID token whose audience is the IAP OAuth client id**, but I recommend putting the new
JSON routes on the **already-public companion services** or in the BFF itself, so IAP stays untouched for browsers.

---

## 5. Target architecture: `mt-app-api`

### 5.1 Principles

1. **Thin.** The BFF owns auth, shaping and caching. Business rules stay where they are (n8n, claude-seats,
   minecraft-allowlist). Duplicated rules were the cause of past incidents.
2. **No new credential that can read the census.** The BFF reads mirrors (hashed ids, whitelists) and calls other
   services with its own service account.
3. **Terraform only** (`multitec-terrafrom`, `settings/multitecweb.yaml`, `app.service.mt-app-api`, domain `app-api.multitecua.com`
   via the existing `cloudrun.domain` mapping; no DNS change). Announce, plan -out, apply from the saved plan, re-plan to "No changes".
4. **Public ingress, private logic.** `allow_unauthenticated: true`, `iap.enabled: false`, because mobile cannot pass IAP; the token check is mandatory in
   middleware and has a negative-control test (an expired, a wrong-audience and a wrong-domain token must all return 401).
5. **Idempotent, GET-safe.** GET never creates anything (mail-scanner lesson); mutations are POST with an idempotency key; redirects after POST use 303.
6. **Plain errors.** Every refusal is a stable `code` the app translates (es/en), never raw text (Sergio's "no ugly errors" rule from seats).

### 5.2 Auth

- Sign-in: Google Sign-In -> Firebase Auth. Enable the Google provider in the Identity Platform of **`multitecweb`**
  (add the sign-in, authorised domains and an Android/iOS/web app via `google_firebase_*_app` in Terraform) or adopt the existing
  `multitec-app-prod` project into Terraform. Recommendation: **`multitecweb`** (same project as Firestore mirrors,
  Secret Manager, the seats service); migrate the old app's schedule data once. Decision for Sergio; the old project is outside Terraform today.
- Verification in the BFF: verify signature and `aud`/`iss` for the Firebase project, `email_verified`, expiry; tier = `member`
  iff email domain is `multitecua.com`, else `visitor`. Then load `app_member_card/{sha256(email)}`; require `account_active` and the
  status for member-only routes. Because Firebase refresh tokens outlive a Workspace suspension, **the card check, not the token, is the revocation
  mechanism** (a baja flips `account_active` within the mirror's refresh time; ID-token life is 1 h). Also call `revokeRefreshTokens` from the nightly job for bajas.
- Add **Firebase App Check** (Play Integrity, App Attest, reCAPTCHA Enterprise on web) so the public endpoint is not an open scraping API.
- Role `junta`: from the same group used by `roles.yaml`, mirrored into the card; never trust a client claim.
- Apple sign-in: App Store guidelines 4.8 apply if other third-party logins are offered; with Google only for a members' club this is probably
  acceptable but **UNVERIFIED**; check before first review.

### 5.3 Precedent in this estate

`compapp-back` (project `mt-general-reseller`, `compapp-api.apps.multitecua.com`): Cloud Run, public (`allow_unauthenticated: true`),
Firebase Admin on its own service account, Firestore database `compapp`, push through `messaging_senders`, startup probe on `/health`,
env file mounted from Secret Manager. Copy its Terraform shape (Firebase app, FCM sender, probe, `minimal_project_roles`).

### 5.4 Endpoint table

Auth column: **V** = visitor token (any Firebase user), **M** = member token plus active card, **J** = member + role junta, **P** = public (no token, rate-limited).

| Endpoint | Method | Backing source | Auth | Notes |
|---|---|---|---|---|
| `/v1/me` | GET | `app_member_card/{sha256(email)}` (Firestore) | M (V gets `state: visitor`) | number, first name, `member_until`, `days_left`, `account_active`, `role`, locale |
| `/v1/membership` | GET | card + live Stripe subscription by `stripe_customer_id` | M | status label, next charge, `cancel_at_period_end`, `renewal_due` boolean |
| `/v1/membership/renew` | POST | **n8n webhook `app-renew`** (new) | M | returns `{url}`; keeps days (trial_end = old expiry); handles "already subscribed" -> portal |
| `/v1/membership/portal` | POST | Stripe billing portal session (BFF restricted key) | M | `{url}`; return URL = deep link `multitec://membership` |
| `/v1/membership/join` | POST | Stripe Payment Link (phase 1) or Checkout Session built with the same custom-field keys (phase 2) | V | returns `{url}`; same fields as the website so n8n classifies it identically |
| `/v1/membership/application` | GET | n8n webhook `app-application-status` (new) or card `status` | V | states: `none`, `paid_pending_approval`, `approved`, `rejected_refunded`, `readmitted` |
| `/v1/membership/cancel-info` | GET | static copy (mt-knowledge `darse-de-baja`) + card | M | explains paid-year rule, seat separate; action goes to portal |
| `/v1/claude/seat` | GET | claude-seats `/api/v1/seat` (new, public companion) | M | status, tier, capacity free/total, next charge |
| `/v1/claude/seat/subscribe` | POST | claude-seats `/api/v1/seat/subscribe` (new) | M | `{tier}` -> `{url}` Checkout; same anchor 28 |
| `/v1/claude/seat/portal` | POST | claude-seats `/portal` logic | M | `{url}` |
| `/v1/minecraft/status` | GET | feed `member-minecraft` (home-published JSON, TTL 30 min) | M | online, version, MOTD, my entries, acceptance marks |
| `/v1/minecraft/allow` | POST | minecraft-allowlist `/api/v1/register` (new) | M | `{label, source: "request"|"typed", ip?}`; BFF forwards client IP; max 10 |
| `/v1/minecraft/allow/{id}` | DELETE | minecraft-allowlist `/api/v1/revoke` (new) | M | |
| `/v1/minecraft/links` | GET | remote config | M | map URL, join guides, Bedrock/Switch DNS notes |
| `/v1/events` | GET | `multitecua.com/api/events.json` (new static) cached 5 min, ETag | P | whole calendar, es/en; or direct from the site |
| `/v1/events/{id}/rsvp` | PUT / DELETE | Firestore `app_event_rsvp/{id}/attendees/{uid}` | M | replaces old `schedule/*/attendees` |
| `/v1/events/{id}/ics` | GET | built from events.json | P | calendar download |
| `/v1/info` | GET | `app-index.json` from mt-info build (GCS) filtered by role | M / J | titles, summaries, audience, URL |
| `/v1/info/{slug}` | GET | `info.multitecua.com/p/<slug>/` source or redirect | M / J | phase 1 returns external URL |
| `/v1/deploy/apps` | GET | Firestore `mt-autodespliegue` by verified email (read-only SA) | M | app names, URL, status, quota used |
| `/v1/links` | GET | remote config | P | Discord, Telegram, WhatsApp, YouTube, Drive folders, Linktree, cohetes, gamejam |
| `/v1/whatsapp/join-link` | GET | built here: `wa.me/<association number>?text=<exact welcome phrase with number and name>` | M | no `%` literals in the template (known double-decode trap) |
| `/v1/assistant` | POST | Lixa (UNVERIFIED) with tier by role | M / P (public tier) | rate limited, no memory of personal data |
| `/v1/push/register` | POST | Firestore `app_devices/{uid}/{token}` | M | topics: events, renewal, seat, minecraft, junta |
| `/v1/junta/summary` | GET | aggregates only (`collect_members`-style) | J | counts, pending approvals, renewals |
| `/healthz` | GET | none | P | startup probe, no Firestore call |

Internal (not for the app): `POST /internal/publish-card` (no, quantumpc writes Firestore directly through its SA, no endpoint needed).

### 5.5 What each backing source still needs (the work list)

| # | Change | Repo | Size | Blocks |
|---|---|---|---|---|
| 1 | `mt-app-api` service + Terraform block + secrets + SA roles (`datastore.user`, secret accessor, Stripe key) | multitec-terrafrom, new repo | M | all |
| 2 | Identity Platform: Google provider, apps (Android, iOS, web), authorised domains, App Check | multitec-terrafrom | S | login |
| 3 | `app_member_card` publisher (extend `qpc-member-phones` pattern or `qpc-portal-feed`) | quantumpc | S | `/v1/me` |
| 4 | Fix early-renewal day loss + duplicate guard in n8n membership workflow | n8n-multitec | S | `/renew` promotion |
| 5 | n8n webhooks `app-renew`, `app-application-status` (authenticated) | n8n-multitec | M | renew, application |
| 6 | `/api/v1/seat*` on `claude-seats-webhook` (public companion, ID-token + signed email) | claude-seats | M | Claude card |
| 7 | `/api/v1/register|revoke|mine` on minecraft-allowlist (public companion or SA-to-IAP) + client-IP forwarding | minecraft-allowlist | M | Minecraft card |
| 8 | Publish `events.json` as `/api/events.json` in the site build, with CORS | multiweb (develop first) | S | events |
| 9 | `app-index.json` build step in mt-info | mt-info | S | info |
| 10 | Staleness fix for member card (n8n writes mirror, or live Stripe override) | n8n-multitec / BFF | M | trust in "paid until" |
| 11 | Stripe restricted key for the BFF (read customers, subscriptions; write portal sessions, checkout sessions) | Stripe + Secret Manager | S | portal, join |
| 12 | FCM sender for `mt-app-api` (like Compapp) | multitec-terrafrom | S | push |
| 13 | Decide Lixa endpoint | mt-knowledge / ? | ? | assistant |

---

## 6. Risks and open decisions (for Sergio)

| # | Risk or decision | Why it matters |
|---|---|---|
| R1 | **Staleness of "paid until"** (feed TTL 48 h, mirror daily) | A renewing member sees "expired"; support load. Needs fix 10 before launch. |
| R2 | **Early-renewal day loss and double charge** not confirmed fixed in the workflow | The app's Renew button would multiply the complaints. |
| R3 | **App Store / Play rules for payments.** Membership dues of a real-world association and a monthly Claude seat resale are paid outside the app (Stripe in browser). Apple 3.1.1 / 3.1.3 and Play billing policy treatment of the seat (a digital service) is **UNVERIFIED**. Phase 1 should open the browser, never in-app card entry. | Rejection risk. |
| R4 | **Native Checkout requires the same custom fields** (DNI, phone, UA relation) the Payment Link collects; n8n stops and the application never reaches the board if one is missing. Keep the Payment Link until a field-by-field parity test passes. | Silent signup failures. |
| R5 | **Public endpoint abuse**: App Check, per-uid and per-IP limits, no enumeration (always `sha256(email)`; 404 and 403 look the same). | Data scraping. |
| R6 | **Privacy**: the card mirror must stay name-free and phone-free; never read `Bajas`; never ship DNI to the device. A DNI is needed only server-side during signup/renewal, never returned. | Legal (GDPR) and trust; the association already published rules for this. |
| R7 | **Terraform drift in `multitecweb`** (56 destroys seen 2026-09-04, UNVERIFIED now) | An apply could remove seats or portal pieces. Plan first, apply from a saved plan only if clean. |
| R8 | **Firebase project choice** (`multitec-app-prod` outside Terraform vs `multitecweb`) and who owns it | Auth users, FCM keys, app ids are bound to the project. |
| R9 | **IAP vs public ingress** for the BFF is a deliberate exception to "everything behind IAP"; document it in an ADR in `quantumpc-management-agent` | Future auditors will flag it. |
| R10 | **Minecraft move to Oracle** will change the host/IP and the sync path | Keep addresses in remote config; allowlist logic may move. |
| R11 | **WhatsApp ban risk** if the app ever drives mass `wa.me` opens or someone automates from the number | App only offers a link per member; never a bulk action. |
| R12 | **Elections online** need a secret-ballot design and eligibility (fee in force at the cut date); not a quick feature | Do not promise in v2.0. |
| R13 | Billing-account quota for new GCP projects is full (autodespliegue) | Another reason to stay in `multitecweb`. |
| R14 | **Lixa** hosting and cost are unknown | Assistant feature may slip. |

---

## 7. Suggested phasing

- **Phase 0 (no backend change)**: Flutter app with Google Sign-In (Firebase), `events.json` fetched from the site (needs item 8), link catalogue (`/v1/links` as a static JSON in the repo or Remote Config), deep links to every service, wa.me join button. Works for members and visitors; the member card is "open the portal".
- **Phase 1 (BFF + card)**: items 1, 2, 3, 11; endpoints `/v1/me`, `/v1/membership`, `/membership/portal`, `/v1/events`, `/v1/links`, `/v1/push/register`. Read the card from the Neon feeds as a shortcut if item 3 slips.
- **Phase 2 (money flows)**: items 4, 5, 10; `/membership/renew`, `/application`, `/join`; Claude seat (item 6).
- **Phase 3 (services)**: Minecraft (7), info hub (9), autodespliegue read-only, assistant (13), junta view.
- **Always**: every item ships with a deterministic check and a negative control (token tests, hashed-id lookup test, a renewal that must preserve days, a non-member that must get 403).

## 8. Source index

Memory: `asientos-de-claude`, `autodespliegue-mt`, `socios-bajas-y-renovacion-stripe`, `early-renewal-loses-days`, `multitec-administracion` (not read in depth), `mt-info-hub-de-socios`, `n8n-y-correo`, `whatsapp-business-multitec-sin-meta`, `crecimiento-multitecua`, `apps-externas-mt-general-reseller`, `gamejam-alicante-ggj`, `dominio-por-servicio-cloud-run`, `apps-local-launcher`, `compapp-devops`, `minecraft-*` index lines.
Repos: `claude-seats` (`app/main.py`, `phones.py`, README), `minecraft-allowlist` (`app/main.py`), `n8n-multitec` (`workflows/*.json`, `apps-script/libro-de-miembros`), `mt-info` (`roles.yaml`, README), `mt-knowledge` (`knowledge/10-socios`, `20-servicios`), `multiweb` (`i18n/events.json`, `src/inscripcion.html`), `multitec-app` (`firebase.json`, `lib/features/schedule`), `mt-whatsapp` (`CLAUDE.md`, `raffle.json`), `mt-autodespliegue` (README), `multitec-terrafrom` (`settings/multitecweb.yaml`, `mtgeneralreseller.yaml`, `gcp.firebase-*.tf`).
ADRs: 0016, 0036, 0037, 0047, 0051, 0059, 0060, 0062, 0064, 0075 and 0096 (Apps Script).
Not read in depth (UNVERIFIED claims limited to what is stated above): `multitec-administracion.md` (27 KB), `minecraft-servidor.md`, `webs-de-multitec.md`, `identidades-google.md`, `iap-y-despliegue.md`, `tesoreria-estado-de-cuentas.md`; `mt-junta-web` code; `icaroRS` API; the rocket telemetry app.

# 02 - Member portal inventory (socios.multitecua.com)

Research for the Multitec app v2 redesign. Read-only study of the portal repo, the house-side
docs and the publisher scripts. The live portal was not contacted. No member data, secrets or
internal identifiers are reproduced; only shapes.

Sources read: `mt-private-portal` (MULTITEC.md, CLAUDE.md, `docs/multitec/*`, ADRs 0001-0003,
UPSTREAM-TOUCHPOINTS), agent repo `docs/portal/integrations.md` and `portal-state.json`
(export dated 2026-11-11), ADR 0028/0051/0063/0064, `docs/research/portal-cold-start.md`,
`bin/qpc-portal*` and the memory note on the portal.

## 1. What the portal is

- A **fork of Homarr** (self-hosted dashboard, Next.js + Auth.js + tRPC + Drizzle), public repo.
  Rule number one of the fork: stay mergeable with upstream, so almost all Multitec logic is
  *outside* the fork (publisher scripts on the house server, widget definitions stored in
  Homarr's own database).
- It is **not a real application**. It is two *boards* (grids of tiles). 150 of the 194 board
  items are plain link tiles (an icon and an href). Only 17 tiles carry information.
- Runs as one Cloud Run service (min instances 0, max 1) behind **Google IAP** directly (no load
  balancer), database on **Neon free tier** (Postgres 17, Frankfurt), bundled Redis, icons and
  feeds in GCS buckets.
- Everything a member sees is either (a) a link out to another system, or (b) a tile rendered
  from a small JSON "feed" that a script publishes.

## 2. Role model

| Role | How decided | Sees |
|---|---|---|
| Socio (member) | Any Google Workspace account in the association domain that passes IAP. Account auto-created at first visit and added to the Homarr group `everyone` on every sign-in. | Board `socios` (title "Portal de socios", view-only). Lands there because the `everyone` group's home board is set. |
| Junta (board) | Membership of one Workspace mail group (the portal-admin group). A scheduled job exports its member list to a file the portal reads read-only; **fails closed** (no file, nobody is admin). Admin = Homarr `admin` (can edit boards). | Board `direccion` ("Junta directiva") plus edit rights on both boards. Visible only to a junta-admin credential group. |
| Machine admin | One allow-listed service account (`*.gserviceaccount.com`) used by the agent to administer boards through Homarr's tRPC API. | Everything; not a human role. |

Notes:
- IAP gives no groups claim, so roles are resolved server-side, never from the request.
- New boards are invisible to members until the `everyone` group is granted view (per-board
  permission). Members cannot create boards.
- The other member-facing sites have their own role lists: the info hub (`info.multitecua.com`)
  uses `junta | socios` per page via an email-to-role file; the Claude seats site and the
  autodespliegue panel use their own checks (member activity flag in Firestore).
- Role semantics worth keeping in the app: **socio** (any active member), **junta** (board),
  plus narrow groups (e.g. Claude admins) that open single junta-only pages to a few people.

## 3. Inventory by domain

Legend. **Source**: where the data comes from. **Who**: member or junta. **Fresh**: how old the
data can be. **Reach**: can a mobile app get it directly?
- A = public, no auth needed. B = behind Google IAP (app needs a Google ID token for the IAP
  client, then it works without a backend). C = needs a new backend/API because the data lives
  in a private bucket, a house server, a spreadsheet or a secret-holding job.

### 3.1 Membership status and renewal (socio, personalised)

| Item | What the member sees | Source | Who | Fresh | Reach |
|---|---|---|---|---|---|
| Tile "Tu ficha de socio" (feed `member-membership`) | Greeting by first name, member number, "fee valid until <date>", days left, a ring showing share of the year left, colour state (green / yellow under 30 days / red lapsed), account active flag, date of last payment | The members' book (a Google Sheet kept by humans) via the `qpc-members audit` job, joined by email; feed is keyed by email and the portal returns only the caller's row | Socio (own row only) | Hourly cron, but depends on a daily-expiring credential, so tolerated up to 48 h | C (sheet is private, needs domain-wide delegation) |
| Link "Administrar suscripcion" -> `/api/subscription` | Redirect into Stripe's billing portal if the member has a live membership subscription; otherwise a "Mi suscripcion" page with their standing and their personal renewal link | Fork route: feed `member-subscription` (join of book + Stripe customers/subscriptions, hourly) then a live Stripe check; renewal link goes to an n8n webhook with a per-member token | Socio | Feed 1 h, Stripe check live | C (Stripe secret key, token links) |
| Feed `member-subscription` fields | Stripe subscription state, auto-renews or not, Stripe valid-until, manual-payment flag, renewal URL | Stripe API (restricted read key) + the book + a renewal tracking sheet | Socio (own) | Hourly | C |
| Renewal / bajas flow (outside the portal) | Members pay by a generic Stripe link or a personal renewal link; leavers go to a "Bajas" tab; readmission is automatic in n8n | n8n workflows + Sheets + Stripe | Socio/junta | Event-driven | C |

Pain: paying early with the generic link loses days (known issue); the app should always use the
member-specific link or the Stripe portal. Member identity everywhere is the **corporate Google
address**; the Stripe customer often carries the personal address, hence the matching logic.

### 3.2 Payments / Stripe

| Item | What is shown | Source | Who | Fresh | Reach |
|---|---|---|---|---|---|
| "Cobros por Stripe" tile | Charges this month (count and total), active subscriptions, "no failed payments" | Stripe API, restricted key (can read subscriptions, customers, payment intents; NOT charges or invoices) | Junta | Hourly | C |
| Stripe dashboard, PayPal, SumUp, Patreon links | Link tiles | Static | Junta | n/a | n/a (deep links) |
| Link to the accounting firm's invoices | Link into the info hub page | Static | Junta | n/a | B |
| "Estado de cuentas 2026" | Link to a Google Sheet (a daily reconciliation job updates it; the budget app itself is end-to-end encrypted and cannot be tapped) | Sheet | Junta | Daily | C |

### 3.3 Claude seats / AI subscriptions

| Item | What is shown | Source | Who | Fresh | Reach |
|---|---|---|---|---|---|
| "Claude: plazas del programa" (member) | Ring: members with a seat out of the programme ceiling, places left | Feed `claude-seats` (seats service state, observed by a cloud job that has the claude.ai session) | Socio | Hourly, observation may be older | C |
| "Plazas de Claude" (junta) | Bought seats vs in use, requests, queued actions, renewal date | Same feed, different template | Junta | Hourly | C |
| Links: "Solicitar Claude Max 50%", "Administrar Claude Max" | Open the seats site (`claude.multitecua.com`) request page and its Stripe-backed portal | Separate Cloud Run app, own auth | Socio | Live | B (separate app with its own API) |
| Junta links: "extension de sesion", "vista de junta" | Admin pages of the seats site | Same app | Junta | Live | B |
| Other AI subscriptions (two ChatGPT plans) | Link tiles | Static | Socio | n/a | n/a |

Seats caveat: the underlying vendor has no API for the Team plan; operations run through a robot
browser job, with a hard billing deadline on the 28th of each month. The portal only *shows*
state; requests and approvals happen in the seats site and in a group mail thread.

### 3.4 Minecraft

| Item | What is shown | Source | Who | Fresh | Reach |
|---|---|---|---|---|---|
| "Tu acceso a Minecraft" | Personal: "your access is valid N more days", expiry date, labels of authorised addresses, ring | Feed `member-minecraft`, from the allowlist service's JSON object in GCS (IP allowlist with 365-day TTL, keyed by who added it) | Socio (own) | 10 min | C (private bucket) |
| "Minecraft: estado" | On/off, players online (names), version, authorised player count | Feed `minecraft`, from a status JSON that the house publishes to a bucket every 5 min | Socio | 10 min | C (bucket; the status page `minecraft.multitecua.com` already reads it, so could expose a public JSON) |
| "Minecraft: darse de alta" | Link to the allowlist self-service site (add your current IP) | Separate app behind IAP | Socio | Live | B |
| World map 3D / 2D | Links to the map site; embed was blocked by `X-Frame-Options` | Separate app behind IAP | Socio | Tiles refreshed periodically | B (open in webview or native map later) |

Context for design: the server is allow-listed by IP; any "connect" screen in the app must help
the member register their address and show remaining validity. No operators, no public access.

### 3.5 Library (books)

| Item | What is shown | Source | Who | Fresh | Reach |
|---|---|---|---|---|---|
| "Biblioteca de libros" tile | Total books, latest book, "added N days ago" | Feed `books`: scrapes the public catalogue pages | Socio | Hourly | **A** (catalogue is public) |
| Link "Books Multitec" | Calibre-Web catalogue; OPDS feed answers anonymously | Calibre-Web on the house server, reached via a reverse SSH tunnel and Cloud Run ingress | Socio | Live | **A** (OPDS gives titles, authors, dates; app could browse natively) |

Fragility: the library depends on the house server and a tunnel; if the house is off the
catalogue is off.

### 3.6 Community, social, Discord

| Item | What is shown | Source | Who | Fresh | Reach |
|---|---|---|---|---|---|
| "Discord: quien esta conectado" | Count online, names, which voice channels have people | Feed `discord` from Discord's public guild widget JSON | Socio | 10 min | **A** (public widget endpoint) |
| Community links | Telegram channel, Discord, Twitch, WhatsApp community | Static | Socio | n/a | n/a |
| "Siguenos" | YouTube, LinkedIn, X, Instagram, Linktree | Static | Socio | n/a | n/a |
| "Multitec en GitHub" | Repos, followers, stars (statGrid) | GitHub public API | Socio | Hourly | **A** |
| GitHub (junta) | Five repos with recent movement | `gh` API with a token | Junta | Hourly | C (token) |
| Community Builders listing | "Profile reviewed N months ago" | Public directory site | Junta | Hourly | **A** |

### 3.7 Drive, documents, Google Workspace

| Item | What is shown | Source | Who | Fresh | Reach |
|---|---|---|---|---|---|
| Section "Carpetas del Drive" (socios) | 15 link tiles to shared folders and shared drives: official logo, statutes and rules, templates, projects, photos, brand book, events, procedures, policies | Static links | Socio | n/a | n/a (deep links; Drive permissions apply) |
| "Novedades en el Drive" | Last 8-12 files added or changed in the socios shared drive: name, who, when | Feed `drive-latest` via Drive API with the delegated key (file names are published, deliberately only the socios drive) | Socio | Hourly | C (Drive API with delegation) |
| Section "Google Workspace" | Calendar, Chat, Meet, Mail, Shared drive, Members directory (Google Contacts) | Static links | Socio | n/a | n/a (native Google apps or deep links) |
| Junta: shared drives and about 16 folders | Treasury, invoices, elections, assemblies, legal, secretariat, templates, economic reports, coordination | Static links | Junta | n/a | n/a |
| Junta documents | Board doc, Claude seats doc, accounts doc, Members book (sheet), procedures site, growth sheet | Static links | Junta | n/a | n/a |

### 3.8 Events / GameJam / rockets / tools

| Item | What is shown | Source | Who | Reach |
|---|---|---|---|---|
| GameJam (socio) | A single link to the GameJam site | Static | Socio | A/B (public site) |
| GameJam (junta) | 13 tiles: Eventbrite orders and tickets, jury criteria, participants, organisation sheets, global jam account and Slack, start.gg, jam mail groups | Static links | Junta | n/a |
| Coheteria (socio) | Rocket workshop site, Icaro, flight telemetry panel (telemetry has no JSON endpoint, so no tile) | Links to separate apps | Socio | B / unknown |
| Herramientas | EPS video extractor | Link to separate app | Socio | B |
| Events wheel on the public website, WhatsApp events scan, UACloud announcements, EPS room booking | **Not in the portal**; operated by agents/skills | Public website data | Public | A (website) |

### 3.9 Self-deployment (Cloud) and n8n

| Item | What is shown | Source | Who | Reach |
|---|---|---|---|---|
| Autodespliegue ("deploy" panel) | **Not on the portal board.** Separate panel (IAP, members flagged active in Firestore), an MCP endpoint for coding agents, and member apps at `<app>.run.multitecua.com` | Separate system | Socio (active) | B (own API) |
| n8n and n8n admin | Junta link tiles ("Automatizacion"). A failed-runs tile was blocked (no API key) | Static | Junta | B |
| Mail groups for n8n | Link tile | Static | Junta | n/a |

### 3.10 Info hub and web content

| Item | What is shown | Source | Who | Reach |
|---|---|---|---|---|
| Info hub (`info.multitecua.com`) | Fast static site: announcements, documents, guides, links; raffle pages (opened to members by a timer); accounting-firm invoices page; Claude session guide | Prerendered HTML in nginx, role per page (junta or socios) from an email-to-role file | Socio / junta | B (static HTML behind IAP) |
| "Web de Multitec", "CMS de la web", "Preview de la web" | Public site link (socio); CMS and dev preview (junta) | Static | Both | A / B |
| Junta procedures site (`junta.multitecua.com`) | Procedures, cases ("expedientes") opened against them, timelines, buttons that queue actions | Firestore, worker polls every minute, publisher every 15 min | Junta | B |
| "Este portal" | Link to the portal itself | Static | Junta | n/a |

The info hub was created **to replace the portal for static content** because the portal is slow.
Everything text-like for members is intended to live there, not in the portal.

### 3.11 Junta-only operations tiles (direccion board)

| Item | What is shown | Source | Fresh | Reach |
|---|---|---|---|---|
| "Libro de miembros" | Active members, overdue fees, members with no mail account, accounts with no member behind; licence usage ring | Feed `members` (aggregate, nobody named) from the book + Workspace directory | Hourly (up to 48 h tolerated) | C |
| "Servicios en el servidor de casa" | N of 4 services active with uptime lines (Minecraft, world map, library, backups) | Feed `mt-servicios`: `docker ps` on the house server | 10 min | C (house only; ADR forbids the cloud reaching into the house) |
| "Copias fuera de casa" | Age of newest object per offsite backup prefix | GCS listing | Hourly | C |
| "Neon" | Storage used of 512 MB, number of tables | Postgres query | Hourly | C |
| Homarr releases | Upstream release list (native widget) | GitHub | Native | A |
| Notebook widget | Free text note on each board (text, editable by admin) | Homarr DB | Live | C |
| Tiles with 9 customApi widgets in total on this board | (the above) | | | |
| Link tiles by category | Social networks (15), general accounts (12, includes shared mailboxes that are logins for third-party tools), accounts and payments (7), infrastructure (cloud, Stripe, Neon, GitHub, backups, router, cameras, plus mail groups), purchases (5), people and teams (mail groups), web and content, automation | Static | n/a | n/a |
| Mail groups as tiles (about 29) | Each group of the domain placed beside the service it governs | Static, classified in a config file; live list from Cloud Identity | n/a | n/a |

### 3.12 WhatsApp and other agents

No WhatsApp feature is on the portal. Related systems feed the board by other channels (member
notices go to the board's Telegram, the raffle runs from WhatsApp and the info hub). The app
should treat these as separate notification sources, not portal data.

## 4. How data reaches the portal (architecture for the app to replace)

1. A set of **collectors** (Python, `qpc-portal-feed`) run on the house server by cron: fast
   bundle every 10 min (house services, Minecraft status, personal Minecraft access, Discord),
   slow bundle hourly (seats, GitHub, community directory, backups, DB size, Drive latest, books,
   members, personal membership, Stripe, personal subscription).
2. Each bundle is written as **one JSON object** to a private GCS bucket (earlier it was a Neon
   row; that cost compute hours, ADR 0063).
3. The fork reads the bundle through a read-only bucket mount and serves
   `/api/multitec/feed/<name>` (shared) or `/api/multitec/feed/me/<name>` (personalised: filtered
   server side to the caller's email; names starting with `member-` are refused on the shared
   path). Responses are `private, no-store`.
4. Tiles are Homarr `customApi` widgets whose JSX templates are declared by a script and stored
   in Homarr's DB. Collectors publish the finished **sentence and colour** (the logic lives in
   Python) so templates stay dumb.
5. Identity into the fork: IAP signed JWT (ES256, audience pinned) verified in a new Auth.js
   provider; the personalised tile calls its feed with a signed identity header that is only
   sent to loopback.
6. A freshness check (`stale`) per feed warns when a collector stops (silent failure is the
   main risk: tiles keep rendering stale numbers).
7. ADR 0064 (accepted) plans moving collectors into Cloud Run jobs so the portal does not depend on
   the house; two (Minecraft status and house services) stay house-sourced. The home cron was
   still the active publisher when this was read; phase one status should be re-checked.

**Public-ish data (no auth needed):** Discord widget, GitHub org API, community directory,
Calibre-Web catalogue and OPDS, public website. **IAP-reachable:** the portal's own feed
endpoints, info hub, seats site, allowlist site, autodespliegue panel, junta site. **Needs a new
backend:** anything from the members' book, Stripe, the allowlist bucket, the status bucket,
Drive file lists, backup state, house services.

## 5. Pain points

Measured in `docs/research/portal-cold-start.md` (2026-09-25) and the memory note:

1. **Cold start: about 13 s of blank page** for almost every member visit (min instances 0, 20
   cold starts in 14 days). Breakdown at the time: 3.3 s migrations with Neon asleep, a probe
   whose first attempt is fixed at 10 s, 2.6 s first render.
2. **Page weight 1.33 MB, 94 % base64 icons** inlined in the HTML (uncached). Fixed 2026-09-25:
   icons as WebP files in a bucket.
3. After mitigation: loading screen at 1 s, board at about 5.5 s cold, 0.42 s and 81 KB warm.
   The mitigation is a loading screen in nginx, a TCP probe and migrations moved to the build.
   Still a cold start; "keep it warm" is rejected because it keeps Neon awake and burns the free
   100 CU-hours (suspension around day 17 of the month).
4. **Neon free tier**: 100 CU-hours per project per month, 5 min autosuspend that cannot be
   disabled; a cron touching the DB more than every 6 minutes burns the quota. The first feed
   cron nearly exhausted it in September; feeds moved to a bucket.
5. **Single instance cap (max 1)** because several instances need paid Redis; a growing app
   cannot scale out with this shape.
6. **Mobile layout**: three breakpoints (0, 700, 1200 px), square cells, so the same tile shows
   at very different sizes; desktop-mode on phones gives the tablet layout. Tiles are 1 row to
   avoid giant boxes with little text.
7. **Mostly links**: 77 % of the board is link tiles to other tools; the member jumps between
   many sites with separate logins/behaviours. No notifications, no offline, no search.
8. **Hard-to-change design**: templates are JSX in a web form with no tests; layout and fonts
   limited to Homarr; fork must stay merge-compatible, so UI changes are expensive.
9. **Silent staleness**: publisher stops, tiles keep showing history; several feeds depend on a
   credential that expires daily (members and membership tolerated up to 48 h).
10. **Dependency on the house server**: Minecraft status, services, the library and several
    collectors originate at home. ADR 0012: the cloud never connects into the house.
11. **Sharp admin edges**: board save replaces all permissions; new boards invisible to members;
    per-user home board overrides group home board.
12. **Accessibility and language**: Spanish-first pages (a rule from the association), light/dark
    theme button required on every Multitec web.

## 6. Constraints and decisions that the app must respect

- Spanish first, English side by side (members read Spanish). No mention of the maintainer on
  member pages. Light and dark theme toggle on every web or app.
- Member identity = corporate Google account (IAP). Do not ask for another credential.
- Never show other members' data. Personal feeds are filtered server side by email.
- Do not publish postal addresses, phone numbers or comments from the members' book.
- No credential unattended from a person's own Google account; use service accounts.
- GCP changes only through Terraform; the cloud never opens connections towards the house.
- The portal and the new app will coexist for a time; the fork stays untouched except for the
  registered touchpoints.

## 7. Auth feasibility for a Flutter app (to verify, not proven here)

- IAP on Cloud Run accepts a Google **ID token** whose audience is the IAP OAuth client id, sent
  as `Authorization: Bearer`. A mobile app signing in with Google and requesting an ID token for
  that audience can call IAP-protected endpoints directly, without a cookie. The app must also
  hold the right domain restriction (workspace domain). This is the documented "programmatic
  access" path and is the same method the agent uses with a self-signed JWT. Needs a spike on
  Android, iOS and web (web needs CORS and a different flow).
- The portal's own personalised feed endpoint trusts the IAP assertion header, so an app calling
  the portal through IAP gets the same filtering. Better: build a **small dedicated member API**
  (Cloud Run, Firestore/Postgres) that reads the same bundles and does its own role resolution.
- Public data (Discord, GitHub, OPDS, website events) can be fetched by the app directly but
  should preferably be proxied and cached by the backend (CORS, rate limits, consistency).

## 8. Prioritised plan

### Must be in app v1
1. Google sign-in with the association account, role resolution (socio / junta) from the existing
   groups export; the cold start must disappear (the app must not depend on a scale-to-zero page).
2. **My membership card**: member number, fee valid until, days left and state colour, last
   payment, account state. (Feed `member-membership` shape.)
3. **Renew / manage subscription**: deep link to the Stripe billing portal or the member's own
   renewal link, with the live check (the `/api/subscription` logic) and a clear "pay manually"
   state.
4. **My Minecraft access**: validity, expiry, labelled addresses, plus the self-service "authorise
   my current address" action, and server status (on/off, players, version).
5. **Claude programme**: places left in the programme and a link/flow to request a seat or manage
   the subscription.
6. **Quick links** grouped as today (Workspace apps, Drive folders, community, social, rockets,
   GameJam, tools), opened as deep links; with search and favourites.
7. Light/dark theme, Spanish first with English, fast first paint, offline cache of the last good
   data with "updated N min ago".

### Must be in app v2
1. **Notifications** (push): fee about to expire, seat approved, raffle opening, announcements
   (replaces the Telegram/WhatsApp ad hoc channels for members).
2. **Info hub content** natively (announcements, documents, guides, raffle pages), with the
   role-based visibility and timed opening.
3. **Library**: native catalogue browser over OPDS (search, latest additions, deep link to read).
4. **Community presence**: Discord who is online and voice channels, GitHub organisation stats.
5. **Drive news** (latest files in the socios drive) with deep links.
6. **Events** (GameJam and association events) from the public website data.
7. **Autodespliegue**: status of the member's own projects and a link to the panel.
8. **Junta mode** (role-gated): members aggregate, overdue fees, Stripe monthly summary, seats
   usage, backup freshness, house services, Neon/DB health, procedures and cases from the junta
   site, approval buttons.

### Later
1. Junta tools that are mostly outbound links (about 113 tiles: social accounts, shared account
   mailboxes, purchases, mail groups). Keep as a searchable, grouped link directory first; build
   native screens only for what is used weekly.
2. In-app map of the Minecraft world and flight telemetry (needs endpoints first).
3. Full in-app approvals for seat requests, invoice emission, expediente creation (these live in
   other systems with their own APIs).
4. Twitch/YouTube live tiles (no credentials exist yet), n8n failed-runs tile (needs an n8n API
   key), Google spend vs budget (needs billing viewer role).
5. Members book self-service edits (email/name change) through a safe API, not by hand.
6. Offline mode and widgets (home-screen widget for fee status and Minecraft status).

## 9. Backend implications (so the app does not repeat the portal's mistakes)

- Do not store member data in the repo or build artefacts; the personalised endpoints must
  filter server side by authenticated email, exactly as `/feed/me/<name>` does.
- Prefer one **member API** (Cloud Run, min instances 1 or a fast cold start, or Firestore +
  edge cache) that reads the same feed bundles from the bucket, rather than the Homarr fork.
- Reuse the collectors as-is (they already publish clean, self-describing JSON with the
  sentence and colour computed); add a stable, versioned schema and an ETag/`updatedAt` so the
  app shows freshness and can detect a dead publisher.
- Keep data fetched by the app small; avoid image inlining (the cause of the 1.33 MB page).
- Watch the free tiers: Neon compute hours, Stripe restricted key scope (no charges or invoices),
  and the daily-expiring credential behind the members feeds (use a service account with
  delegation; the migration to Cloud Run jobs in ADR 0064 should be finished first).

## 10. Open questions and unverified items

- Current publisher location (home cron vs Cloud Run job, ADR 0064 phase one) was not
  re-verified live.
- IAP programmatic access from a Flutter app (all three targets) is a design assumption.
- Exact current set of tiles may differ from the 2026-11-11 export (items are edited in the UI).
- Not inspected: individual junta notebook text contents, member counts, Stripe numbers
  (deliberately not copied).

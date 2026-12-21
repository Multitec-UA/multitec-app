# 05 - Product plan: Multitec app v2

One app that replaces the member portal (socios.multitecua.com) and gathers membership,
renewals, the Claude programme, Cloud (Autodespliegue), Minecraft, events, the library,
community and the board's tools. Inputs: `research/01..04`.

## 0. The core (Sergio, 2026-11-28)

**The app is first a subscription manager, everything else second.** Two subscriptions, the
same visual treatment for both:

| Subscription | The member must see at a glance | And be able to do in two taps |
|---|---|---|
| **Cuota de socio Multitec** | days left (big ring), paid until, state colour, next charge or "no automatic renewal", last payment | subscribe / renew (without losing days), pay, change card, see invoices, cancel (with what happens after, explained) |
| **Claude Team (seat)** | tier, state, next charge (anchored to day 28), places left in the programme | request a seat, pay, change tier, cancel |

Rules for these screens: one big visual state per subscription (ring + colour + one sentence);
every action shows what will happen *before* it happens (dates, amount, what is kept); the cancel
path is honest and short, never hidden; a visitor sees the same cards in "not subscribed" state
with the join flow. Everything else (events, services, Minecraft, board) lives below or in other
tabs.

## 1. Principles

1. **One question per screen.** Each tab answers one thing: *what is going on*, *what is
   coming*, *what can I use*, *who am I in Multitec*.
2. **Status first, links second.** The portal is 150 link tiles and 17 tiles with information.
   The app inverts that: the 17 become native cards; the 150 become one searchable directory.
3. **Fast or nothing.** Last good data is cached and shown at once with "actualizado hace N min";
   the network refresh never blocks the first paint. No scale-to-zero page in the path.
4. **Spanish first, English beside it.** Light and dark theme, toggle always reachable.
5. **Never another member's data.** Personal data only from `/v1/me*` endpoints keyed by the
   verified token.
6. **The brand, not decoration.** Red `#A30006` as the only accent, the hexagon as the only shape.

## 2. Roles

| Role | How it is resolved | What changes |
|---|---|---|
| Visitante | Any Google account that is not an active member | Home shows "Únete a Multitec" (the Stripe flow), events, public links |
| Socio | `@multitecua.com` account with an active card | Full app |
| Junta | Socio + board group | Extra "Junta" tab |

## 3. Information architecture

Bottom navigation, 4 tabs (5 for the board). Icons with labels, never icon-only.

| Tab | Answers | Contents |
|---|---|---|
| **Suscripciones** (home) | How are my subscriptions | Two big subscription cards: Multitec fee (days-left ring, paid until, state) and Claude seat (tier, next charge); each opens its management screen (pay, renew, card, invoices, cancel); below, a small "lo siguiente" strip (next event, one announcement) |
| **Agenda** | What is coming | Events from the website calendar + RSVP, filters (GameJam, talks, rockets, social), add to calendar |
| **Servicios** | What can I use | Native cards: Claude Team, Cloud (Autodespliegue), Minecraft, Biblioteca, n8n, Info hub; below them the searchable link directory with favourites |
| **Yo** | Who am I in Multitec | Membership detail, payments and card (Stripe portal), my requests, digital member card (QR), settings (theme, language, notifications), help, leave Multitec |
| **Junta** (role) | How is the association | Members count, pending approvals, renewals due, seats usage, house services health, procedures, link directory of the board |

Detail screens: Multitec subscription (manage), Renew (stepper), Pay / change card, Invoices, Cancel (stepper with consequences), Join (stepper, visitor), Claude seat (manage, request, change tier, cancel), Cloud apps,
Minecraft access (allow my IP), Event detail, Announcement detail, Link directory, Settings.

## 4. Phasing

| Phase | Scope | Backend needed |
|---|---|---|
| **A - this branch** | New design system, navigation, every screen above with a `DemoMemberRepository` (fixture data, no personal data) behind a `MemberRepository` interface; real Firebase sign-in kept; events from the website JSON when reachable | none |
| **B** | `mt-app-api` BFF on Cloud Run (Terraform), `/v1/me`, `/v1/membership*`, `/v1/events`, `/v1/links`; `HttpMemberRepository` | BFF + Firestore card mirror |
| **C** | Claude seat, Minecraft allow, Cloud apps, info hub, push | new JSON endpoints in claude-seats, minecraft-allowlist, mt-info |
| **D** | Junta tab live, widgets, library (OPDS), community presence | aggregates endpoint |

## 5. Backlog (phase A, this branch)

| # | Item | Done when |
|---|---|---|
| A1 | Design tokens: palette light/dark, Ubuntu type scale, spacing, radii, hexagon shape, as `ThemeExtension`s | `flutter analyze` clean, golden-free widget test renders both themes |
| A2 | Component kit: `MtCard`, `MtHexBadge`, `MtStatusPill`, `MtSectionHeader`, `MtActionTile`, `MtStepper`, `MtEmptyState`, `MtSkeleton`, `MtNavBar` | used by every new screen |
| A3 | Domain: `MemberProfile`, `Membership`, `ServiceStatus`, `MtEvent`, `Announcement`, `QuickLink`, `JuntaSummary`; `MemberRepository` interface + demo impl | unit tests |
| A4 | Shell: 4/5-tab `StatefulShellRoute`, role-aware | widget test: junta tab only for junta |
| A5 | Suscripciones home: both subscription cards, every state (active, expiring <30 d, expired, pending approval, not subscribed) | widget test per state |
| A6 | Agenda (wraps old schedule feature data + website events) | widget test |
| A7 | Servicios + link directory with search and favourites | widget test: search filters |
| A8 | Yo + Settings (theme, language) | widget test |
| A9 | Multitec subscription: manage, renew, pay/card, invoices, cancel and join steppers | widget test |
| A10 | Claude seat: manage, request, change tier, cancel | widget test |
| A10b | Cloud, Minecraft details | widget test |
| A11 | Junta tab | widget test |
| A12 | l10n es/en for every new string, parity test | test fails if a key is missing |
| A13 | Web build passes | `flutter build web` exit 0 |

## 6. Open decisions for Sergio

1. Which Firebase project hosts the app (`multitec-app-prod` adopted into Terraform, or
   `multitecweb`). Recommendation: `multitecweb`.
2. Renewal: a new n8n webhook (one implementation of the rules) or logic in the BFF.
   Recommendation: n8n webhook.
3. Paying inside the app: store rules (Apple/Google) may treat the membership as a digital good.
   Recommendation: membership fee and Claude seat open the Stripe page in the browser, as today.
4. Visitors: let non-members sign in with any Google account to see events and join, or keep the
   app members-only. Recommendation: allow visitors (it is the recruiting door).

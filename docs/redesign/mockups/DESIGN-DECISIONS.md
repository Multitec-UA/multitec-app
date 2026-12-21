# Multitec app v2: design decisions per screen

Mockups: plain HTML + CSS in this folder; `png/` holds renders (390x844 at 2x, plus `-full` renders at the real content height for every screen that scrolls); `index.html` is the contact page; `AUDIT.md` is the independent audit these fixes answer.
Rebuild: `python3 _build/build.py && sh _build/render.sh && python3 -I _build/sheets.py && python3 -I _build/index_gen.py` (the render takes about 5 minutes).
All data is invented (first names only). "Today" in every mockup is 20 Nov 2026, so day counts are real: 24 jun 2027 is 216 days away; the Claude charge on day 28 is 8 days away.
Add `?theme=dark` to any HTML for dark, `?full` for the full-height layout.

## Recommendation

**Home variant A (01A) is the recommended Planes home.** It is the only layout that gives both subscriptions the same treatment (product plan section 0). B and C stay available and carry the same fixes; Sergio chooses.

## Global decisions

- **Two different meters, never confused.** The fee is a validity period: hexagon ring that empties, unit "días de cuota". The Claude seat is a countdown to a charge: tick strip, label "días al cobro". Minecraft access: ring labelled "días de acceso". A number never appears without its unit sentence.
- **Healthy states are neutral, alarms are red.** Status word with a grey hexagon for ok, pending and off; red hexagon only for "caduca pronto", "caducada", "cobro fallido". The ring stays brand red.
- **Every action says what will happen first**: dates, amount, what is kept (04, 06, 09, 10).
- **Cancel in two taps from Planes, for both subscriptions**: Planes, Gestionar, "Cancelar cuota" or "Cancelar plaza", both placed above the fold of the manage screens (03, 08). "Salir de Multitec" in Yo leads to the same flow.
- **Terms**: "cuota" for the fee, "plaza" for Claude, "renovación automática" only for the setting. First tab is called "Planes" for everyone (open choice, replaces "Suscripciones" because five labels at 13 px do not fit).
- **Target behaviour is designed, not today's.** Renewal, in-app cancel and the feed age follow the "Backend contract" below; phase B must implement exactly that. Card change and invoices go to the Stripe billing portal and the screens say so.
- **Honest freshness.** Screens show "Actualizado hace N min" (feed age). Nothing promises under a minute; copy says "puede tardar unos minutos".
- All touch targets are at least 44 px (small buttons, segmented options, avatar, copy and remove buttons). Smallest font is 13 px (badge included).
- Copy: Spanish, "tú", no long dash, no first person plural (grep-checked on all HTML).
- Contrast (WCAG, computed): Rojo on Gris 1 7.6, Rojo on white 8.2, white on Rojo 8.2, Gris 4 on Gris 1 7.2, Gris on Gris 5 8.8, Gris 1 on Gris 5 15.0, Rojo 5 on Rojo 1 5.2, **Rojo 1 on Gris 5 4.6 (thin: keep 13 px bold or larger)**. The failing pair found by the audit, Gris 4 on Gris 5 (2.1), is gone: the dark band now sets its dim colour to Gris (8.8). The event tag sits on a Gris 5 plate (Gris 1 on Gris 5, 15.0).

## Screens

| # | Screen | Answers | Decisions | Open for Sergio |
|---|---|---|---|---|
| 01A | Planes, anillos (recommended) | How are my two subscriptions | Equal cards, one sentence each, ring for the fee and ticks for Claude, 44 px buttons "Gestionar" and "Pagos" | Choose A, B or C |
| 01B | Planes, héroe | Same | Fee as dark hero with a 196 px ring and the sentence; Claude as a normal card with real buttons | idem |
| 01C | Planes, doce meses | Same | 12 hexagon year, three tiles; Claude card now has a button | idem |
| 02 | Ocho estados de cuota | Fee card in every state | Active, expiring, expired (says the account closes, "Volver a ser socio"), pending, no auto renewal, visitor, payment failed, payment received and confirming | None |
| 02b | Seis estados de Claude | Seat card in every state | No seat (also visitor), requested, active, payment failed, cancelling on the 27th, programme full | Copy of "Avisarme" |
| 03 | Cuota: gestionar | My year | Ring, 12 hexagon year, **cancel above the fold**, card and invoices as Stripe handoff, payments below | None |
| 04 | Renovar | What if I renew | Only for expiring, expired, no-auto states. New subscription starts on the old expiry: "No pierdes días: nueva fecha 8 dic 2027" | None |
| 04b | Renovación automática | What if it renews by itself | Says nothing to do, hides "pagar por adelantado" until the backend supports it | Whether prepay is ever offered |
| 05 | Tarjeta y recibos | Where does the card go | One progress idea only, Stripe portal handoff | None |
| 06, 06b, 06c | Cancelar cuota, pasos 1 y 2, resultado | What do I lose | In-app, last button "Cancelar cuota" calls the API; reason optional and unselected; 06c shows "Renovación cancelada" with Reactivar | Keep the reason picker |
| 07 | Unirse | How do I join | Price card, hex stepper, refund "en unos 3 días laborables", mentions the DNI and personal email Stripe asks for | Which perks to show |
| 08 | Claude: gestionar | My seat | Ticks, cancel above the fold, Stripe handoff, "cambiar de plan" only here with its risk | None |
| 09 | Claude: pedir | Cost and places | Ladder is for Standard only; Premium says "Precio por confirmar"; capacity says "quedan 23 de 150" | Real Premium price |
| 10, 10b | Claude: cancelar | What happens to the seat | Kept until the 27th, no more charges, two steps | Confirm with ADR 0037 |
| 11 | Agenda | What is coming | Tag on a plate, "Apuntado" state, Game Jam says "Inscribirme en Eventbrite" | RSVP in phase A |
| 12 | Servicios | What can I use | Even 12 px gaps, specific icons, community and Drive news rows | Door order |
| 13 | Minecraft | Can I play | Server addresses with copy buttons, access ring "días de acceso", 2 of 10 addresses with remove | None |
| 14 | Yo | Who am I here | Tighter card, entries for my payments, my application and notifications, "Salir de Multitec" | What the real QR encodes |
| 15 | Junta | How is the association | Same neutral status colours, "127 de 150 en uso", 44 px buttons | None |
| 16 | Barra inferior | Nav details | 4 or 5 tabs, 13 px hexagon badge | None |
| 17 | Avisos | What happened | Inbox with filters | None |
| 18 | Sin conexión y error | What if it fails | Offline banner with data age, per-card error with code and retry | None |
| 19 | Mi solicitud | Where is my application | Pending, approved, rejected, refunded | None |

Dark also delivered for 01A, 01B, 01C, 03 and 12.

## Backend contract (phase B must implement exactly what the UI promises)

Every response carries `feed_age_seconds` so the app can show "Actualizado hace N min". Errors carry a stable `code` the app translates. After any write, the BFF answers with live Stripe data, not the cached feed.

| Screen and action | Endpoint | Required behaviour |
|---|---|---|
| Planes, 02, 03: load fee | `GET /v1/membership` | `state` in {active, expiring, expired, pending, no_auto_renew, visitor, past_due, confirming}, `paid_until`, `days_left`, `next_charge{date, amount}` or null, `auto_renew`, `card{brand,last4,exp}`, `can_prepay` (false today) |
| Planes, 02b, 08: load seat | `GET /v1/claude/seat` | `state` in {none, requested, active, past_due, cancelling, full}, `tier`, `next_charge`, `anchor_day` 28, `capacity{free,total}`, `ends_on` |
| 04 Renovar | `POST /v1/membership/renew` | Allowed only when there is no active auto-renewing subscription (else `409 already_auto_renewing`). Creates a new subscription whose start is the old expiry (Stripe `trial_end` = old `paid_until`, or now if expired), so no days are lost. Returns `{checkout_url, new_paid_until}`. Idempotent, one charge. Needs a negative-control test: renewing early must keep every remaining day and must never double charge |
| 04b | none | The app hides any prepay action unless `can_prepay` is true |
| 03, 05 card and invoices | `POST /v1/membership/portal` | Returns a Stripe billing portal URL. Card change and invoices happen only there |
| 06 Cancelar cuota | `POST /v1/membership/cancel` `{reason?}` | Sets `cancel_at_period_end=true`. Keeps the paid year. Returns `{ends_on}`. Idempotent. `reason` is an optional enum, stored without the member id |
| 06c Reactivar | `POST /v1/membership/resume` | Sets `cancel_at_period_end=false`, only before `ends_on` |
| 07 Unirse | `POST /v1/join` | Returns a Checkout URL for a visitor. Stripe collects DNI and a personal email. Board approval within 48 h; automatic refund if rejected |
| 19 Mi solicitud | `GET /v1/application` | `state` in {pending, approved, rejected, refunded}, `paid_at`, `decision_deadline` |
| 09 Pedir plaza | `GET /v1/claude/tiers`, `POST /v1/claude/seat/subscribe` `{tier}` | Tiers return real price, list price and the prorated first charge, computed server-side. Subscribe returns `{checkout_url}` anchored to day 28; `409 programme_full` when no place is left |
| 10 Cancelar plaza | `POST /v1/claude/seat/cancel` | Cancels at period end. The seat robot removes the seat the day before the 28th on positive Stripe evidence (ADR 0037). Returns `{ends_on}` |
| 08 Pagos y tarjeta | `POST /v1/claude/seat/portal` | Stripe billing portal URL |
| 13 Minecraft | `GET /v1/minecraft`; `POST /v1/minecraft/allow` `{label?}`; `DELETE /v1/minecraft/allow/{id}` | Status, addresses, my access (365 days), limit 10; the server uses the caller IP it sees |
| 11 Agenda | `GET /v1/events`; `POST /v1/events/{id}/rsvp` | RSVP only where the event has a native sign-up; others return `signup_url` (Eventbrite, forms) |
| 17 Avisos | `GET /v1/notifications`; `POST /v1/notifications/read`; `POST /v1/push/register` | Topics: charges, events, board |
| 14 Ajustes | `PUT /v1/me/prefs` | Notification toggles; theme and language stay on the device |
| 15 Junta | `GET /v1/junta/summary`; `POST /v1/junta/approvals/{id}` `{decision}` | Role junta only. Counts, pending approvals with time left, services status |

### Additions from the re-audit (N2)

| Promise in the UI | Requirement |
|---|---|
| "Se cancela en la app, no en Stripe" (05) | The Stripe billing portal configuration used by the app has **subscription cancellation disabled**; the portal only changes the card and shows invoices. |
| Reactivate a seat that is cancelling (02b, 10b) | `POST /v1/claude/seat/resume` clears `cancel_at_period_end`. Same for the fee: `POST /v1/membership/resume`. |
| "Avisarme" when the Claude programme is full | `POST /v1/claude/waitlist` stores the member in a waitlist and a push/mail goes out when a place opens. |
| Failed payment grace period | Unknown today (Stripe retry rules unverified). The API returns `grace_until` only when it is known; the UI shows no date otherwise. |
| Premium modalidad | Selectable only when the API returns its price; otherwise "Próximamente". |

## Component inventory for the Flutter build

Tokens: `MtColors`, `MtSpacing` (4/8/12/16/24/32/48/64, tap 44/52), `MtShape` (radii 3/5/8/14, hex flat and pointy), `MtMotion` (160 ms, `Cubic(.2,.6,.3,1)`), text scale 13/16/20/26/34/44 (Ubuntu 400/500/700; Martian Mono for amounts). Values are in `tokens.css`.

| Component | Props | States |
|---|---|---|
| `MtHexRing` | `fraction`, `size`, `centerValue`, `unit`, `tone`, `dashed` | active, expiring, expired, pending (dashed), visitor (dashed) |
| `MtTickStrip` | `total`, `elapsed`, `label` | seat countdown |
| `MtStatusText` | `label`, `tone` (ok neutral, action red, off) | grey hexagon or red hexagon + uppercase word |
| `MtSubscriptionCard` | `kicker`, `status`, `meter`, `sentence`, `primary`, `secondary` | eight fee states, six seat states |
| `MtHeroBand` | `subscription` | variant B; dim colour Gris |
| `MtMonthStrip` | `months=12`, `consumed`, `today` | also in 03 |
| `MtMeter` | `fraction`, `label` | capacity ("quedan N de 150") |
| `MtHexStepper` / `MtTimeline` | `steps`, `current` | done, now, todo |
| `MtPriceLadder` | `rows`, `total`, `footnote` | per tier |
| `MtConsequenceList` | `items[{icon, title, detail}]` | cancel flows |
| `MtRadioHex` | `title`, `subtitle`, `price`, `selected` | selected, idle, price pending |
| `MtActionBar` | `primary`, `secondary`, `note` | pinned, safe area |
| `MtButton` | `kind` (filled, ghost, line, danger-outline), `size` | enabled, hover, disabled; min height 44 |
| `MtTile` | `icon`, `title`, `subtitle`, `status` | idle, with status |
| `MtListRow` | `leadingHex`, `title`, `subtitle`, `trailing` | link, external, toggle |
| `MtCopyRow` | `label`, `value` | copy button 44 px |
| `MtEventCard` | `photo`, `tag`, `title`, `date`, `meta`, `cta` | upcoming, going, external sign-up |
| `MtSegmented` | `options`, `selected` | 44 px |
| `MtToggle` | `value` | on, off |
| `MtNotice` | `lead`, `body` | word-led, no coloured edge |
| `MtMemberCard` | `name`, `number`, `validUntil`, `qrData` | active, expired |
| `MtNavBar` | `tabs`, `current`, `badge` | 4 or 5 tabs, light/dark |
| `MtNotificationRow` | `icon`, `title`, `detail`, `when`, `unread` | read, unread |
| `MtOfflineBanner`, `MtErrorCard` | `age`, `code`, `onRetry` | offline, error |
| `MtUpdatedAt` | `feedAge` | always visible on data screens |
| `MtSearchField`, `MtSkeleton`, `MtEmptyState` | not drawn here | needed by the build |

## Fixes from AUDIT.md

| Finding | Fix |
|---|---|
| F1 blocker, same ring and "DÍAS" | Fee "días de cuota" (ring), Claude "días al cobro" (ticks), sentence under each in 01A, 01B, 01C, 03, 08 |
| F2 blocker, renew promise | 04 only for expiring, expired, no-auto; new subscription starts on old expiry; 04b hides prepay; contract row `POST /v1/membership/renew` with duplicate guard and negative-control test |
| F3 blocker, cancel path | In-app 2 steps through `POST /v1/membership/cancel` (`cancel_at_period_end`); new result state 06c; same for Claude (10, 10b); card and invoices say "se abre Stripe" |
| F4 failed payment and seat states | 02 (cobro fallido, confirmando) and new 02b (sin plaza, solicitada, activa, cobro fallido, se cancela, completo) |
| F5 healthy equals alarm | Status hexagon grey by default, red only for action states |
| F6 contrast on dark band | Band sets dim text to Gris (8.8:1) in both themes |
| F7 event tag on photo | Tag on a Gris 5 plate |
| F8 touch targets | Small buttons, segments, avatar, copy and remove buttons are 44 px |
| F9 capacity direction | Everywhere "quedan N de 150" with the bar showing what is left; Junta says "en uso" |
| F10 "Cambiar plan" on home | Replaced by "Pagos"; change of plan only in 08 and 10 with its risk |
| F11 "under a minute" | "Puede tardar unos minutos", "Actualizado hace N min" on data screens, confirming state in 02 |
| F12 Premium price | Premium shows "Precio por confirmar"; ladder labelled Plan Standard; contract says prices come from the API |
| F13 cancel hidden | Cancel above the fold in 03 and 08; two taps from Planes |
| F14 missing features | Added 17 Avisos, 18 offline and error, 19 Mi solicitud, Minecraft addresses, community and Drive rows, "Salir de Multitec", entries in Yo. Still not drawn: see below |
| F15 term drift | "cuota", "plaza", "Cancelar cuota", "Cancelar plaza", "Mantener mi cuota/plaza" |
| F16 preselected reason | None selected; one phrase for the stay button |
| F17 spacing in 12 | 12 px gaps between search, doors and Info hub |
| F18 star reused | Mail, door and globe icons; star only for Claude |
| F19 QR overlap | Grey hexagon removed, card tightened |
| F20 Minecraft | Ring smaller with "días de acceso", notice reworded, server addresses added |
| F21 tier rows | Description on its own line, fixed price column |
| F22 tab name | "Planes" for everyone |
| F23 brand drift | Toggle thumb square, tab highlight uses Gris 2 or Gris 4 (no tint). Radii of list blocks left at 14 px (open) |
| F24 agenda | "Inscribirme en Eventbrite", "Apuntado" state. Photo kept from the website set |
| F25 badge 13 px | Badge is 13 px |
| F26 stepper in stepper | 05 has one list with hex checks, no repeated stepper, bold instead of quotes |
| F27 expired state | Says the account closes; button "Volver a ser socio" |
| F28 07 | Refund "en unos 3 días laborables"; DNI and personal email mentioned |
| F29 pending ring | Ring shows "junta", 48 h in the sentence |

## Not drawn (owner and phase)

| Item | Owner | Phase |
|---|---|---|
| Event detail, announcement detail | design | A |
| Invoices list inside the app | design (today a Stripe handoff) | B |
| Link directory results, Biblioteca browse (OPDS), Cloud apps detail | design | C |
| Community presence widgets, Drive news detail | design | D |
| Junta: approval detail behind "Revisar", overdue fees, procedures | design | D |
| Sign-in, first run, loading skeletons, English version | design and l10n | A |

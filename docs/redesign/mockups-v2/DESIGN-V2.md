# Multitec app v2, design round D: redesign proposal

Backlog items: **S-4** (switches), **S-5** (Servicios grouped), **S-6** (Claude as a core
subscription, real tiers, several seats), **S-7** (design round over the whole app), **S-10**
(profile photo, added after the D2 audit). The design
already follows S-1 (no coffee entry), S-2 ("Próximo evento" and "Último aviso") and S-3 (no
Cloud anywhere).

Audits these mockups answer: `~/.local/state/multitec-app/audits/D1-design-audit.md` (24
findings on the live commit `fd21ec9`) and `~/.local/state/multitec-app/audits/D2-mockup-audit.md`
(15 findings on the first version of these mockups; see "Fixes from D2" at the end). Previous round: `../mockups/DESIGN-DECISIONS.md`.
Everything there still holds unless this file changes it.

## Files

| # | Mockup | What it shows |
|---|---|---|
| 01 | `01-planes-sin-claude.html` | Planes, no Claude account: the Claude band sells both tiers; header avatar without photo |
| 02 | `02-planes-estandar.html` | Planes, one Estándar account (Multitecua-Teams, charged on the 26th), "Añadir cuenta" |
| 03 | `03-planes-premium.html` | Planes, one Premium account (MultitecUA, the 28th), "Añadir cuenta" |
| 04 | `04-planes-dos-cuentas.html` | Planes, Premium (28 dic) + Estándar (26 dic): two dates, total 55 € al mes, no more room |
| 04b | `04b-planes-dos-premium.html` | Planes, two Premium accounts told apart by espacio and day |
| 05 | `05-planes-una-termina.html` | Planes, Estándar ends on 25 dic: no charge, total 45 € |
| 06 | `06-planes-cobro-fallido.html` | Planes, Estándar payment failed: alarm first, red row, "pendiente" row in Próximos cobros |
| 07 | `07-claude-gestionar.html` | Claude, manage N accounts: one card per account with its espacio, day and actions |
| 07b | `07b-claude-una-solicitada.html` | Claude, one account just paid ("Solicitada", alta a mano en menos de 24 h), singular copy |
| 08 | `08-claude-elegir.html` | Claude, first account: Estándar or Premium, today's charge for the target espacio |
| 09 | `09-claude-anadir.html` | Claude, add another account: goes to Multitecua-Teams (the 26th), 9,00 € today, new total |
| 10 | `10-servicios.html` | Servicios grouped (S-5), Claude band with two accounts (no "Añadir": no room) |
| 10b | `10b-servicios-sin-claude.html` | Servicios, no Claude account: the band sells both tiers |
| 10c | `10c-servicios-cobro-fallido.html` | Servicios, a failed payment shows in the band |
| 11 | `11-yo.html` | Yo: Google photo in the member card, "Cambiar foto" (S-10), new switches (S-4) |
| 11b | `11b-yo-sin-foto.html` | Yo without a photo: silhouette, the "Cambiar foto" sheet open |
| 12 | `12-componentes.html` | Component sheet: every component and state, incl. avatar, all account states, band "sin sitio", skeleton, empty |
| 13 | `13-escritorio-planes.html` | Desktop: side rail, two columns; rendered at 1280 and 1024 |
| 14 | `14-escritorio-servicios.html` | Desktop: three columns of groups at 1280, two at 1024 |

Renders in `png/`: `<name>-light.png`, `<name>-dark.png` (390x844 @2x; desktop 1280x800 @1x,
plus `<name>-<theme>-1024.png` at 1024x800) and `-full.png` at the real content height.
Contact sheets `png/_sheet-1..8.png`: sheets 1 to 6 hold 6 labelled phone renders each,
sheets 7 and 8 the desktop renders at 1280 and 1024.
Rebuild: `python3 _build/gen.py && sh _build/render.sh && python3 -I _build/sheets.py`.
Any HTML takes `?theme=dark` and `?full`.

"Today" in every mockup is **29 nov 2026**. **Each account is charged on the day of its own
espacio** (claude-seats `workspaces.charge_day`): MultitecUA on the 28th (a constant), any other
espacio on the day of `next_charge_at` in its mirror document `claude_seats_workspace/<uuid>`.
Read on 2026-11-29, Multitecua-Teams says `2026-12-26T07:16:40Z`, so **the 26th**. First charges
are `pricing.first_charge_plan(price, today, that day)`:

| Espacio (day) | Premium today, then | Estándar today, then |
|---|---|---|
| MultitecUA (28) | 43,50 € (29 nov to 27 dic), 45 € | 9,67 €, 10 € |
| Multitecua-Teams (26) | 40,50 € (29 nov to 25 dic), 45 € | 9,00 €, 10 € |

A new account goes to the first espacio the member is not in (claude-seats `pick_workspace`),
so a first account lands in MultitecUA (mockup 08) and a second in Multitecua-Teams (09). The
app never hard-codes a day: it prints what the API returns. Names, member number, card digits
and the portrait are invented.

## Words (one glossary for the app and claude-seats)

| Use | Not | Why |
|---|---|---|
| **cuenta de Claude** ("Tus cuentas de Claude", "Añadir otra cuenta") | plaza, Claude Team | claude-seats' own pages say "cuenta"; "plaza" stays only on the board view (capacity) |
| **Premium**, **Estándar** | Standard, Modalidad Premium | claude-seats `tier_premium`/`tier_standard` (es) |
| **espacio** (MultitecUA, Multitecua-Teams) | organización, workspace | the member sees it once, on the manage card and when adding |
| **cuota** | suscripción de socio | unchanged from round A |
| **Total al mes**, **Próximo cobro** | Cobro de 45,00 € el 28 dic. (alone) | money is a total and a date, never a countdown |
| "1,25 / 6,25 veces el uso de Claude Pro por sesión, con Claude Code incluido" | "más límite que la versión gratuita" | claude-seats `card_standard_usage` / `card_premium_usage` |
| "90 € si lo compraras por tu cuenta" (Premium only) | any list price for Estándar | claude-seats `LIST_PRICE_EUR`; no Estándar anchor exists, none is invented |
| "cobro el 26 dic", "cada día 26" (the account's own day) | "el día 28" for every account | each espacio bills on its own day |
| **Cambiar foto** | Editar avatar, Subir foto | the photo lives in Google; the app only links there |

Copy rules unchanged: Spanish, "tú", no long dash, no first person plural, status as a word.

## Finding by finding

| Audit finding | Change | Mockups |
|---|---|---|
| 1 blocker, one seat only | Seat **list** everywhere: one row per account (tier badge, name, state word, price, next charge), "Total al mes" under the list, count hexagon from 2 accounts. Server contract below | 02 to 07 |
| 2 blocker, no add path | "Añadir cuenta" next to "Gestionar" in the band while room is left; mockup 09 shows the current account, the type of the new one, the total before and after ("45,00 € → 55,00 €"), what is paid today (9,67 €) and the three claude-seats warnings. When every espacio is taken, the button goes and one dim sentence says why | 02, 03, 04, 07, 09 |
| 3 blocker, no cancel on cold open | Each account card carries its own actions: "Tarjeta y recibos" (opens Stripe) and "Cancelar esta cuenta"; cancelling cards show "Reactivar". Actions do not depend on a feature list loaded elsewhere; an action the server refuses answers with its error | 07 |
| 4 wording | Glossary above, applied on every screen | all |
| 5 Claude not core | **Claude band**: the one dark (Gris 5) surface of the app in both themes, red hexagon decoration, Rojo 1 kicker and filled button. Same band in Planes, Servicios and the manage screen; without an account it sells both tiers with prices and one button "Elegir mi cuenta de Claude" | 01 to 07, 10 |
| 6 no totals | "Total al mes" (Martian Mono 20 bold) in the band; new section **Próximos cobros**: date box, what, amount, one row per Claude account and date (each espacio has its own day) and the fee | 01 to 06, 13 |
| 7 flat list | Servicios sections: **Tus suscripciones** (Claude band + Cuota row), **Servicios Multitec**, **Google Workspace**, **Comunidad**, **Junta** (board only). Filter chips map to the sections. No item appears twice | 10, 14 |
| 8 icons | One glyph per service (mail, calendar, drive triangle, chat bubble, contact card, cube, book, document, portal grid, game pad, globe, board). Trailing icon: arrow = screen in the app, open-in-new = leaves the app. The favourite star leaves the rows (it read as a rating and repeated 13 times); pinning moves to a later "Editar fijados" mode, not drawn | 10, 12, 14 |
| 9 Cloud | Not present anywhere | all |
| 10 switch | New `MtSwitch`, see the component table: blocky track, hexagon thumb with 5 px clear on every side, never touches an edge | 11, 12 |
| 11 settings rows | Setting row = 16 px bold title + 13 px description + switch, grouped under "Avisos" | 11 |
| 12 desktop | From 1024 px: side rail 248 px (brand, six destinations, member at the bottom), content max 1040 px. Planes in two columns (subscriptions left, cobros/evento/aviso right); Servicios in three columns of groups | 13, 14 |
| 13 Lo siguiente | Split into "Próximo evento" (link "Agenda") and "Último aviso" (link "Todos"), each with its own skeleton | 01 to 06 |
| 14 buttons compete | One filled button per region: the Claude band's. The fee card uses a line button "Gestionar cuota" | 01 to 06 |
| 15 capacity | Capacity ("Quedan 23 cuentas libres") only where you can buy: band without accounts and subscribe flow | 01, 08 |
| 16 finished stepper | Dropped from manage; a request in progress shows its state word on the account row | 07 |
| 17 tick strip | Dropped. "Cobro el 28 dic" in words under each account | 02 to 06 |
| 18 search wording | "Buscar en 13 servicios"; "Info de Multitec" | 10 |
| 19 zero news | Rows hide at zero (Drive news); Discord shows a live count only when above zero | 10 |
| 20 segmented | Full width, options "Sistema, Claro, Oscuro" with icons, 44 px with the container padding | 11, 12 |
| 21 chips | Blocky 36 px chips, active = text colour fill (red stays for actions); mobile chips carry no counts so all four fit | 10, 12 |
| 22 leave | "Salir de Multitec" as danger outline at the end of Yo, note "Te lleva a Cancelar cuota. Conservas los días ya pagados." | 11 |
| 23 amounts | Every amount in Martian Mono (rows, totals, ladder, Próximos cobros); words never in mono | all |
| 24 stale build | Not a design change. Recommendation for the build: compare the running build with `/version` on start and show a one-line "Hay una versión nueva. Recargar" | none |

## Component inventory (Flutter)

Tokens are the ones in `../mockups/tokens.css` (`MtColors`, `MtSpacing`, `MtShape`, `MtMotion`).
New CSS: `v2.css`. Sizes in logical px.

| Component | Sizes and tokens | States |
|---|---|---|
| `MtButton.filled` | min height 44, large 52; padding 0 24; radius 5 (`r`); border 2 = fill; Ubuntu 500 16 (large 700); icon 18, gap 8; fill `accent`, text `onAccent`, hover `accentHover` | enabled, hover, pressed, disabled (transparent, border `line`, text `stateOff`) |
| `MtButton.line` | as filled; transparent, border 2 `line`, text `text` | secondary action |
| `MtButton.outline` | transparent, border 2 `accent`, text `accent` | "Añadir cuenta" |
| `MtButton.ghost` | no border, padding 0 12, text `accent` | "Cancelar esta cuenta" |
| `MtButton.danger` | transparent, border 2 `warn`, text `warn` | "Salir de Multitec" |
| `MtButton.onBand` | fill Rojo 1, text Rojo 5 (5.2:1), on the Claude band in both themes | |
| `MtSwitch` (S-4) | track 52x32, radius 5; **off**: no fill, inset border 2 `stateOff` (3.5:1 on Gris 1, 4.2:1 on Gris 5), thumb `stateOff`; **on**: fill `accent`, thumb Blanco (light, 8.2:1) / Gris 1 (dark, 3.3:1 on Rojo 1); thumb = flat-top hexagon 24x22 at inset 5, travels 18 px; 160 ms `Cubic(.2,.6,.3,1)`; tap target 60x48; `Semantics(toggled:)` | on, off, disabled (border and thumb `line`) |
| `MtSettingRow` | min height 64; title Ubuntu 700 16; description 13 `textDim`; switch right; hairline between rows | |
| `MtSegmented` | container border 1 `line`, radius 5, padding 3, gap 3, fill `inkRaised`; option height 38 (44 with container), radius 3, 13 / 500; selected fill `accent`, text `onAccent` 700; optional icon 16 | |
| `MtChip` (filter) | height 36 visible (44 tap), padding 0 12, radius 5, border 1 `line`, 13 / 500; selected fill `text`, text `ink`, 700; optional count in Martian Mono 12 | never a pill |
| `MtStatusWord` | 13 / 700, uppercase, +0.06em; hexagon 10 before it: `stateOff` (ok), hollow 2 px `stateOff` (off), `warn` + red text (action needed) | ok, off, warn |
| `MtCard` | fill `inkRaised`, border 1 `line`, radius 14, padding 16, no shadow, never nested | |
| `MtClaudeBand` | fill Gris 5 in light; **dark: fill Rojo 5, border 1 Rojo 1** (edge 4.6:1 on the Gris 5 page, the fill alone is only 1.1:1), inside it Gris 1 17:1, Gris 9.9:1, Rojo 1 5.2:1, hairlines Rojo 4; light: border 1 Gris 4, radius 14, padding 16; local tokens: text Gris 1, dim Gris (8.8:1), line Gris 4, accent Rojo 1 (4.6:1, used 13 bold or larger); decoration: three flat hexagons top right (Rojo 96x84, Gris 4 44x38, Rojo 1 at 55% 28x24), purely decorative, behind content; kicker "CLAUDE PARA SOCIOS"; title 20 / 700 max width 250 | no account (sell), 1 account, N accounts, all espacios taken, one cancelling, one failed |
| `MtSeatRow` | grid 40 / 1fr / auto, gap 12, min height 64, hairline top; badge = hexagon 40x44: **Premium** filled `accent` with "P" in `onAccent`, **Estándar** outline 3 px `accent` with "E" in `accent`; full name always ("Claude Premium"); sub 13 `textDim` = **espacio · its own date** ("MultitecUA · cobro el 28 dic"), so two accounts of one tier never look alike; right column status word + amount (Martian Mono 13 "45 €/mes"; words like "sin cobros" in Ubuntu) | requested ("Solicitada", "alta a mano en menos de 24 h"), active, cancelling ("Termina 25 dic", "sin cobros"), past_due (red word, "falló el 26 nov") |
| `MtSeatCountBadge` | hexagon 30x26, Rojo 1, number 13 / 700 Rojo 5; only from 2 accounts | |
| `MtMonthTotal` | top border 2 `line`; label 13 / 700 uppercase +0.08em; value Martian Mono 20 / 700; note 13 `textDim` with the next charge | |
| `MtTierOption` | radius 8, border 1 `line`, selected border 2 `accent`, padding 16; hexagon radio 24x26 (selected: ring + filled centre); name 20 / 700; price Martian Mono 26 `accent` + "al mes" 13; three facts with 8 px hexagon bullets; optional flag "Más uso" (13 / 700 on `accent`, radius 3) | idle, selected, unavailable ("Próximamente", no price) |
| `MtPriceLadder` | rows 13 with hairlines; label `textDim`, value Martian Mono 700 right; the "today" row 16 / 700 with the value 20 in `accent` | subscribe, add |
| `MtChargeRow` (Próximos cobros) | grid 48 / 1fr / auto, min height 56; date box: day 20 / 700, month 13 / 700 uppercase `accent`; title 700 = the account's full name, sub 13 = espacio and its day; amount Martian Mono 700. **One row per account and date**, sorted by date | upcoming, due (date and amount in `warn`, "pendiente, Stripe lo reintenta") |
| `MtAlarm` | border 2 `warn` all round (never a left edge only), radius 8, padding 12 16 16; lead word with alert icon in `warn` 700; body 13; one filled button | payment failed |
| `MtInfo` | border 1 `line`, radius 8, 13 `textDim`, bold lead in `text` | neutral note |
| `MtListRow` | no divider after the last row of a group; min height 60; hexagon icon 40x44 on Gris 2 (dark: Gris 4), glyph 20 `text`; red hexagon only for the user's own subscription; title 16 / 700, sub 13 `textDim`; trailing arrow (in app) or open-in-new (leaves the app) in `textDim` | link, external, with status word |
| `MtGroup` | `MtCard` with padding 0 16 holding rows; header above: 13 / 700 uppercase +0.1em, count 13 `textDim` right; 24 above, 8 below | |
| `MtSectionTitle` | 13 / 700 uppercase +0.1em, 40x4 `accent` rule below; optional link right (13 / 500 `accent`, 44 tall); 32 above, 12 below | |
| `MtEventCard` (compact) | grid 104 / 1fr, radius 14, photo left full height (min 112), when 13 / 700 uppercase `accent`, title 700, place 13 `textDim`, link "Ver el evento" | |
| `MtMemberCard` | light Gris 5 + border Gris 4, dark Rojo 5 + border Rojo 1, radius 14; top row: `MtAvatar` 64x70, kicker Rojo 1, name 20 / 700, link "Cambiar foto" (13 / 700 Rojo 1, camera 16); hairline; bottom row: number and date in Martian Mono left, QR 84x84 on Blanco right | photo, none |
| `MtSideRail` (≥1024) | width 248, border right `line`; brand; items 48 tall, radius 5, icon 22; current = `inkRaised` fill + 1 px `line` + icon `accent`; member block at the bottom | |
| `MtNavBar` (<1024) | 68 tall, hexagon highlight 48x32: light Gris 2, **dark Rojo 5** (active icon Rojo 1 on it 5.2:1) | |
| `MtAvatar` (S-10) | flat hexagon, 40x44 (header, rail) or 64x70 (Yo card); **photo**: the Google photo, cover-cropped to the hexagon; **none**: person silhouette 22/34 px, Gris 4 on Gris 2 (6.1:1), dark Gris on Gris 4 (4.2:1), never an initial; **loading**: plain hexagon `line`. Tap = "Cambiar foto" sheet. `Semantics(label: 'Tu perfil: <nombre>', button: true)` | photo, none, loading, error (= none) |
| `MtPhotoSheet` | bottom sheet, `inkRaised`, top radius 14, grab 40x4; avatar 64 + one sentence; filled large button "Cambiar foto en Google" with camera and open-in-new icons, note "Se abre myaccount.google.com, fuera de la app."; line button "Cerrar"; scrim Gris 5 at 62 % | |
| `MtSkeleton` | blocks `line` (Gris 2 / Gris 4) at the size of the card they replace, radius 3; no shimmer under reduced motion | event card, list row |
| `MtEmptyState` (inline) | a list row with a sentence ("Sin avisos nuevos", "Aquí verás lo que publique la junta."), never a section title alone | |

Layout: phone padding 16; content max width 600 between 600 and 1023 px (centred, bottom
nav); from 1024 px the rail. Planes: two columns (1.35 / 1). Servicios: **two columns of groups
from 1024 to 1279** (the Google and Junta groups flow below in two columns) and **three from
1280**; Junta always last. Max 1040, gap 24, padding 32 (48 from 1280).

Links (S-9): the open-in-new trailing icon promises "opens outside the app". In the build it is
tied to `url_launcher` with `LaunchMode.externalApplication` so Correo, Calendario, Drive, Chat,
Discord and myaccount.google.com open their installed app.

Filter chips in Servicios cover the long sections only (Multitec, Google, Comunidad). "Tus
suscripciones" is always first and short, and "Junta" is for the board only, so neither has a
chip.

## API contract the screens need

All under `/api/v1`, JSON, `feed_age_seconds` where data comes from a feed, errors with a
stable `code`. Amounts in cents. The language is the app's (`?lang=`), never the browser's.

### `GET /claude/seats` (replaces `GET /claude/seat`)

Tier comes from claude-seats' own `tier_for_refs(prices, products, metadata)`: the price paid
decides, metadata only when no price is present, Premium as the legacy default. **There is no
global charge day**: each account carries its espacio, that espacio's day and its own next
charge; first charges are computed for the espacio a new account would go to.

```json
{
  "seats": [
    {
      "id": "sub_...",                  // Stripe subscription id (opaque to the app)
      "tier": "premium",                // "premium" | "standard" (tier_for_refs)
      "state": "active",                // "requested" | "active" | "past_due" | "cancelling"
      "workspace": {"key": "main", "name": "MultitecUA", "charge_day": 28},
      "price_cents": 4500,
      "currency": "EUR",
      "next_charge": {"date": "2026-12-28", "amount_cents": 4500},   // from the subscription's current_period_end; null when cancelling
      "access_until": null,             // cancelling: the day before ITS espacio's next charge (ADR 0037), e.g. "2026-12-25" for the 26th
      "payment_failed_at": null,        // past_due: "2026-11-26"
      "amount_due_cents": null,         // past_due: what Stripe still has to collect
      "grace_until": null,              // only when known
      "card": {"brand": "visa", "last4": "4242"},                   // null if unknown
      "can_cancel": true, "can_resume": false
    },
    {
      "id": "sub_...", "tier": "standard", "state": "active",
      "workspace": {"key": "second", "name": "Multitecua-Teams", "charge_day": 26},
      "price_cents": 1000, "currency": "EUR",
      "next_charge": {"date": "2026-12-26", "amount_cents": 1000},
      "access_until": null, "payment_failed_at": null, "amount_due_cents": null, "grace_until": null,
      "card": {"brand": "visa", "last4": "4242"}, "can_cancel": true, "can_resume": false
    }
  ],
  "month_total_cents": 5500,            // sum of price_cents over seats that charge next cycle (not cancelling)
  "upcoming": [                         // one entry per seat and date, sorted; past_due debts first
    {"seat_id": "sub_...", "date": "2026-12-26", "amount_cents": 1000},
    {"seat_id": "sub_...", "date": "2026-12-28", "amount_cents": 4500}
  ],
  "tiers": {
    "standard": {"price_cents": 1000, "usage": "1.25", "available": true},
    "premium":  {"price_cents": 4500, "usage": "6.25", "list_price_cents": 9000, "available": true}
  },
  "can_add": false,                     // a free espacio exists for this member AND capacity.free > 0
  "add_blocked": "all_workspaces_taken",// null | "all_workspaces_taken" | "programme_full" | "no_workspace" | "not_member"
  "add_frees_on": null,                 // when a cancelling seat frees its espacio: its access_until
  "next_workspace": null,               // where a new account would go (claude-seats pick_workspace), e.g.
                                        // {"key": "second", "name": "Multitecua-Teams", "charge_day": 26}
  "first_charge": null,                 // for next_workspace, per tier (pricing.first_charge_plan with its day), e.g.
                                        // {"standard": {"amount_cents": 900, "days": 27, "anchor": "2026-12-26", "free_start": false},
                                        //  "premium":  {"amount_cents": 4050, "days": 27, "anchor": "2026-12-26", "free_start": false}}
  "capacity": {"free": 23, "total": 150},
  "feed_age_seconds": 120
}
```

Where the second espacio's day comes from: claude-seats `workspaces.charge_day(org_uuid,
mirror, main_day=28)`; main is the constant 28, every other espacio uses the day of
`next_charge_at` in Firestore `claude_seats_workspace/<uuid>` (multitecweb), written by the seat
robot. Read on 2026-11-29: Multitecua-Teams `next_charge_at = 2026-12-26T07:16:40Z`. When the
mirror has no readable date the espacio is not for sale (`add_blocked: "no_workspace"`), so the
app never shows a guessed day. For existing accounts the date shown is always the
subscription's own `next_charge.date`, never derived from `charge_day`.

Rules the UI relies on:
- A cancelling seat still holds its espacio until `access_until`, so `can_add` stays false
  while every espacio has one; `add_frees_on` gives the date the UI prints (mockups 05, 07).
- `month_total_cents` and `upcoming` leave out cancelling seats (mockup 05: 45 €).
- A past_due seat adds an `upcoming` entry dated `payment_failed_at` with `amount_due_cents`
  (mockup 06, "pendiente, Stripe lo reintenta").
- 0 seats: `seats: []`, the bands sell; `next_workspace` is MultitecUA and `first_charge` uses
  the 28th (mockup 08). `programme_full` shows "Avisarme", `no_workspace` the claude-seats text
  with no button (component sheet).

### Per-seat actions

| Action | Endpoint | Answer |
|---|---|---|
| Subscribe first account (08) or add another (09) | `POST /claude/seats` `{tier}` | `{checkout_url}` of claude-seats (anchored to the target espacio's day, espacio chosen server-side by `pick_workspace`), `409 all_workspaces_taken`, `409 programme_full`, `403 not_member` |
| Cancel one account (07) | `POST /claude/seats/{id}/cancel` | `{access_until}`; cancel at period end, the other accounts untouched |
| Reactivate (07) | `POST /claude/seats/{id}/resume` | `{state}`; only before `access_until` |
| Card and receipts (07, 06) | `POST /claude/seats/{id}/portal` | Stripe billing portal URL for that subscription's customer |

The old single-seat endpoints stay until the app no longer calls them.

### `GET /services` (S-5)

```json
{
  "groups": [
    {"key": "subscriptions", "items": ["claude", "fee"]},
    {"key": "multitec",  "items": [{"id": "minecraft", "status": {"online": true, "players": 0}, "inside_app": true},
                                    {"id": "books", "status": {"count": 1329}}, {"id": "info"}, {"id": "portal"}]},
    {"key": "google",    "items": [{"id": "mail"}, {"id": "calendar"}, {"id": "drive"}, {"id": "chat"}, {"id": "directory"}]},
    {"key": "community", "items": [{"id": "discord", "status": {"online": 14}}, {"id": "web"}]},
    {"key": "board",     "items": [{"id": "claude-board"}, {"id": "cms"}]}
  ],
  "feed_age_seconds": 60
}
```

Names, descriptions and icons live in the app (ARB keys `service_<id>_title`,
`service_<id>_sub`, an icon table by id), so a Spanish UI can never show an English
description again; the server sends ids, URLs, group membership and live status only. `board`
only for role junta. No `cloud` id while S-3's flag is off.

### Planes

`GET /membership` (unchanged) + `GET /claude/seats` + `GET /events?limit=1&upcoming=1` +
`GET /notifications?limit=1&kind=notice`. "Próximos cobros" is computed in the app from
`claude.next_charge` and `membership.next_charge`.

### Yo and the avatar (S-10)

`GET /me` returns name, member number, valid until, QR payload and the photo:

```json
{"name": "Laura Gómez", "member_number": "0427", "valid_until": "2027-06-24",
 "photo": {"url": "/api/v1/me/photo?v=3f9a", "has_photo": true},
 "change_photo_url": "https://myaccount.google.com/personal-info"}
```

`GET /api/v1/me/photo` serves the member's Google photo same-origin (web: the server fetches
it for the verified email through Admin SDK Directory `users.photos` or the People API with the
house's Workspace delegation, cached; mobile: Firebase `photoURL`). `v` changes when the photo
changes, so the app can cache by URL. `has_photo: false` means the app draws the silhouette and
fetches nothing. "Cambiar foto" opens `change_photo_url` outside the app (S-9); the new photo
appears on the next load, the app never uploads one.

`PUT /me/prefs` for the three notice switches (`charges`, `events`, `claude`). Theme and
language stay on the device.

## Decisions taken (orchestrator, 2026-11-29)

1. "cuenta de Claude" everywhere in the member app ("plaza" only on the board's capacity).
2. Letter in the hexagon **and** the full tier name next to it.
3. No favourites.
4. Desktop side rail from 1024 px.

## Fixes from D2

| D2 finding | Fix | Where |
|---|---|---|
| 1 blocker, every account charged on the 28th | Verified in claude-seats: main bills on the 28th (constant), the second espacio on its mirror's `next_charge_at` day, read as **26** (`2026-12-26T07:16:40Z`). Every account now shows its own espacio and day; Estándar in Multitecua-Teams: "cobro el 26 dic", ends "25 dic", add flow "9,00 € hoy, del 29 nov al 25 dic, luego 10 € cada día 26" (`first_charge_plan(10, 29 nov, 26)`), Premium there 40,50 €. Próximos cobros has one row per account and date. Manage says "cada una el día de su espacio". Contract: no global `anchor_day`; `workspace.charge_day`, per-seat `next_charge`, `upcoming[]`, `first_charge` for `next_workspace` | 02 to 07, 09, 13, contract |
| 2 major, S-10 not designed | `MtAvatar` in three states (Google photo, silhouette, loading) in header, rail and a 64 px avatar in the Yo card with "Cambiar foto"; row "Cambiar foto" in Tu cuenta; sheet 11b explains the photo comes from Google and opens myaccount.google.com outside the app. Contract: `/me.photo`, `/me/photo` same-origin, `change_photo_url` | 01 (silhouette), all headers, 11, 11b, 12, 13, 14, contract |
| 3 major, Servicios offers "Añadir" with no room | The Servicios band follows `can_add` like Planes: no button, the same dim sentence | 10, 10c, 14 |
| 4 major, dark band invisible | Dark: band and member card on Rojo 5 with a 1 px Rojo 1 edge (4.6:1 against the page; the fill alone is 1.1:1); inner text 17:1 / 9.9:1 / 5.2:1 | all dark renders |
| 5 major, two accounts of one tier look alike | Every seat row says espacio and its own date; new mockup 04b with two Premium accounts (MultitecUA 28 dic, Multitecua-Teams 26 dic) | 04b, all seat rows |
| 6 major, Servicios does not sell and hides state | Servicios band in three states: sells both tiers with "Elegir mi cuenta de Claude" (10b), "2 activas" (10), "Cobro fallido" in red (10c) | 10, 10b, 10c |
| 7 minor, states not drawn | 07b: one account just paid ("Solicitada", singular copy "Tu cuenta de Claude"); component sheet: all five seat states, band "Ahora no quedan cuentas libres" + "Avisarme", band "no se puede añadir" (no_workspace), skeleton for Próximo evento, empty Último aviso | 07b, 12 |
| 8 minor, mono rule broken; "50 %" wrap | "sin cobros" in Ubuntu; manage card amounts in Martian Mono, dates and words in Ubuntu; amounts inside sentences stay in Ubuntu; every "€" and "%" joined with U+00A0 | 05, 07, 08, 09 |
| 9 minor, doubled hairline | No divider after the last row of a group (CSS and component spec) | all groups |
| 10 minor, desktop only at 1280, Junta in the first column | Two columns 1024 to 1279, three from 1280; Junta last; renders at 1024 added | 13, 14 (`-1024`) |
| 11 minor, icon and meaning slips | "Gestor de la web" gets a pencil; the Claude logo sits in a neutral red hexagon, not the Premium badge; this file says which sections have no chip and why | 10, 14, this file |
| 12 minor, two buttons inside one link | The Servicios band is a section with two real buttons, each 44 px with its own target | 10, 10b, 10c, 14 |
| 13 minor, dark nav active below 3:1 | Dark active highlight Rojo 5, icon Rojo 1 on it 5.2:1 | all dark phone renders |
| 14 minor, money messages incomplete | 06: Próximos cobros adds "Claude Estándar, pendiente, 26 nov, 10,00 €, Stripe lo reintenta"; 07 info: "Para pasar de Estándar a Premium: cancela la Estándar. Cuando termine, añade una Premium. Es otra cuenta, sin los chats de la anterior." | 06, 07, 07b |
| 15 minor, S-9 not noted | Note under Layout: open-in-new = `LaunchMode.externalApplication` | this file |

# Multitec app v2, design round D: redesign proposal

Backlog items: **S-4** (switches), **S-5** (Servicios grouped), **S-6** (Claude as a core
subscription, real tiers, several seats), **S-7** (design round over the whole app). The design
already follows S-1 (no coffee entry), S-2 ("Próximo evento" and "Último aviso") and S-3 (no
Cloud anywhere).

Audit these mockups answer: `~/.local/state/multitec-app/audits/D1-design-audit.md` (24
findings, from the live commit `fd21ec9`). Previous round: `../mockups/DESIGN-DECISIONS.md`.
Everything there still holds unless this file changes it.

## Files

| # | Mockup | What it shows |
|---|---|---|
| 01 | `01-planes-sin-claude.html` | Planes, no Claude account: the Claude band sells both tiers |
| 02 | `02-planes-estandar.html` | Planes, one Estándar account, "Añadir cuenta" |
| 03 | `03-planes-premium.html` | Planes, one Premium account, "Añadir cuenta" |
| 04 | `04-planes-dos-cuentas.html` | Planes, Premium + Estándar, total 55 € al mes, no more room |
| 05 | `05-planes-una-termina.html` | Planes, Estándar ends on 27 dic: no charge, total drops to 45 € |
| 06 | `06-planes-cobro-fallido.html` | Planes, Estándar payment failed: alarm first, row in red |
| 07 | `07-claude-gestionar.html` | Claude, manage N accounts: one card per account, its own actions |
| 08 | `08-claude-elegir.html` | Claude, first account: Estándar or Premium, today's charge |
| 09 | `09-claude-anadir.html` | Claude, add another account: current one, new total, warnings |
| 10 | `10-servicios.html` | Servicios grouped (S-5), Claude band on top |
| 11 | `11-yo.html` | Yo with the new switches (S-4) and settings |
| 12 | `12-componentes.html` | Component sheet: every redesigned component with its sizes |
| 13 | `13-escritorio-planes.html` | Desktop 1280: side rail, two columns |
| 14 | `14-escritorio-servicios.html` | Desktop 1280: three columns of groups |

Renders in `png/`: `<name>-light.png`, `<name>-dark.png` (390x844 @2x; desktop 1280x800 @1x)
and `<name>-<theme>-full.png` at the real content height. Contact sheets `png/_sheet-1..5.png`
(6 labelled renders each; sheet 5 holds the four desktop renders).
Rebuild: `python3 _build/gen.py && sh _build/render.sh && python3 -I _build/sheets.py`.
Any HTML takes `?theme=dark` and `?full`.

"Today" in every mockup is **29 nov 2026**. Prices and first charges come from claude-seats'
own `pricing.first_charge_plan` on that date: Premium 43,50 € today then 45 € on the 28th,
Estándar 9,67 € today then 10 €. Names, member number and card digits are invented.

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

Copy rules unchanged: Spanish, "tú", no long dash, no first person plural, status as a word.

## Finding by finding

| Audit finding | Change | Mockups |
|---|---|---|
| 1 blocker, one seat only | Seat **list** everywhere: one row per account (tier badge, name, state word, price, next charge), "Total al mes" under the list, count hexagon from 2 accounts. Server contract below | 02 to 07 |
| 2 blocker, no add path | "Añadir cuenta" next to "Gestionar" in the band while room is left; mockup 09 shows the current account, the type of the new one, the total before and after ("45,00 € → 55,00 €"), what is paid today (9,67 €) and the three claude-seats warnings. When every espacio is taken, the button goes and one dim sentence says why | 02, 03, 04, 07, 09 |
| 3 blocker, no cancel on cold open | Each account card carries its own actions: "Tarjeta y recibos" (opens Stripe) and "Cancelar esta cuenta"; cancelling cards show "Reactivar". Actions do not depend on a feature list loaded elsewhere; an action the server refuses answers with its error | 07 |
| 4 wording | Glossary above, applied on every screen | all |
| 5 Claude not core | **Claude band**: the one dark (Gris 5) surface of the app in both themes, red hexagon decoration, Rojo 1 kicker and filled button. Same band in Planes, Servicios and the manage screen; without an account it sells both tiers with prices and one button "Elegir mi cuenta de Claude" | 01 to 07, 10 |
| 6 no totals | "Total al mes" (Martian Mono 20 bold) in the band; new section **Próximos cobros**: date box, what, amount, for Claude (all active accounts, one line) and the fee | 01 to 06, 13 |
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
| `MtClaudeBand` | fill Gris 5 in both themes, border 1 Gris 4, radius 14, padding 16; local tokens: text Gris 1, dim Gris (8.8:1), line Gris 4, accent Rojo 1 (4.6:1, used 13 bold or larger); decoration: three flat hexagons top right (Rojo 96x84, Gris 4 44x38, Rojo 1 at 55% 28x24), purely decorative, behind content; kicker "CLAUDE PARA SOCIOS"; title 20 / 700 max width 250 | no account (sell), 1 account, N accounts, all espacios taken, one cancelling, one failed |
| `MtSeatRow` | grid 40 / 1fr / auto, gap 12, min height 64, hairline top; badge = hexagon 40x44: **Premium** filled `accent` with "P" in `onAccent`, **Estándar** outline 3 px `accent` with "E" in `accent`; name 16 / 700; sub 13 `textDim` ("Cobro el 28 dic"); right column status word + amount (Martian Mono 13 "45 €/mes") | active, cancelling (name and amount dim, "Termina 27 dic", "sin cobros"), past_due (red word) |
| `MtSeatCountBadge` | hexagon 30x26, Rojo 1, number 13 / 700 Rojo 5; only from 2 accounts | |
| `MtMonthTotal` | top border 2 `line`; label 13 / 700 uppercase +0.08em; value Martian Mono 20 / 700; note 13 `textDim` with the next charge | |
| `MtTierOption` | radius 8, border 1 `line`, selected border 2 `accent`, padding 16; hexagon radio 24x26 (selected: ring + filled centre); name 20 / 700; price Martian Mono 26 `accent` + "al mes" 13; three facts with 8 px hexagon bullets; optional flag "Más uso" (13 / 700 on `accent`, radius 3) | idle, selected, unavailable ("Próximamente", no price) |
| `MtPriceLadder` | rows 13 with hairlines; label `textDim`, value Martian Mono 700 right; the "today" row 16 / 700 with the value 20 in `accent` | subscribe, add |
| `MtChargeRow` (Próximos cobros) | grid 48 / 1fr / auto, min height 56; date box: day 20 / 700, month 13 / 700 uppercase `accent`; title 700, sub 13; amount Martian Mono 700 | |
| `MtAlarm` | border 2 `warn` all round (never a left edge only), radius 8, padding 12 16 16; lead word with alert icon in `warn` 700; body 13; one filled button | payment failed |
| `MtInfo` | border 1 `line`, radius 8, 13 `textDim`, bold lead in `text` | neutral note |
| `MtListRow` | min height 60; hexagon icon 40x44 on Gris 2 (dark: Gris 4), glyph 20 `text`; red hexagon only for the user's own subscription; title 16 / 700, sub 13 `textDim`; trailing arrow (in app) or open-in-new (leaves the app) in `textDim` | link, external, with status word |
| `MtGroup` | `MtCard` with padding 0 16 holding rows; header above: 13 / 700 uppercase +0.1em, count 13 `textDim` right; 24 above, 8 below | |
| `MtSectionTitle` | 13 / 700 uppercase +0.1em, 40x4 `accent` rule below; optional link right (13 / 500 `accent`, 44 tall); 32 above, 12 below | |
| `MtEventCard` (compact) | grid 104 / 1fr, radius 14, photo left full height (min 112), when 13 / 700 uppercase `accent`, title 700, place 13 `textDim`, link "Ver el evento" | |
| `MtMemberCard` | Gris 5 in both themes, border 1 Gris 4, radius 14; kicker Rojo 1; name 20 / 700; number and date in Martian Mono; QR 84x84 on Blanco, radius 3 | |
| `MtSideRail` (≥1024) | width 248, border right `line`; brand; items 48 tall, radius 5, icon 22; current = `inkRaised` fill + 1 px `line` + icon `accent`; member block at the bottom | |
| `MtNavBar` (<1024) | unchanged from round A (68 tall, hexagon highlight 48x32) | |

Layout: phone padding 16; content max width 600 between 600 and 1023 px (centred, bottom
nav); from 1024 px the rail and the column grids of mockups 13 and 14 (max 1040, gap 24).

## API contract the screens need

All under `/api/v1`, JSON, `feed_age_seconds` where data comes from a feed, errors with a
stable `code`. Amounts in cents. The language is the app's (`?lang=`), never the browser's.

### `GET /claude/seats` (replaces `GET /claude/seat`)

Tier comes from claude-seats' own `tier_for_refs(prices, products, metadata)`: the price paid
decides, metadata only when no price is present, Premium as the legacy default.

```json
{
  "seats": [
    {
      "id": "sub_...",                  // Stripe subscription id (opaque to the app)
      "tier": "premium",                // "premium" | "standard" (tier_for_refs)
      "state": "active",                // "requested" | "active" | "past_due" | "cancelling"
      "workspace": {"key": "main", "name": "MultitecUA"},
      "price_cents": 4500,
      "currency": "EUR",
      "next_charge": {"date": "2026-12-28", "amount_cents": 4500},   // null when cancelling
      "access_until": null,             // "2026-12-27" when cancelling (ADR 0037: day before the charge)
      "payment_failed_at": null,        // "2026-11-28" when past_due
      "grace_until": null,              // only when known
      "card": {"brand": "visa", "last4": "4242"},                   // null if unknown
      "can_cancel": true, "can_resume": false
    }
  ],
  "month_total_cents": 5500,            // sum over seats that will charge next cycle
  "next_charge": {"date": "2026-12-28", "amount_cents": 5500},       // null without charging seats
  "anchor_day": 28,
  "tiers": {
    "standard": {"price_cents": 1000, "usage": "1.25", "available": true},
    "premium":  {"price_cents": 4500, "usage": "6.25", "list_price_cents": 9000, "available": true}
  },
  "first_charge": {                     // pricing.first_charge_plan for today, per tier
    "standard": {"amount_cents": 967, "days": 29, "anchor": "2026-12-28", "free_start": false},
    "premium":  {"amount_cents": 4350, "days": 29, "anchor": "2026-12-28", "free_start": false}
  },
  "can_add": true,                      // a free workspace exists for this member AND capacity.free > 0
  "add_blocked": null,                  // "all_workspaces_taken" | "programme_full" | "not_member"
  "next_workspace": {"key": "second", "name": "Multitecua-Teams"},  // where a new account would go
  "capacity": {"free": 23, "total": 150},
  "feed_age_seconds": 120
}
```

Rules the UI relies on:
- A cancelling seat still holds its workspace until `access_until`, so `can_add` stays false
  while every workspace has one (mockup 07 says when it frees).
- `month_total_cents` and `next_charge` leave out cancelling seats (mockup 05: 45 €, "una sola
  cuenta").
- 0 seats: `seats: []`, the band sells; `can_add` false with `programme_full` shows
  "Avisarme" (round A) instead of the button.

### Per-seat actions

| Action | Endpoint | Answer |
|---|---|---|
| Subscribe first account (08) or add another (09) | `POST /claude/seats` `{tier}` | `{checkout_url}` of claude-seats (anchor 28, the workspace chosen server-side), `409 all_workspaces_taken`, `409 programme_full`, `403 not_member` |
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

### Yo

`GET /me` (name, member number, valid until, QR payload) and `PUT /me/prefs` for the three
notice switches (`charges`, `events`, `claude`). Theme and language stay on the device.

## Open points for Sergio

1. "cuenta de Claude" replaces "plaza" in the member app (claude-seats wording). Keep "plaza"
   only on the board view?
2. Badge letters "P" and "E" inside the hexagon, or the full word under it?
3. Favourites: drop them, or add the "Editar fijados" mode later?
4. Desktop rail from 1024 px, or keep the phone column with a top bar?

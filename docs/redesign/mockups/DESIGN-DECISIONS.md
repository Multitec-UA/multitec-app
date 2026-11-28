# Multitec app v2: design decisions per screen

Mockups: plain HTML + CSS in this folder, `png/` holds renders (390x844 at 2x), `index.html` is the contact page.
Rebuild: `python3 _build/build.py && sh _build/render.sh && python3 -I _build/sheets.py && python3 -I _build/index_gen.py`.
All data is invented (first names only). "Today" in every mockup is 20 Nov 2026, so day counts are real: 24 jun 2027 is 216 days away, the Claude cycle day 28 is 8 days away.
Add `?theme=dark` to any HTML to see dark. Open the HTML on a desktop to scroll inside the phone; the PNG shows the first 844 px only.

## Global decisions

- **Hexagon ring** is the days meter for both subscriptions (the logo hexagon as the one decorative shape). Ring = share of the period still left; number inside = days.
- **State is a word first**, colour second (`MtStatusText`: hex bullet + uppercase word). Red means "action needed or brand accent"; there is no green (brand has none). Grey hex = off/pending.
- **Every action says what will happen before it happens**: dates, amount, what is kept (04, 06, 09, 10).
- Cancel is always reachable (red outline button at the bottom of the manage screens), honest and 2 steps, never hidden.
- Money screens hand off to Stripe in the browser (open decision 3 of the product plan, recommendation kept).
- Tab bar: 4 tabs (Suscripciones, Agenda, Servicios, Yo), 5 for the board. Detail screens hide the bar and use a pinned action bar with the primary action.
- Copy: Spanish, talks to the reader, no long dash, no first person plural, no exclamations (checked with grep on the HTML).
- Contrast (computed, WCAG): Rojo on Gris 1 7.6:1, Rojo on white 8.2:1, white on Rojo 8.2:1, Gris 4 on Gris 1 7.2:1, Gris on Gris 5 8.8:1, **Rojo 1 on Gris 5 4.6:1 (AA for text, but thin; the research doc said 5.4, measured value is 4.6)**, Rojo 5 on Rojo 1 (dark buttons) 5.2:1. Keep Rojo 1 text at 13 px bold or larger on dark.
- Where the mockups deviate from the research doc: the dark card uses a 1 px `line` border (same grey as ground, as the doc advises); the "hero band" of 01B uses Gris 5 in both themes with Rojo 1 accents.

## Screens

| # | Screen | Answers | Decisions | Open for Sergio |
|---|---|---|---|---|
| 01A | Suscripciones, anillos | "How are my two subscriptions?" | Two equal cards, a ring each, two buttons each. Most direct reading of the product plan. | **Choose A, B or C** |
| 01B | Suscripciones, héroe + cinta | Same | The fee is the hero (dark band, 196 px ring, one sentence). Claude is a compact card with a linear meter. Says the fee matters most. | idem |
| 01C | Suscripciones, doce meses | Same | The fee as 12 hexagons (one per month) plus a big number, three quick tiles (Renovar, Tarjeta, Recibos). Claude as 30 day ticks. Most "explains the year", least familiar. | idem |
| 02 | Seis estados | What does the fee card look like in each state | Active, expiring (<30 d, filled CTA "Renovar"), expired, pending board approval (dashed ring, "48 h máx."), no automatic renewal ("Reactivar cobro"), visitor (dashed ring, 12 €). | Wording of "Reactivar" vs "Volver a ser socio" |
| 03 | Cuota: gestionar | What is my year, how did I pay, what can I do | Ring and dates, 12 month timeline (grey = used, dark = today), card, 3 receipts, "Renovar ya", "Cambiar tarjeta", cancel at the bottom. | Show all receipts inline or a separate list |
| 04 | Renovar | What happens if I renew now | Review step of a 3 hex stepper. Block "No pierdes días: tu nueva fecha será 24 jun 2028" with the arithmetic (216 + 365). | Confirm the rule "new date = old date + 1 year" is what n8n implements |
| 05 | Pagar y cambiar tarjeta | Where does the card go | Explains the Stripe portal handoff in 3 steps, shows the current card, says Multitec never sees the number. | None |
| 06 / 06b | Cancelar, pasos 1 y 2 | What do I lose | Step 1: five consequences (keeps paid year, no refund, account closes that day, Claude is separate, can return). Primary button is "Mantener" (stay), cancel is the outlined one. Step 2: summary table and optional reason. | Keep the optional reason? Is the reason stored anywhere |
| 07 | Unirse | How do I join | From `inscripcion.html`: price card 12 €/año, hex stepper (paga, junta aprueba, bienvenida), approval box (refund if rejected), perks. Pinned CTA "Pagar 12 € y unirme". | Which perks to list (5 shown of 11) |
| 08 | Claude: gestionar | Where is my seat | Ring to day 28, capacity meter, seat state stepper, change plan, card, independent-of-fee notice, cancel. | None |
| 09 | Claude: solicitar | What does it cost, are there places | Tier radios, price ladder (public 90, 50 % off, pay today 12,00 prorated, then 45/month), capacity 23 of 150. **Premium price (90 €/month) is a placeholder; only 45 € is documented.** | Real tier names, prices, descriptions |
| 10 | Claude: cancelar | What happens to the seat | Seat kept until the 27th (the day before the charge), no more charges, access lost. Offers "change plan" as the alternative. | Confirm timing rule with ADR 0037 |
| 11 | Agenda | What is coming | Filter segments, photo cards with date and "Apuntarme". Event names are invented. | RSVP in phase A or only "add to calendar" |
| 12 | Servicios | What can I use | Search first, 2x2 doors (Claude, Cloud, Minecraft, Biblioteca), Info hub row, directory with favourites. | Door order |
| 13 | Minecraft | Can I play, is my IP allowed | Server status, access ring (days left), labelled addresses (masked), pinned "Permitir mi IP actual". | None |
| 14 | Yo | Who am I here | Digital card (hex motif, QR is a fake pattern, not scannable), theme Claro/Sistema/Oscuro, language, notification toggles. | What the real QR encodes |
| 15 | Junta | How is the association | Three numbers, pending approvals with time left, services status. First tab is labelled "Cuotas" here because five tabs do not fit "Suscripciones" at 13 px. | Keep "Cuotas" for the board only, or rename the tab for everybody |
| 16 | Barra inferior | Nav details | 4 vs 5 tabs, badge as red hexagon with a number, dark variant. | None |

Screens delivered also in dark: 01A, 01B, 01C, 03, 12.

## Component inventory for the Flutter build

Tokens: `MtColors`, `MtSpacing` (4/8/12/16/24/32/48/64, tap 44/52), `MtShape` (radii 3/5/8/14, hex flat and pointy), `MtMotion` (160 ms, `Cubic(.2,.6,.3,1)`), text scale 13/16/20/26/34/44 (Ubuntu 400/500/700; Martian Mono for amounts). Values are in `tokens.css`.

| Component | Props | States |
|---|---|---|
| `MtHexRing` | `fraction`, `size`, `centerValue`, `unit`, `tone` (accent/off), `dashed` | active, expiring, expired (empty, off), pending (dashed), visitor (dashed) |
| `MtStatusText` | `label`, `tone` (ok, action, off) | ok, action, off (hex bullet + uppercase word) |
| `MtSubscriptionCard` | `kicker`, `status`, `ring`, `facts[]`, `primary`, `secondary` | six fee states (02), seat states (active, requested, removing, none) |
| `MtHeroBand` | `subscription` | dark band variant (01B) |
| `MtMonthStrip` | `months=12`, `consumed`, `today` | also used as timeline in 03 |
| `MtTickStrip` | `total`, `elapsed` | seat cycle (01C) |
| `MtMeter` | `fraction`, `label` | seat capacity |
| `MtHexStepper` (horizontal) | `steps`, `current` | done, now, todo |
| `MtTimeline` (vertical hex steps) | `items[{title, detail, state}]` | done, now, todo |
| `MtPriceLadder` | `rows`, `total`, `footnote` | renew (04), seat (09) |
| `MtConsequenceList` | `items[{icon, title, detail}]` | cancel flows (06, 10) |
| `MtRadioHex` | `title`, `subtitle`, `price`, `selected` | selected, idle |
| `MtActionBar` | `primary`, `secondary`, `note` | pinned bottom, safe area aware |
| `MtButton` | `kind` (filled, ghost, line, danger-outline), `size` | enabled, hover/pressed (Rojo 4 / Rojo 3), disabled |
| `MtTile` (door) | `icon`, `title`, `subtitle`, `status` | idle, with status |
| `MtListRow` | `leadingHex`, `title`, `subtitle`, `trailing` | link, external, toggle |
| `MtEventCard` | `photo`, `tag`, `title`, `date`, `meta`, `rsvp` | upcoming, going |
| `MtSegmented` | `options`, `selected` | for filters, theme, language |
| `MtToggle` | `value` | on, off (hex thumb) |
| `MtNotice` | `lead`, `body` | word-led, no coloured edge |
| `MtMemberCard` | `name`, `number`, `validUntil`, `qrData` | active, expired |
| `MtNavBar` | `tabs`, `current`, `badge` | 4 or 5 tabs, badge as hexagon, light/dark |
| `MtSearchField` | `hint`, `query` | idle, typing, empty result |
| `MtSkeleton`, `MtEmptyState` | not drawn here | loading, empty (needed by the build) |

## Not drawn (flagged)

Event detail, announcement detail, link directory results, invoices list, Cloud apps detail, change-tier screen (replaced by "cancel and request the other", see 08 and 10), junta pending-approval detail. All are listed in the product plan.

# Audit of the Multitec app v2 mockups

Independent audit, 2026-11-28. Scope: `docs/redesign/mockups/` (19 HTML screens, 24 screen PNGs, `tokens.css`, `mockup.css`, `DESIGN-DECISIONS.md`) against `05-product-plan.md` section 0, `research/03-design-language.md`, `research/02-portal-inventory.md` and `research/04-services-and-integrations.md`. The mockups were not edited.

Limits of the evidence: each PNG shows only the first 844 px of the screen (the HTML scrolls). Content below the fold was read from the HTML, not seen. Contrast ratios were computed from the hex values in `tokens.css` with the WCAG formula. Touch sizes come from `mockup.css`.

## Verdict: PASS WITH FIXES

Strong base: one coherent system, honest "what will happen" copy, the real business rules mostly respected (paid year kept, no refund, day 28, seat removed on the 27th, board approval, Stripe handoff). Three items must change before this goes to Flutter (3 blockers), because they either confuse the core question or promise something the backend does not do.

## Mechanical checks

| Check | Result |
|---|---|
| Long dash `—` in HTML, CSS, DESIGN-DECISIONS.md | 0 hits |
| First person plural (nosotros, nuestro, hemos, estamos, podemos...) in the HTML | 0 hits |
| PNG size of the 24 screen renders | all 780 x 1688 (390 x 844 at 2x) |
| PNG blank check (grey range and distinct tones on a downscale) | none blank, 190 to 248 distinct tones each |
| Contact sheets `_contact-sheet-*.png` | 1740 x 2452, extra files, not screens |
| Smallest font in use | 13 px everywhere except the nav badge (11 px) |
| `aria-label` on nav, bell, cards | present; the avatar has none |

## Scores (0 to 5)

| # | Criterion | Score | Evidence in one line |
|---|---|---|---|
| 1 | Core goal in under 3 s | 3 | Fee validity is readable everywhere; "how to cancel" is on no home variant; 01A uses the same "DÍAS" for two different meanings (F1, F13) |
| 2 | Truthfulness vs business rules | 2 | Renew-ahead, in-app cancel and "updates in under a minute" promise things research/04 says the backend does not do (F2, F3, F11) |
| 3 | Brand fidelity | 4 | Only red, Ubuntu, no green, light and dark both built; healthy states shown in alarm red and hexagon over-use (F5, F23) |
| 4 | Usability and IA | 3 | Clean 4 tabs and pinned action bars; 36 and 40 px targets, many portal v1 features without a place (F8, F14) |
| 5 | Accessibility | 3 | Body contrast is excellent (7.2 to 15:1); one real failure at 2.1:1, photo tag illegible, targets below 44 px (F6, F7, F8) |
| 6 | Copy | 4 | Spanish, "tú", short, no long dash, no plural; some term drift and informal tone (F15, F16) |
| 7 | Visual craft | 3 | Mostly tidy; spacing collisions in 12, a hexagon peeking over the QR, crowded 3-digit ring, wrapped tier rows (F17, F19, F20, F21) |

Per screen:

| Screen | Core | Truth | Brand | IA | A11y | Copy | Craft | Note |
|---|---|---|---|---|---|---|---|---|
| 01A home | 3 | 3 | 4 | 4 | 3 | 4 | 4 | Equal cards, 44 px buttons; "216 DÍAS" vs "8 DÍAS" (F1) |
| 01B home | 4 | 3 | 4 | 3 | 2 | 4 | 4 | Best sentence; "DÍAS RESTANTES" 2.1:1 in light (F6); Claude "Gestionar" is a 13 px text link |
| 01C home | 4 | 3 | 4 | 3 | 4 | 4 | 3 | Labels fix the ambiguity; Claude card has no action; empty lower third |
| 02 states | 4 | 3 | 3 | 4 | 3 | 4 | 3 | Healthy and alarm share the same red hexagon (F5); buttons 36 px (F8) |
| 03 manage | 4 | 3 | 4 | 4 | 4 | 4 | 4 | Cancel is below the receipts, off the first screen (F13) |
| 04 renew | 4 | 2 | 4 | 4 | 4 | 4 | 4 | Best "no pierdes días" block, but see F2 |
| 05 pay/card | 3 | 2 | 4 | 3 | 4 | 3 | 3 | Two steppers in one screen (F26); "under a minute" (F11) |
| 06 / 06b cancel | 4 | 2 | 4 | 4 | 4 | 3 | 4 | Honest list; final action does not match the backend (F3) |
| 07 join | 4 | 4 | 4 | 4 | 4 | 4 | 4 | Closest to the website; refund timing vague (F28) |
| 08 Claude manage | 4 | 3 | 4 | 4 | 4 | 4 | 4 | "127 de 150 ocupadas" vs home "23 libres" (F9) |
| 09 Claude request | 3 | 2 | 4 | 4 | 4 | 4 | 3 | Placeholder Premium price and a ladder that ignores the tier (F12); tier rows wrap (F21) |
| 10 Claude cancel | 4 | 4 | 4 | 4 | 4 | 4 | 4 | Rule "until the 27th" matches ADR 0037; step 2 not drawn |
| 11 agenda | 3 | 3 | 3 | 3 | 2 | 4 | 3 | Tag text lost on photo (F7); RSVP vs Eventbrite (F24) |
| 12 servicios | 3 | 4 | 3 | 4 | 4 | 4 | 3 | Zero-gap stacking (F17), star icon reused (F18) |
| 13 Minecraft | 3 | 3 | 4 | 3 | 4 | 3 | 3 | See F20 |
| 14 Yo | 3 | 4 | 4 | 3 | 4 | 4 | 3 | QR overlap (F19); no payments or leave entry |
| 15 Junta | 3 | 4 | 4 | 3 | 3 | 4 | 4 | 36 px "Revisar" (F8); tab label differs (F22) |
| 16 nav | 4 | 4 | 3 | 4 | 4 | 4 | 4 | Claim "every target at least 44 px" is false elsewhere (F8) |

## Criterion 1: the 3-second test, both subscriptions

| Question | 01A | 01B | 01C |
|---|---|---|---|
| Fee: how long is it valid | "216 DÍAS" + "Pagada hasta 24 jun 2027": clear | "216 DÍAS RESTANTES" + sentence: clearest | "216 días de socio hasta el 24 jun 2027": clear |
| Fee: how do I pay | "Gestionar cuota", "Recibos": indirect | Sentence says it renews by itself for 12,00 €: direct | Three labelled tiles (Renovar, Tarjeta, Recibos): direct |
| Fee: how do I cancel | Not shown | "Puedes cancelar cuando quieras" but no path | Not shown |
| Claude: how long | "8 DÍAS" in the same ring as the fee: **ambiguous** (it is days to the next charge, not validity) | "Cobro de 45,00 € el 28 nov, en 8 días": clear | "8 días al cobro": clear |
| Claude: how do I pay | "Gestionar plaza" | Small "Gestionar" link | No action at all on the card |
| Claude: how do I cancel | Not shown (and "Cambiar plan" instead) | Not shown | Not shown |

The ambiguity the brief asked about is real in 01A: two identical rings, "216" meaning "your membership remains valid" and "8" meaning "a charge happens". A member can read "8 días" as "my Claude seat expires in 8 days", which is the opposite of the truth. The Claude ring also fills toward the charge date while the fee ring empties toward expiry, so the same shape encodes opposite things.

## Findings

Severity: blocker (do not build as drawn), major (fix before design freeze), minor (fix in passing).

### Blockers

**F1. blocker. 01A (light and dark), reused in 03 and 08. Same ring, same "DÍAS", two meanings.**
Evidence: 01A ring 1 `216 / días` (validity left, 59 % filled), ring 2 `8 / días` (days to charge on the 28th, 27 % filled).
Fix: unit text must differ and say what it counts: fee ring "días de cuota", Claude ring "días al cobro". Add the one-line sentence of 01B under each ring ("Pagada hasta 24 jun 2027, se renueva sola" and "Cobro de 45,00 € el 28 nov"). Give the Claude ring a different visual (the tick strip of 01C) so a countdown is never drawn like a validity period. If A is not chosen this finding closes by itself, but the same rule must hold in 03 and 08.

**F2. blocker. 03, 04, 01B ("Renovar ya"), 01C ("Renovar"). Renew-ahead promise the backend cannot yet keep.**
Evidence: 04 states "No pierdes días... Tu nueva fecha será 24 jun 2028" and "la renovación automática sigue activa y se cobrará el 24 jun 2028". research/04 section 2.5: the generic Payment Link loses 9 to 93 days on early renewal; only the personal campaign link (`trial_end` = old expiry) keeps them; the generic path has no active-subscription check (one member charged twice); the fix "is not confirmed applied". The renewal webhook row of the membership table: an existing subscriber is redirected to the **portal**, which cannot prepay a year.
Fix: (a) do not show "Renovar ya" to a member whose automatic renewal is active, because there is nothing to do; show it only for expiring, expired and "sin renovación" states (02 already does this for those); (b) keep the 04 arithmetic block, but mark `app-renew` (n8n, `max(old, today) + 1 year`, duplicate guard) as a hard dependency in DESIGN-DECISIONS.md and test it with a negative control before the button ships; (c) if the member still has an active subscription, 04 must say where the payment goes (portal) instead of drawing a Checkout.

**F3. blocker. 06, 06b, 10 and 05. In-app cancel that the backend implements as a Stripe portal action.**
Evidence: research/04 section 2.7 and endpoint list: "Member cancels the Stripe subscription (portal)", `/v1/membership/cancel-info` "action goes to portal", `/v1/claude/seat/portal`. 05 even says "Tarjeta, recibos y cancelación están en esa página" while 06b offers a native "Cancelar renovación" button and a reason picker. Two cancel paths are drawn and neither says what the last tap does. The reason list has no storage (DESIGN-DECISIONS asks it as an open question).
Fix: decide one path. Recommended: keep the honest two-step explanation (it is the best part of the set), and make the last button say what it does: "Cancelar en Stripe" with the note "Se abre Stripe. Allí confirmas." Then the in-app screen after return shows "Renovación cancelada. Sigues como socio hasta 24 jun 2027" (a state that is not drawn today). Drop the reason picker unless a table to store it exists. Same for 10: the final button opens the seat portal, and the post-return state must exist.

### Major

**F4. major. Home, 02, 08, 09. Failed payment and non-active seat states are missing.**
Evidence: 02 draws six fee states but no "cobro fallido / past due", the most common real reason to open the app. No seat state other than "Activo" is drawn: requested, waiting for the invite, removing (after cancel), capacity full, and the "visitor or non-member" Claude card (product plan section 0: "a visitor sees the same cards in not subscribed state"). DESIGN-DECISIONS lists these in the component inventory but does not draw them. research/04 section 2.7 also says the retry behaviour of a failed charge is unverified.
Fix: add 02b with fee: cobro fallido; seat: sin plaza, solicitada, activa, "se cancela el 27 nov", completo. Copy for a failed charge: what happened, until when the access holds, one button "Actualizar tarjeta".

**F5. major. All screens (`.statusword`). Healthy and alarming states look identical.**
Evidence: `mockup.css` line 58 paints the status hexagon with `--accent` red for every state; 02 shows `PAGADA`, `18 DÍAS` (expiring), `CADUCADA` with the same red hexagon. 03-design-language section 10.11: "dim by default; red only when action is needed". Home states are therefore not scannable by colour, and the "at a glance" goal rests on reading the word.
Fix: OK states get a hollow hexagon in `text-dim`; only "caduca pronto", "caducada", "cobro fallido" get the filled red hexagon. The ring stays red (it is the brand), the status word carries the alarm.

**F6. major. 01B light theme. Ring caption and track fail contrast.**
Evidence: `.ring .unit` uses `--text-dim` (Gris 4 `#505353`) on the band `#1E2121` in the light theme: **2.09:1** for "DÍAS RESTANTES" (13 px). The ring's elapsed track uses the same grey, 2.09:1. The dark theme looks right (Gris `#BCBFBE`, 8.75:1), so the band does not switch tokens.
Fix: `.band` sets `--text-dim: var(--gris)` and `--line: var(--gris-4)` only for the track. Add the pair to the contrast list in DESIGN-DECISIONS.md.

**F7. major. 11 agenda. Event tag unreadable on photos.**
Evidence: `.photo .tag` is Rojo 1 `#FF3A41` over a photo; on the first card ("TALLER") it sits on a red-toned jacket and almost disappears. No scrim at the top.
Fix: put the tag on a solid Gris 5 plate (as the website events do) or use white text with the top scrim `rgba(30,33,33,.78)`.

**F8. major. Touch targets below 44 px (the doc and 16 say 44 px minimum, "cada zona de toque mide al menos 44 px").**
Evidence in `mockup.css`: `.btn.sm` = 36 px (02: six buttons; 11: "Apuntarme" x3; 15: "Revisar" x3); `.seg a` = 10 px + 13 px x 1.5 + 10 px, about 40 px (11 filters, 14 theme and language); `.avatar` 36 px with no label; 01B Claude "Gestionar" is a bare 13 px text link, about 20 px high.
Fix: raise `.btn.sm` to `min-height: 44px` (keep the smaller visual with padding), segmented to 44, make the avatar a 44 px target with an `aria-label`, and give the whole Claude card of 01B a 44 px row.

**F9. major. 01A, 01B, 01C, 08, 09, 15. Seat capacity is told in two directions and the bar contradicts a label.**
Evidence: home "23 de 150 libres"; 08 "127 de 150 ocupadas" (bar red = taken); 09 "Plazas libres 23 de 150" with the bar 85 % red, which reads as "85 % free"; 15 "127 de 150 plazas".
Fix: one direction everywhere. Recommended "quedan 23 plazas" with the bar filled for what is left (23 / 150), and the Junta view the same words flipped explicitly ("127 de 150 en uso").

**F10. major. 01A and 01B/01C card actions, 08. "Cambiar plan" is a first-class button for an action that does not exist.**
Evidence: 08 says "Se cambia cancelando y pidiendo el otro"; DESIGN-DECISIONS: change-tier screen "replaced by cancel and request the other"; research/04 documents no tier change. On a full programme a member who cancels loses the seat for good.
Fix: remove it from the home card. Second button on the Claude card: "Pagos" (opens the portal handoff). Put "Cambiar de plan" in 08 only, with the warning "Pierdes la plaza si el programa se llena entre un paso y otro".

**F11. major. 05, 04. "El estado se actualiza en menos de un minuto".**
Evidence: research/04 R1 and section 2.6: `member-membership` feed TTL 48 h, mirror daily; a renewing member would see "caducada" for hours unless the BFF overrides with live Stripe data (item 10, not built). Principle 3 of the plan (cached data with "actualizado hace N min") is not drawn anywhere.
Fix: write "Puede tardar unos minutos" and draw the interim state "Pago recibido, confirmando" for the card and the ring. Draw the "actualizado hace N min" line once on the home.

**F12. major. 09. Placeholder prices and a price ladder that ignores the selected tier.**
Evidence: Premium 90 euro/month is invented (DESIGN-DECISIONS admits only 45 is documented); the ladder always shows "Precio público 90 euro struck, 50 % menos, pagas hoy 12,00 euro, desde el 28 nov 45,00 euro", which is only true for Standard. Selecting Premium would need 180 / 90 and a different proration (8 of 30 days of 90 = 24,00).
Fix: do not show the Premium price until it is real; make the ladder a function of the tier (the `MtPriceLadder` component already takes rows); add "Estimado" style notes only if the proration can differ.

**F13. major. Home 01A/01B/01C and 03. Cancel is not answerable in 3 s and sits off screen in 03.**
Evidence: no home variant shows a cancel route (01B only says "puedes cancelar cuando quieras"); in 03 the "Cancelar mi suscripción" button is the last element, below three receipts, outside the first 844 px. The plan says "the cancel path is honest and short, never hidden".
Fix: add a plain text row "Cancelar suscripción" under the card buttons on both manage screens, above the receipts, with `danger` outline. On home, put a small "Cancelar" in the card overflow or the manage entry; at minimum each card sentence ends with the path ("Gestionar > Cancelar").

**F14. major. IA. Portal v1 features with no place in the mockups.**
The designer flagged some as "not drawn". The following are not flagged or not placed (checked against research/02 section 8 "Must be in app v1 and v2"):
- Notifications inbox (the bell has a dot, but no screen; push is only three toggles).
- Library browse (OPDS) behind the "Biblioteca" door; Cloud apps detail; event and announcement detail; invoices list; link directory results (all flagged, still missing).
- Community presence (Discord online, GitHub org stats) and Drive news ("Novedades en el Drive"): no home, not even a row.
- "Mi solicitud" states (pendiente, aprobada, rechazada, reembolsada): only a row "Mis datos y solicitudes"; the visitor "Ver estado" in 02 has no target.
- Leave Multitec as a named entry in Yo (product plan section 3 lists it).
- Sign-in, first-run, offline and error screens, loading skeletons, and the English version.
- Minecraft: the server address to copy (`mc.multitecua.com:25565`, Bedrock `:19132`, Switch 2 DNS), the 10-address limit, how to remove an address, and the router status pending, accepted, unknown (research/04 section 3.4).
- Junta v2 items: overdue fees, Stripe monthly summary, procedures and expedientes, seat requests, board link directory (113 tiles), the approval detail behind "Revisar".
Fix: add the missing ones to the "Not drawn" list with an owner and a phase, and draw at least the notifications inbox, the Minecraft address block, "Mi solicitud" and the offline line before the freeze.

### Minor

**F15. minor. Copy. One thing, five names.** Cuota (06 title), suscripción (03 button, 06 "Mantener mi suscripción", 07), renovación (06b "Cancelar renovación"), plaza (08, 10), "plan" (01A). Pick: "cuota" for the fee, "plaza" for Claude, "renovación automática" only for the Stripe setting. Buttons: "Cancelar cuota" and "Cancelar plaza" everywhere.

**F16. minor. 06b. Optional reason preselected.** "Termino mis estudios" is already selected, which records an answer nobody gave. Start with none selected. "Mejor me quedo" is a friendly but inconsistent label next to "Mantener mi suscripción" in 06; use one phrase.

**F17. minor. 12 servicios. Spacing collisions.** Search box and the 2x2 doors have a 2 px gap; the doors and the "Info hub" row have 3 px (y 348 to 350 and 960 to 963 in the 2x PNG). Everything else in the set uses 12 or 24. Use `--s3` between all three blocks.

**F18. minor. 12. The star icon is reused for four unrelated things.** Claude door, "Correo de Multitec", "Reserva de espacios EPS", and the Claude cancel list. A star reads as "favourite" in a directory with favourites. Use specific icons (mail, calendar-room) and keep the star only for favourites.

**F19. minor. 14 Yo. A grey hexagon peeks above the QR and the card has an empty band.** `.memcard .hexbg2` (right 60, top 90) lands behind the QR top edge; between the name and "Válido hasta" there are about 90 px of nothing. Move the grey hexagon or remove it; tighten the card to the content.

**F20. minor. 13 Minecraft.** (a) The 3-digit "312" touches the ring outline and the ring stroke is thicker than the other rings; (b) the notice starts with "Solo socios." which reads as a rule, not a status ("Tu IP actual no está en la lista" is the message); (c) the list shows the member's own IPs but never the address of the server; (d) a third "DÍAS" with another meaning (access to the allowlist, 365 days); label it "días de acceso".

**F21. minor. 09. Tier rows wrap badly.** Title and description run inline ("Standard Uso diario, más límite que el plan gratuito"), and "/mes" drops under the price. Put the description on its own line and the price in a fixed right column.

**F22. minor. 15 and 16. The first tab says "Cuotas" for the board, "Suscripciones" for everyone.** The reason (five labels at 13 px) is understandable but the same place having two names is confusing for a board member who also uses the member view. Use "Cuotas" for everyone, or move the board view to an entry in Yo and keep four tabs.

**F23. minor. Brand drift.** (a) The hexagon is used for toggle thumb, radio, avatar, tab highlight, badge, bullet, step, icon frame, ring, month strip and the membership card: more than the doc's list ("step numbers, bullets, icons, perk checks"). Keep it for meaning (ring, months, steps, perk checks, logo) and return toggle, radio and avatar to the 5 px radius. (b) The active-tab highlight is the accent at 14 % opacity, a pink tint that is not in the brandbook ramp (research/03 section 2: no hex outside the ramp). Use Gris 2 in light and Gris 4 in dark. (c) Every block is a 14 px bordered card; the doc reserves that radius for the price card and asks for whitespace first. Use 8 px for list-style blocks.

**F24. minor. 11 agenda.** "Apuntarme" implies an RSVP, but the Game Jam sign-up is Eventbrite and other events use Google Forms (research/04 section 3.7). The button must say "Inscribirme (Eventbrite)" for those. The "Taller de Flutter" card uses a 3D printer photo. No "apuntado" state is drawn. The doc filters list includes social events; "Cohetes" is there, "Social" is not.

**F25. minor. 16 and `.tabbar .badge`.** Badge text is 11 px, below the 13 px floor of the type scale.

**F26. minor. 04 and 05. A stepper inside a stepper.** 05 repeats the page stepper "Revisa, Paga, Listo" and the "Qué va a pasar" list, which also has three numbered hexagons, one of them a check. Remove the inner numbers (use plain bullets) so the screen has a single progress line. Also use real typographic quotes or bold for "Abrir Stripe" instead of straight quotes. The same screen mixes two jobs (pay a renewal and change a card); split them or retitle by entry point.

**F27. minor. 02 expired state.** "Caducada: Reactivar" does not say that the account `@multitecua.com` is closed after the paid year and that a returning payer is a readmission (research/04 sections 2.2 and 2.7). Add the consequence line and reuse the 07 flow with "Vuelves como readmisión, sin aprobación de la junta" when `Bajas` allows it. The designer's open question ("Reactivar" vs "Volver a ser socio") is answered by this: "Volver a ser socio".

**F28. minor. 07.** "El dinero vuelve a tu tarjeta de forma automática" omits the Stripe refund time (3 working days in research/04 section 2.2) and the Payment Link fields that n8n needs (DNI, personal email). Add "en unos 3 días laborables" and show the data step, or state that Stripe asks for it.

**F29. minor. 02 pending ring.** The ring center shows "48 h MÁX." while every other ring is in days. Use a dashed ring with the hourglass-free text "Pendiente" and the 48 h in the sentence.

## Features covered vs not

Covered natively: fee status and renewal, payment and card handoff, cancel flows, join, Claude seat manage, request and cancel, events list, services hub and link directory entry, Minecraft access, member card, theme and language, push toggles, board summary. Covered as a link only: Info hub, Cloud, Biblioteca. Not placed: see F14.

## Contrast table (computed from tokens.css)

| Pair | Ratio | Use | Verdict |
|---|---|---|---|
| Rojo `#A30006` on Gris 1 | 7.59 | accent text light | pass |
| Rojo on Blanco | 8.20 | price, card kicker | pass |
| Blanco on Rojo | 8.20 | primary button light | pass |
| Gris 4 on Gris 1 | 7.19 | dim text light | pass |
| Gris 4 on Blanco | 7.77 | dim text on cards | pass |
| Gris 4 on Gris 2 | 6.08 | dim on sunken | pass |
| Gris 3 on Gris 1 | 3.54 | off hexagon, dashed ring | pass for graphics (3:1), fails as text; no text uses it |
| Gris 3 on Gris 2 | 3.00 | idle radio on line | borderline |
| Rojo 1 on Gris 5 | 4.58 | accent text dark, kickers 13 px | pass, thin; keep 500 weight or heavier |
| Rojo 5 on Rojo 1 | 5.20 | primary button dark | pass |
| Gris on Gris 5 | 8.75 | dim text dark | pass |
| Gris 1 on Gris 5 | 15.01 | text dark | pass |
| Gris 3 on Gris 5 | 4.24 | off hexagon dark | pass for graphics |
| **Gris 4 on Gris 5** | **2.09** | **01B light: "DÍAS RESTANTES", ring track** | **fail (F6)** |
| Rojo 1 on Gris 4 | 2.19 | not used in text | n/a |
| Gris 2 on Blanco | 1.28 | ring track, toggle track, card border | decoration only, fine because the state is also written |
| Photo tag Rojo 1 over a photo | varies | 11 | fail on the first card (F7) |

The figures in `DESIGN-DECISIONS.md` (7.6, 8.2, 7.2, 8.8, 4.6, 5.2) match these. It omits the one failing pair. The 4,6:1 caption in 16 matches 4.58.

Colour is not the only signal: every status has a word, rings and meters have numbers, pending uses a dashed outline. Exception: the "today" hexagon in the 12-month strip of 03 (dark, no label), and the bell dot (no count).

## Recommendation: home variants

**Recommend 01A, with the F1 and F13 fixes.** Advice only; Sergio decides.

1. **01A.** The only variant that follows section 0 literally: "the same visual treatment for both" and "one big visual state per subscription". Its cards already are the template of 03 and 08, so choosing it costs the least and keeps the whole set consistent. Two 44 px buttons per card put pay and manage within thumb reach. Its single defect (F1) is a copy and ring-meaning fix: unit labels "días de cuota" and "días al cobro", the Claude countdown drawn as ticks, and the one-line sentence of 01B under each ring.
2. **01B.** Best sentence by far ("Tu cuota está pagada hasta el 24 jun 2027. Se renueva sola ese día por 12,00 €. Puedes cancelar cuando quieras.") and the only one that answers valid, pay and cancel for the fee in one glance. But it makes the fee a hero and Claude a strip, against section 0; the Claude bar fills toward the charge while the fee ring empties; the Claude action is a 13 px text link; and the band has the 2.09:1 failure. Choose it only if Sergio decides the fee is the product and Claude is secondary; then give the Claude card real buttons.
3. **01C.** Clearest labels ("días de socio", "días al cobro") and the twelve-hexagon year is the most original, honest idea in the set (216 days = 7 of 12 months is correct). But the quick tiles exist only for the fee, the Claude card has no action at all, and the lower third is empty. Good for a later "year view" inside 03, not as the home.

## Summary

Verdict: **PASS WITH FIXES**. Findings: **3 blocker, 11 major, 15 minor** (29 in total).

RESULT: VERIFIED

---

# Re-audit (2026-11-28, after the designer's fixes)

Scope: the new "Fixes from AUDIT.md" and "Backend contract" tables in `DESIGN-DECISIONS.md`; new screens 02b, 04b, 06c, 10b, 17, 18, 19; every `-full` render and the changed first-viewport PNGs, viewed as images; HTML and `mockup.css` read. Orchestrator decision accepted: the UI shows the target phase B behaviour (renewal starts at the old expiry through `trial_end`; in-app cancel sets `cancel_at_period_end`). That is judged against the written contract, not against today's backend.

Mechanical checks: long dash `—` in HTML, CSS and DESIGN-DECISIONS.md: 0. First person plural in the HTML: 0. All 48 screen PNGs are 780 px wide; the 24+ first-viewport renders are 780 x 1688; none is blank. Touch sizes in `mockup.css` now 44 px (`.btn.sm`, `.seg a`, avatar 44x48, badge 13 px).

## Status of the 29 findings

| # | Sev. | Status | Evidence |
|---|---|---|---|
| F1 | blocker | FIXED | Fee ring reads "216 DÍAS DE CUOTA", Claude "8 días al cobro" on a tick strip, with a sentence under each, in 01A, 01B, 01C, 03, 08. Two different shapes now mean two different things. |
| F2 | blocker | FIXED (design) | 04 only for the expiring state ("caduca en 18 días y no tiene renovación automática"), new date 8 dic 2027 with "empieza el 8 dic 2026, cuando acaba la actual". 04b for auto-renewing members says "No tienes que hacer nada" and hides prepay. Contract row `POST /v1/membership/renew` has `409 already_auto_renewing`, idempotency and a negative-control test. |
| F3 | blocker | FIXED (design) | One cancel path: 03 "Cancelar cuota", 06, 06b with last button "Cancelar cuota", result screen 06c ("Renovación cancelada", reactivate). Claude: 08, 10, 10b. 05 now says "Cancelar la cuota se hace en la app, no en Stripe". Contract has cancel, resume and `reason` stored without member id. Gap: see N2(a). |
| F4 | major | FIXED | 02 has eight states incl. cobro fallido and confirmando; 02b has six seat states incl. sin plaza (visitor note), solicitada, cobro fallido, se cancela, completo. Invented grace periods: see N2(d), N6. |
| F5 | major | PARTLY | Status hexagon is grey for healthy states and red only for action states (02, 02b, 15, 19). But 01B's band still paints PAGADA with a red hexagon (`.band .statusword::before` uses Rojo 1), and the expiring status in 02 wraps to two lines with the hexagon detached at the far left. |
| F6 | major | FIXED | `.band{--text-dim:var(--gris)}`, `.band .ring .unit{color:var(--gris)}`: "DÍAS DE CUOTA" is Gris on Gris 5, 8.75:1, visible in 01B light. Track Gris 4 on Gris 5 is 2.09 but is decoration next to a labelled number. |
| F7 | major | FIXED | 11: tags TALLER, CHARLA, GAMEJAM sit on a Gris 5 plate, Gris 1 on Gris 5 15:1. |
| F8 | major | FIXED | `.btn.sm`, `.seg a` min-height 44, avatar 44x48; 01B Claude card has two real 44 px buttons; copy and remove buttons in 13 are 44 px. |
| F9 | major | FIXED | 01A "Quedan 23 plazas de 150", 01C "23 plazas libres", 08 and 09 "quedan 23 de 150" with a short bar (what is left), 15 "127 de 150 plazas Claude en uso". |
| F10 | major | FIXED | Home second button is "Pagos"; "Cambiar de plan" only in 08 with "Pierdes la plaza si el programa se llena entre un paso y otro". |
| F11 | major | FIXED | 05 "puede tardar unos minutos"; "Actualizado hace N min" on 01A, 03, 05, 08, 13, 15, 17, 18; 02 "Confirmando" state; 06c "puede tardar unos minutos". |
| F12 | major | FIXED | 09 Premium "Precio por confirmar", ladder titled "Plan Standard"; contract: prices computed server side. Residual: N11. |
| F13 | major | FIXED | Cancel is above the fold in 03 and 08; 01B sentence names the path ("Para cancelar: Gestionar, Cancelar cuota"); Yo has "Salir de Multitec". 01A and 01C do not name it on the card (two taps through Gestionar). |
| F14 | major | PARTLY (now minor) | Added 17 Avisos, 18 offline and error, 19 Mi solicitud, Minecraft server addresses (copy buttons), 2 of 10 addresses with remove, Discord and Drive rows in 12, entries in 14. Honestly listed as not drawn with owner and phase: event and announcement detail, invoices list, directory results, Biblioteca browse, Cloud detail, community widgets, Junta approval detail, sign-in, first run, skeletons, English version. The last four are phase A items in the product plan and should be drawn before the freeze. |
| F15 | minor | FIXED | "cuota" and "plaza", "Cancelar cuota", "Cancelar plaza", "Mantener mi cuota/plaza" everywhere. New drift: N3. |
| F16 | minor | FIXED | 06b: no reason selected, "Sin elegir ninguno también vale. Se guarda sin tu nombre". |
| F17 | minor | FIXED | 12: even gaps between search, doors and Info hub. |
| F18 | minor | FIXED (new nit) | Mail, door and globe icons; star only on Claude. 12 now uses the same book icon for "Novedades en el Drive" as for Biblioteca (N9). |
| F19 | minor | FIXED | 14: grey hexagon gone, card tightened (the QR still overlaps the red decorative hexagon, intended). |
| F20 | minor | PARTLY | Server addresses, remove, "2 de 10", "DÍAS DE ACCESO", notice reworded. The ring is still crowded (3 digits and a two-line caption against a thick stroke) and the address rows wrap their date onto a second line ("2 / sep", "14 / oct"). |
| F21 | minor | FIXED | 09: description on its own line, price column fixed. |
| F22 | minor | FIXED (new issue) | First tab is "Planes" for everyone. See N3. |
| F23 | minor | PARTLY | Toggle thumb square, pink tint gone (Gris 2 and Gris 4 highlight). Avatar and radio are still hexagons; card radius 14 px kept ("open"). |
| F24 | minor | PARTLY | "Inscribirme en Eventbrite" and "Apuntado" added. Photo of a 3D printer still on the Flutter talk; no "Social" filter. "Apuntado" see N8. |
| F25 | minor | FIXED | Badge text 13 px. |
| F26 | minor | FIXED (new nit) | 05 has one list, no repeated stepper, bold instead of quotes. The three items all carry a red check although none is done (N7). 10b still uses straight quotes around "Se cancela el 27 nov". |
| F27 | minor | FIXED | 02: "Cerró el 3 nov. Tu cuenta @multitecua.com se cierra tras el año pagado", button "Volver a ser socio". |
| F28 | minor | FIXED | 07: "en unos 3 días laborables"; "Stripe te pide tu DNI y un correo personal". |
| F29 | minor | FIXED | Pending ring shows "junta"; the 48 h is in the sentence. |

Result: 24 fixed, 5 partly (F5, F14, F20, F23, F24), 0 not fixed. All 3 blockers and 9 of the 11 majors are fixed; the other two majors (F5, F14) are partly fixed and now count as minor.

## New problems introduced or exposed by the fixes

**N1. major. Designer and developer text inside the member UI.**
Evidence: 04b says "Si el backend lo permite en el futuro, aparecerá aquí como botón; hasta entonces no se muestra." (a member must never read the word backend or a roadmap promise); 03 timeline label "hoy (hexágono marcado)" describes the mockup, not the product; 18 shows "Código de error: seat_unavailable".
Fix: delete the 04b sentence (keep "Pagar dos veces no suma días"), label the month strip "hoy" only, show the error code as a short reference such as "Ref. 7K2Q" that support can map, never the key.

**N2. major. The backend contract is not yet complete for what the screens promise.**
(a) The Stripe billing portal must have "Cancel subscription" disabled in its configuration, otherwise 05's "Cancelar la cuota se hace en la app, no en Stripe" is false and a member can cancel without the app, the board or the seat robot knowing. Add a contract line and a check (read the portal configuration with the API and fail if cancellation is enabled).
(b) 02b "Mantener mi plaza" and 10b need `POST /v1/claude/seat/resume`; only the fee has `/resume`.
(c) "Avisarme" on the full programme has no endpoint or topic.
(d) The grace periods drawn in the failed-payment states ("Conservas el acceso hasta el 24 jul" for the fee, "3 días para pagar, la plaza se retira el 27 nov" for the seat) are not documented: research/04 section 2.7 says the retry behaviour of a failed charge is unverified. Add `grace_ends_on` to `GET /v1/membership` and `/v1/claude/seat`, filled from the real Stripe dunning settings, and keep the copy generic until verified ("Actualiza la tarjeta antes del [fecha]").
(e) `feed_age_seconds` on "every response" and "after any write, live Stripe data" are strong promises that need an owner and a test (research/04 R1).
Fix: add (a) to (d) to the contract table; they are one line each.

### Minor

**N3.** "Planes" collides with the Claude word "plan" ("Cambiar de plan", "Plan Standard", "Pedir plaza") and the page title under it still says "TUS SUSCRIPCIONES"; 06c has "Volver a Planes", the product plan and research call the tab Suscripciones. Either title the page "Tus planes" and call the Claude choice "nivel" (Standard, Premium), or return to "Suscripciones" for the 4-tab member bar (it fitted at 13 px; the 5-tab junta bar is the only reason it was shortened).
**N4.** Layout wraps introduced by longer copy: 01A fee sentence breaks as "12,00 / €" with an orphan euro sign; 06c header kicker "CUOTA DE SOCIO" and status "RENOVACIÓN CANCELADA" both wrap onto two lines; 02 "CADUCA EN 18 DÍAS" wraps with the hexagon detached; 02 "Reactivar renovación" fills two lines in its button. Keep a non-breaking space between amount and euro sign and shorten the labels ("Renovación cancelada" status can sit on its own line under the kicker).
**N5.** 01B band still shows a red hexagon for a healthy state (F5 residue). Use `--on-band` grey or a hollow hexagon there too.
**N6.** The invented "today" is no longer consistent. Most screens use 20 Nov 2026; 02 "Cobro fallido" says the charge of 24 jun failed and the access lasts until 24 jul ("30 días"); 02b "Cobro fallido" says "3 días para pagar" and the seat leaves on 27 nov, but the charge is only due on 28 nov; 17 says "Taller de Flutter, mañana 18:00" while the event is 27 nov, seven days away. Pick one date per screen set and recompute.
**N7.** 05: all three "Qué va a pasar" items carry a filled red check mark although nothing has happened yet; it reads as done. Use plain numbers or neutral bullets.
**N8.** 11: "Apuntado" is a solid red button and the idle "Apuntarme" is an outline, so the confirmed state looks more important than the open action and it is unclear whether it can be tapped to undo. Use an outline button with a check and the label "Apuntado, quitar".
**N9.** 12: "Novedades en el Drive" and "Biblioteca" share the same book icon. 13: the three-digit ring is still crowded and the IP list wraps its date.
**N10.** 17 repeats "AVISOS" in the app bar and as the page title; 18 renders the offline buttons at about 50 % opacity (white on pale red, roughly 2.7:1), so "Gestionar cuota" is barely readable while offline; show them disabled with the dim text colour and a caption.
**N11.** 09: Premium can be selected but has no price; define the CTA state (disabled, "Precio por confirmar") so the pinned button is not "Pagar 12,00 €" for a plan that costs something else.
**N12.** 06c shows the action twice: a list row "Cambié de idea: reactivar la renovación" and the pinned button "Reactivar la renovación". Keep the pinned button only.

## Updated scores (0 to 5)

| # | Criterion | Before | After | Reason |
|---|---|---|---|---|
| 1 | Core goal in under 3 s | 3 | 4 | Both subscriptions answer "how long" and "how much" at once; cancel path named on 01B and two taps on all |
| 2 | Truthfulness vs business rules | 2 | 4 | Matches the stated target contract; open: portal cancel off, seat resume, grace periods (N2) |
| 3 | Brand fidelity | 4 | 4 | Neutral grey status, no tint; avatar and radio still hexagons, radius 14 open |
| 4 | Usability and IA | 3 | 4 | 44 px everywhere, inbox, offline, application states; sign-in, first run and English still undrawn |
| 5 | Accessibility | 3 | 4 | No failing text pair left; tag on a plate; offline disabled buttons weak (N10) |
| 6 | Copy | 4 | 4 | Terms unified; dev text in 04b, 03, 18 (N1) and "Planes" (N3) |
| 7 | Visual craft | 3 | 4 | Spacing and overlaps fixed; several new wraps (N4, N9) |

## Recommendation on the home variants (unchanged)

Still **01A**, now with the F1 fix in place: equal cards, a fee ring and a Claude tick strip that cannot be confused, one sentence each, and two 44 px buttons. Borrow one line from 01B: "Para cancelar: Gestionar, Cancelar cuota." under the fee sentence. 01B has improved (real Claude buttons, readable band, names the cancel path) but still demotes Claude against section 0, and its band keeps a red status hexagon. 01C is now acceptable (Claude has a button, labels are clear) and its twelve-hexagon year is better used inside 03.

## Re-audit verdict

**PASS WITH FIXES.** Open items: 0 blocker, 2 major (N1, N2), 15 minor (F5, F14, F20, F23, F24, N3 to N12). Fix N1 and N2 and the set can be handed to Flutter; the minors can be done in the build.

RESULT: VERIFIED

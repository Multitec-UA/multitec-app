# Audit of the Flutter implementation (redesign/app-v2, HEAD 80888d8)

Independent audit, 2026-11-28. Compared with the mockups approved in `mockups/AUDIT.md` (re-audit section). Evidence: all 25 shots and sheets 1 and 5 in `docs/redesign/app-shots/` viewed as images (the shots are web renders at 390 px wide, today's real date, demo data), plus code in `lib/core/ui/components/mt/`, `lib/features/*/presentation`, `lib/features/subscriptions/data/demo`, and `lib/core/l10n/arb/app_es.arb` (517 keys, es and en in parity). Code and shots were not edited, nothing committed.

Limit: there is no shot for 04b (auto-renew), 05 (card and receipts), 06 step 2, 06c (cancelled), seat cancel (10, 10b), programme full, seat requested in detail, offline and error cards (18), Yo/Junta/Minecraft/Avisos in dark. Those were judged from code only and are marked "not seen".

## Verdict: PASS WITH FIXES

The app is a faithful, handsome build of the approved design: same card system, brand red only, grey healthy states, hex stepper, 44 to 48 px targets, light and dark both correct where shown, all seven fee states and all seat states exist in the code. There are 0 blockers. Five majors are mostly truthfulness and fidelity items that are cheap to fix.

## Scores (0 to 5)

| Criterion | Score | Evidence in one line |
|---|---|---|
| Fidelity to mockups | 4 | Planes, Mi cuota, Renovar, Unirse, Pedir plaza, Minecraft, Yo, Junta, Avisos match; 08 lost its timeline, change-plan and independence notice; event photos are placeholders |
| Honouring my findings (N1 to N12 and open minors) | 3 | N1, N8, N10, N11 and part of N9 honoured; N3, N4, N6 not; N2, N5, N7, N12 not seen or not applicable |
| Core goal (valid, pay, cancel in 3 s) | 4 | Fee sentence is clear; Claude card headline "Hoy se cobra hoy" is not (F2) |
| Truthfulness vs rules | 3 | Cancelling seat says "hasta el 28 nov", the rule and the mockup say the 27th (F1) |
| Copy rules | 4 | No long dash, no developer text on screen; one "nuestra" (F12); term drift (F8) |
| States coverage | 4 | Fee: 7 of 7; seat: none, requested, active, paymentFailed, cancelling, cancelled and full in code; several not shot |
| Accessibility and tap targets | 4 | Buttons 48, filters 44, toggle row 48, offline retry 44; wraps and one crowded ring |
| Visual craft and finish | 3 | Status labels wrap, "Apuntado, quitar" wraps, filter chips cut, stand-in event art, fake QR |
| Dark theme and consistency | 4 | Dark Planes, Mi cuota, Agenda, Servicios correct; other tabs consistent by tokens but not shown |

## Findings

Severity: blocker, major, minor.

### Major

**F1. major. Planes (cancelling card), Claude manage and seat cancel. The seat end date is the charge day, not the day before.**
Evidence: `02-planes-caduca-pronto.png` Claude card "Funciona hasta el 28 nov. No habrá más cobros."; `demo_subscriptions_repository.dart` line 171 sets `accessUntil` to `ClaudeSeat.nextCharge(now)`; the string `seatSentCancelling` and `seatCancelKeeps` print that date. The approved mockup 10 and ADR 0037 (research/04 section 2.7): the seat is removed the day before the 28th, so the member keeps it "hasta el 27 nov".
Fix: compute `accessUntil = nextCharge - 1 day` in the domain (`ClaudeSeat`), and make the BFF contract return `ends_on` with the same rule; add a unit test (28 nov charge gives 27 nov).

**F2. major. Planes and Claude manage. The Claude headline reads "Hoy se cobra hoy" and contradicts the line below it.**
Evidence: `01-planes-light.png`, `01-planes-dark.png`, `08-claude-gestionar.png`: huge "Hoy", small "se cobra hoy", then "Cobro de 45,00 € el 28 nov." and a tick strip fully red. The unit string `seatUnitToday` is appended to a word that already says today. The core question for the seat ("when is the next charge") is answered twice, once clumsily.
Fix: on the charge day show one line, "Hoy se cobran 45,00 €", with no strip (or a full strip captioned "cobro hoy"), and drop the second sentence; keep "N días al cobro" and the date line on every other day.

**F3. major. 08 Claude manage lost parts of the approved screen.**
Evidence: `08-claude-gestionar.png` shows only the card, "Cancelar plaza", a Stripe row and one sentence ("La plaza sigue activa hasta el día del cobro. Dos pasos.", which is also a fragment). The mockup had the seat timeline (Solicitada, Pago confirmado, Plaza activa), the capacity bar, "Cambiar de plan" with its risk ("Pierdes la plaza si el programa se llena..."), and the notice "Es independiente de tu cuota". A grep of the ARB finds no independence string. Without "Cambiar de plan" a member has no discoverable way to move between Standard and Premium; without the notice the most common mistake (leaving Multitec and believing Claude stops) is not prevented on this screen.
Fix: restore the three blocks and rewrite the sentence as "Mantienes la plaza hasta el 27 nov. Cancelar son dos pasos, sin salir de la app."

**F4. major. Agenda and event detail. Event photos are a stand-in.**
Evidence: `11-agenda-light.png`, `11-agenda-dark.png`, `11-evento-detalle.png`: every card is a dark plate with a red hexagon watermark. `event_ui.dart` documents it as a stand-in, with `Image.network` only when a URL exists. research/03 section 7 requires real association photographs, and the mockups used them; the tab looks unfinished and repeats the same picture four times.
Fix: bundle the five website photos (`act-*.webp` already exist in the mockups assets) as the fallback per tag (taller, charla, gamejam, cohetes, social) and use the event's own image when the feed has one.

**F5. major. Yo. The member card shows a fake QR.**
Evidence: `14-yo.png` and `lib/core/ui/components/mt/mt_qr_mark.dart` (hand-drawn pattern, not a QR code). The mockup flagged "what the real QR encodes" as open; the implementation presents it as real. A member will try to scan it at an event.
Fix: until the content is decided, hide the QR and show the number only; when decided, render a real code (for example a signed short-lived token) with `qr_flutter`.

### Minor

**F6. minor. Text wraps and clipping (N4 and N8 not honoured).**
Evidence: status label "CADUCA EN 12 / DÍAS" breaks onto two lines with the hexagon detached at far left (`02-planes-caduca-pronto.png`); the kicker "CLAUDE TEAM · STANDARD" wraps in the cancelling and failed seat cards (`02-planes-caduca-pronto.png`, `02-planes-plaza-fallida.png`); "Apuntado, quitar" wraps to two lines inside its button (`11-agenda-*.png`), and the date and meta column wraps beside it; filter chips are cut at the right edge ("Tallere") with no fade or arrow (`11-agenda-*.png`, `17-avisos.png`).
Fix: status label "Caduca en 12 d" or a status on its own line under the kicker; kicker "Claude Team" with "Standard" moved to the sentence; button label "Apuntado" with the remove action in the event detail (or a 56 px wide button); add a right fade on the chip row.

**F7. minor. "Planes" still collides with other words (N3 not honoured).**
Evidence: tab "Planes", page title "TUS SUSCRIPCIONES" (all Planes shots), "Volver a Planes" (`cancelBackToPlans`), "MODALIDAD STANDARD" in the price box of `09-claude-pedir-plaza.png`, and "Tu puesto funciona hasta el {date}" (`subClaudeCancellingUntil`; the rest of the app says plaza).
Fix: one title for the tab and its page ("Planes" and "Tus planes", or "Suscripciones" for both), call Standard and Premium "nivel", and replace "puesto" with "plaza".

**F8. minor. The tabs disagree about the same facts (N6 not honoured).**
Evidence: `17-avisos.png`: "Charla de Flutter pasado mañana a las 18:00" while Agenda has "Taller de Flutter" on 4 dic and "IA aplicada" on 7 dic; "Cobro de Claude próximamente" while Planes says the charge is today; "Pago recibido: cuota anual 1 jul" and "Tu solicitud fue aprobada 3 mar" while Mi cuota lists payments on 12 may 2026 and 2025. Yo says "Aprobada", Planes says nothing about it.
Fix: derive the demo notices from the same fixtures as events, charges and payments, so every date and name appears once.

**F9. minor. Minecraft access ring still crowded (N9 partly honoured).**
Evidence: `13-minecraft.png`: "312" touches the ring stroke and "DÍAS DE ACCESO" fills two lines in a ring about 120 px wide. The date now sits under each address (fixed).
Fix: ring 144 px, number at 26 px, caption "días" with the sentence "de acceso" beside it.

**F10. minor. Cancel step 1 hierarchy and repetition.**
Evidence: `06-cancelar-paso-1.png` and `cancel_fee_screen.dart` (step 0: `FilledButton` "Continuar", `OutlinedButton` "Mantener mi cuota"); the first screen lists the same four items twice ("Conservas" and "Después de esa fecha"), so the unchanged facts (no refund, Claude separate, you can return) start below the fold under "No cambia". Step 2 is correct (Mantener is the filled button). The approved flow made "Mantener" the primary on both steps.
Fix: a single three-row consequence list (keeps until, no more charges, account closes that day), then "No cambia" (no refund, Claude separate, you can come back), and "Mantener mi cuota" as the filled button on step 1.

**F11. minor. Servicios repeats itself and mixes icons.**
Evidence: `12-servicios-*.png`: Discord appears twice (community row and directory), Biblioteca twice (door and directory), Telegram and WhatsApp share one chat icon, directory rows carry both an arrow and a star (the audit asked for an external-link glyph for outside links and a star only for favourites). "Buscar entre 13 enlaces" is honest but the mockup promised the 150-link directory (phase C).
Fix: show community rows only in the community block and exclude them from the directory list, use distinct brand icons, one trailing glyph plus the star only on long press or in an overflow.

**F12. minor. First person plural in copy.**
Evidence: `app_es.arb` line 131 `privacyPolicyPrefix`: "Al continuar aceptas nuestra " (the rule bans "nuestro" and the plural voice; the mockups were clean). Long dash: 0 in es and en ARB and in `lib`.
Fix: "Al continuar aceptas la política de privacidad" with the link on "política de privacidad".

**F13. minor. Leftovers that look unfinished.**
Evidence: `tab_placeholder_screen.dart` carries "Aquí vivirá lo que necesitas de Multitec" (not routed, dead code, but shipped); `not_found_screen.dart` has a hard-coded Spanish title outside l10n; "Actualizado ahora" is printed on Unirse, Renovar, Mi solicitud and the payments screen, where there is no feed and the visitor has no data (`07-unirse.png`, `04-renovar.png`, `19-mi-solicitud.png`).
Fix: delete the placeholder screen and its keys, move the 404 text to the ARB, show `MtUpdatedAt` only on screens that read the feed.

**F14. minor. Programme full and application outcomes are thinner than the mockups.**
Evidence: `subscription_cards.dart` line 259 builds the full state with `act(l10n.seatActFull, null)`, which is a disabled button "Programa completo"; the mockup had "Avisarme" and a sentence. `19-mi-solicitud.png` shows only the pending timeline; the approved screen also had Rechazada and Reembolsada outcomes and "Quedan unas 36 h". The ARB has no keys for rejected or refunded.
Fix: add `Avisarme` (with the topic in the contract) and the two outcome states, with the time left in the pending one.

**F15. minor. Failed-payment fee ring shows an unexplained "30 días de cuota".**
Evidence: `02-planes-cobro-fallido.png`: the ring says 30 while the sentence says the last charge failed. A member cannot tell whether 30 is a grace period or what is left of the year (the mockup had the same number but with a grace date, which the app rightly dropped).
Fix: in `paymentFailed` show the paid-until date line ("Pagada hasta el 12 may 2027") and hide the ring number, or label it "días de cuota pagada".

**F16. minor. Open design minors and test evidence.**
Evidence: avatar is still a hexagon with a letter (F23 open); card radius 14 px on every block (open); no shots for 11 screens or states listed under Limit, and only four screens in dark (the code uses the same tokens, so low risk).
Fix: add the missing shots, each state in light and dark, to `app-shots` and to the QA sheet; decide the radius and avatar shape.

**F17. minor. Demo scenario switch.**
Evidence: `scaffold_with_nested_navigation.dart` line 95 wires `showDemoScenarioSheet` on every avatar long press. The sheet is inert unless `DemoScenarioStore` is registered (demo mode only, `service_locator.dart`), so no developer text reaches a real build. Keep it that way.
Fix: guard the long press itself with `Environment.demoMode`, so the gesture is not even wired in release.

## Status of my earlier findings in the real app

| Finding | Status | Evidence |
|---|---|---|
| N1 developer text in the UI | Honoured | No "backend", no error key, no "hexágono marcado" on any shot or in the ARB; only the demo sheet (F17) |
| N2 contract gaps | Partly | `ResumeClaudeSeatUseCase` and cubit exist; "Avisarme" is a disabled button (F14); grace periods are no longer invented |
| N3 "Planes" naming | Not honoured | F7 |
| N4 wraps | Not honoured | F6 |
| N5 red status hexagon in the band | Not applicable (variant 01A built) | Status hexagon is grey for healthy states on every shot |
| N6 inconsistent dates | Not honoured | F8 (the Claude-card dates themselves are now consistent with today) |
| N7 check marks on pending steps in 05 | Not seen | No shot of 05 |
| N8 "Apuntado" prominence | Honoured, new wrap | Outline button with check; wraps (F6) |
| N9 icons and ring | Partly | Drive uses a folder icon; ring still crowded (F9) |
| N10 duplicate title and offline buttons | Honoured / not seen | Avisos has one title; offline not shot |
| N11 Premium unpriced | Honoured | "PRÓXIMAMENTE", CTA pays Standard only (`09`) |
| N12 duplicate reactivate action | Not seen | No shot of 06c |
| F24 agenda | Partly | "Social" filter and "Apuntado" added; photos are stand-ins (F4) |
| F14 missing features | Mostly | Event detail, Avisos, Mi solicitud, Minecraft addresses, community and Drive rows exist; sign-in, skeletons, English not shot |

## Checks run

| Check | Result |
|---|---|
| Long dash in `app_es.arb`, `app_en.arb`, `lib/**/*.dart` | 0 |
| First person plural in `app_es.arb` | 1 (`nuestra`, F12) |
| Developer or placeholder text reaching a screen | none on shots; dead placeholder screen (F13) |
| ARB key parity es and en | 517 / 517, none missing |
| Fee states in code | active, expiring, expired, pendingApproval, noAutoRenew, paymentFailed, notMember (all seven) |
| Seat states in code | none, requested, active, paymentFailed, cancelling, cancelled, plus `capacity.isFull` |
| Tap targets in code | buttons min 48 (`subscription_card`, `event_actions`, Junta 88x48), filters 44, offline retry 44, toggle hit area 64x48, tab bar 68 |
| Colour outside the brand ramp | none found (grey only in an error widget background in `bootstrap.dart`) |

## Summary

Verdict: **PASS WITH FIXES**. Findings: **0 blocker, 5 major, 12 minor** (17 in total). Fix F1 (the seat end date), F2, F3, F4 and F5 and this is ready for the next round of QA.

RESULT: VERIFIED

# Multitec app: desktop layout system (DK1)

Brief: `~/.local/state/multitec-app/briefs/DK1-desktop-audit.md`. Audit this design answers:
`~/.local/state/multitec-app/audits/DK1-desktop-audit.md` (findings are cited below as **DK1-n**;
screenshots in `audits/shots-DK1/`). Sergio, 2026-11-29, on the computer version: things are not
centred, not squared, the spaces are not measured, things are far too wide, nothing is well distributed.

This file changes only **layout** from 1024 px up. Colours, type, components and copy stay as
in `../mockups-v2/DESIGN-V2.md` and `../mockups/DESIGN-DECISIONS.md`. Phone (<600) and tablet
(600 to 1023, the 600 px column of `MtWideFrame`) do not change.

## Files

| # | Mockup | What it shows |
|---|---|---|
| 00 | `00-rejilla.html` | The grid drawn on Planes: rail 248, padding 48, 12 columns, gutter 24, max 1128, centred |
| 01 | `01-planes.html` | Planes as a 2-column dashboard: "Tus planes" left, cobros / evento / aviso right, tops aligned |
| 02 | `02-servicios.html` | Servicios: head with search, chips, "Tus suscripciones" row (Claude 8 + Cuota 4), groups in 3 columns (2 below 1440) |
| 03 | `03-agenda.html` | Agenda: list (5 columns) + detail (7 columns, sticky); photo 16:9 |
| 04 | `04-yo.html` | Yo: settings layout, member card left (sticky), settings right; segmented controls with their own width |
| 05 | `05-junta.html` | Junta: three figures, then approvals and service status left, links right |
| 06 | `06-cuota.html` | A detail screen inside the shell: rail kept, breadcrumb, reading column 744, inline actions |
| 07 | `07-claude-elegir.html` | Claude, choose: tiers left, sticky "Qué pagas" summary with the pay button right |
| 08 | `08-dialogo-foto.html` | The photo sheet as a centred dialog (480) |
| 09 | `09-dialogo-cancelar.html` | A confirmation as a centred dialog, actions right-aligned |

Renders in `png/`: `<name>-<theme>-<width>.png` at 1280x800 and 1920x1080 (@1x), plus
`-full.png` at the real content height when it is taller. Any HTML takes `?theme=dark` and `?full`.
Rebuild: `python3 _build/gen.py && sh _build/render.sh`. CSS: `desktop.css` on top of
`../mockups/tokens.css` and `../mockups-v2/v2.css`; the generator reuses the v2 pieces
(`../mockups-v2/_build/gen.py`), so every card is the phone card and only the layout around it changes.

## 1. Breakpoints

| Name | Window width | Navigation | Side padding | Page title | Notes |
|---|---|---|---|---|---|
| phone | < 600 | bottom bar | 16 | 26 | unchanged |
| tablet | 600 to 1023 | bottom bar | 16 in a 600 column | 26 | unchanged (`MtWideFrame`) |
| **desktop S** | 1024 to 1279 | rail 248 | **32** | **26** | content area 776, column 712 |
| **desktop M** | 1280 to 1599 | rail 248 | **48** | **34** | column 936 (1280) to 1256 capped at 1128 |
| **desktop L** | >= 1600 | rail 248 | **48** | **34** | column fixed 1128, centred |

One helper decides it everywhere (today four screens each read `MediaQuery` and compare with
1024 and 1280 on their own, DK1-2):

```dart
// lib/core/ui/layout/mt_breakpoints.dart
enum MtSize { phone, tablet, desktopS, desktopM, desktopL }

extension MtSizeX on BuildContext {
  MtSize get mtSize {
    final w = MediaQuery.sizeOf(this).width;
    if (w < 600) return MtSize.phone;
    if (w < 1024) return MtSize.tablet;
    if (w < 1280) return MtSize.desktopS;
    if (w < 1600) return MtSize.desktopM;
    return MtSize.desktopL;
  }
  bool get isDesktop => MediaQuery.sizeOf(this).width >= 1024;
}
```

`mtRailBreakpoint` (1024) and `MtWideFrame.desktop` stay as the one source of the 1024 number;
`mt_breakpoints.dart` imports them.

## 2. Grid and widths

| Token (`MtLayout`) | Value | Why |
|---|---|---|
| `railWidth` | 248 | unchanged (DESIGN-V2) |
| `gutter` | 24 | column gap and row gap of every desktop grid |
| `columns` | 12 | |
| `maxContent` | **1128** | 12 x 72 + 11 x 24. Wide enough for the 3-column Servicios at 360 per column, narrow enough that no card or row is longer than 648 (7 columns) |
| `readingWidth` | **744** | 8 columns. Every detail screen and form; a 16 px line in it holds at most 90 characters, body paragraphs get `maxWidth: 640` (68 ch) |
| `padS` / `padM` | 32 / 48 | side padding of the scroll area |
| `topS` / `topM` | 32 / 40 | space above the page head |
| `bottom` | 64 | space under the last block |

Column width = (column width - 11 x 24) / 12. Spans used: 4, 5, 6, 7, 8, 12. Splits:

| Split | From 1440 | 1024 to 1439 | Used by |
|---|---|---|---|
| main / side | 7 / 5 | 6 / 6 | Planes, Junta |
| side / main | 4 / 8 | 5 / 7 (S: one column) | Yo |
| list / detail | 5 / 7 | 5 / 7 | Agenda |
| tiers / summary | 7 / 5 | 7 / 5 (tiers stacked below 1440) | Claude choose, add |
| groups | 3 x 4 | 2 x 6 | Servicios |

**The column is centred in the area right of the rail** (DK1-1). Today every tab does
`Align(alignment: Alignment.topLeft, child: ConstrainedBox(maxWidth: 1040))`, so at 1920 the
right gap is 632 px against a left gap of 48; at 2560 it is 1272 against 48.

## 3. The shell (`ScaffoldWithNestedNavigation`, desktop branch)

```
Row(
  MtSideRail(width 248),                 // unchanged, plus hover + focus states (§9)
  Expanded(child: navigationShell),      // every desktop page builds its own MtDesktopPage
)
```

**New widget `MtDesktopPage`** (`lib/core/ui/layout/mt_desktop_page.dart`), the only way a desktop
page lays itself out:

```dart
class MtDesktopPage extends StatelessWidget {
  const MtDesktopPage({required this.head, required this.body,
    this.width = MtPageWidth.content, this.onRefresh, this.footer, super.key});
  final Widget head;              // MtPageHead
  final Widget body;              // usually an MtGrid
  final MtPageWidth width;        // content (1128) | reading (744)
  final Future<void> Function()? onRefresh;
  final Widget? footer;           // UpdatedAt
  @override
  Widget build(BuildContext context) {
    final s = context.mtSize;
    final pad = s == MtSize.desktopS ? 32.0 : 48.0;
    final top = s == MtSize.desktopS ? 32.0 : 40.0;
    final max = width == MtPageWidth.reading ? 744.0 : 1128.0;
    return Scrollbar(
      child: CustomScrollView(               // ONE scroll area, full width of the content area
        primary: true,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(pad, top, pad, 64),
            sliver: SliverToBoxAdapter(
              child: Center(                   // centred, not Align.topLeft
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: max),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [head, const SizedBox(height: 32), body,
                      if (footer != null) ...[const SizedBox(height: 32), footer!]]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

Rules it enforces:

- The scroll view is the full content area, the constraint is **inside** it (DK1-6: in Yo the
  `ConstrainedBox` wraps the `ListView`, so the wheel does nothing over the right 900 px at 1920
  and the scrollbar sits in the middle of the window).
- `RefreshIndicator` only on touch (`onRefresh` is ignored on desktop; desktop refreshes on focus
  or with the "Actualizado" link).
- No `Transform.translate` to line things up (Planes uses `Offset(0, -32)` today, DK1-4): columns
  line up because every column starts with an `MtSectionTitle` (§5).

**Detail screens keep the rail** (DK1-3). Today `/fee`, `/fee/renew`, `/fee/payments`,
`/fee/cancel`, `/seat`, `/seat/request`, `/minecraft`, `/notifications`, `/join`, `/application`,
`/event/:id` and `/notice` use `parentNavigatorKey: _rootNavigatorKey`, so on a computer they
cover the whole window: the rail goes, the back arrow sits at x 28 and the content is centred on
the window (x 168 to 856 at 1024) while the tabs start at 296. Fix in `app_router.dart`:

| Route | Move under branch | Rail item lit |
|---|---|---|
| `/fee`, `/fee/renew`, `/fee/payments`, `/fee/cancel`, `/join`, `/application`, `/seat`, `/seat/request`, `/seat/cancel` | Planes (0) | Planes |
| `/event/:id` | Agenda (1) | Agenda |
| `/minecraft` | Servicios (2) | Servicios |
| `/notifications`, `/notice` | new branch 5 "Avisos" (desktop rail item that already exists) | Avisos |

A route's navigator is fixed when the router is built, so one router serves both sizes: the
routes move under their branches for every size, and on phone the shell hides the bottom bar while
the branch shows a pushed route (`GoRouterState.of(context).matchedLocation` is deeper than the
branch root -> `bottomNavigationBar: null`). The phone keeps today's look (full-screen detail with
a back arrow); the desktop keeps the rail.

On desktop a detail page uses `MtDesktopPage(width: MtPageWidth.reading)` with an `MtPageHead`
that carries a breadcrumb instead of the app bar (`MtScreen` and `SubscriptionsScaffold` switch
on `context.isDesktop`; their phone branch is unchanged).

## 4. Page head (`MtPageHead`, every desktop page)

| Part | Spec |
|---|---|
| Box | `Row(crossAxisAlignment: end)`: left `Expanded` title block, right optional `actions` (search, chips, buttons); min height 72 |
| Breadcrumb (detail only) | 32 tall, 13 / 500 `textDim`, back arrow 16, parent names tappable, current 700 `text`; separator "/" `stateOff`; 8 below |
| Kicker (optional) | 13 / 700 uppercase +0.14em `accent`, 4 below |
| Title | **34** / 700 uppercase +0.02em, height 1.15 (S: 26) |
| Lede | **16** `textDim` (today 13), 8 above |
| Below the head | 32 |

Every tab gets one, with the same top (40) and the same height, so switching tabs does not move
the title (DK1-5: today Planes title at y 48, Agenda 28, Servicios 48, Junta kicker at 14 and title
48, Yo has no title and starts with the card at 24).

| Tab | Title | Lede | Actions slot |
|---|---|---|---|
| Planes | PLANES | Lo que pagas en Multitec y cuándo. | none |
| Agenda | AGENDA | Eventos, talleres y quedadas de Multitec. | `MtChips` (category filter) |
| Servicios | SERVICIOS | Todo lo que tienes por ser socio, en un sitio. | `MtSearchField` 360 x 48 |
| Yo | YO | Tu carné, tus avisos y tu cuenta. | none |
| Junta | kicker JUNTA, title CÓMO VA LA ASOCIACIÓN | none | none |

New l10n keys: `agendaLede`, `yoLede` (es/en).

## 5. Sections, cards, rhythm

- Spacing only from 4 / 8 / 12 / 16 / 24 / 32 / 48 / 64 (DK1-9: Junta rows use 10 and 14,
  `MtScreen` 8 top).
- Every grid column starts with an `MtSectionTitle(first: true)` (top margin 0), so tops line up
  without offsets. Sections inside a column: 32 above, 12 below (as v2).
- Cards in one grid row share the row height (`IntrinsicHeight` + `CrossAxisAlignment.stretch`,
  only for rows of 2 or 3 cards whose content is bounded: Servicios subscriptions row, Junta figures).
- `UpdatedAt` centred on the **column**, 32 above, 13 `textDim`.

## 6. Buttons on desktop (DK1-7)

- **No full-width button from 1024 px.** `MtBtn(expand: true)` becomes intrinsic when
  `context.isDesktop`: min width 160, padding 0 24, max width 360. One line in `MtBtn.build`:
  `final expand = this.expand && !context.isDesktop;`
- Button rows: `Wrap(spacing: 8, runSpacing: 8)`, aligned start inside cards; in dialogs and in
  the action row of a form, aligned **end**, primary last (rightmost).
- No pinned bottom action bar on desktop (`MtScreen.bottom`, `SubscriptionsScaffold.bottom`):
  render it as `MtActionRow` at the end of the content: top hairline `line`, 16 above, note left
  (`Expanded`), buttons right. Exception: the checkout summary (Claude choose / add), where the
  pay button sits in the sticky summary card and fills that card (it is the card's only action).

## 7. Screens

### Planes (01) - 2-column dashboard

| | From 1440 | 1024 to 1439 |
|---|---|---|
| Left (main) | span 7 (648 at 1128) | span 6 |
| Right (side) | span 5 (456) | span 6 |

Left: `MtSectionTitle("Tus planes", first)`, alarm (if any), `FeeSubscriptionCard`, 24,
`ClaudeBand`. Right: `MtSectionTitle("Próximos cobros", first)` + charges group, "Próximo evento",
"Último aviso". Charges stay on the right at every desktop width (today they jump under the band
below 1280). Fee card: ring 112, button "Gestionar cuota" `line`, intrinsic, start. Band buttons
intrinsic. New key `plYourPlans` ("Tus planes" / "Your plans").

Widget change in `planes_screen.dart`: replace the desktop `ListView` + `Align.topLeft` +
`ConstrainedBox(1040)` + `Row(Expanded 135 / 100)` + `Transform.translate(0,-32)` with
`MtDesktopPage(head: MtPageHead(...), body: MtGrid(spans: wide ? [7,5] : [6,6], children: [left, right]))`.

### Servicios (02)

1. Head: title + lede left, `MtSearchField` 360 x 48 right, bottom-aligned with the lede.
2. `MtChips` with counts (Todo 13, Multitec 4, Google 5, Comunidad 2, Junta 2 for the board), 16
   under the head (today chips are hidden on desktop and the filter is lost).
3. "Tus suscripciones": one row, `ClaudeBand` (wide variant, seats in two columns) span 8 +
   fee card span 4 (kicker, status word, "Pagada hasta…", button `line` at the bottom), same height.
4. Groups: `MtGrid` of columns, **3 from 1440, 2 below**, order Multitec | Google | Comunidad +
   Junta (3 columns) or Multitec + Comunidad | Google + Junta (2 columns), so column heights differ
   by at most one row. Group header 13 / 700 with the count right (as v2), rows min 64, one line of
   subtitle (`maxLines: 1, overflow: ellipsis`, full text in the tooltip) (DK1-12: today
   subtitles wrap to 2 lines in 296 px columns and rows grow to 72 to 80).

### Agenda (03) - list + detail

| Pane | Span | Content |
|---|---|---|
| List | 5 | "Próximos" group of `EventRow`s (date box 48, title 16 / 700, when · place 13, category tag right; min 72; selected row: 2 px `accent` ring, radius 8), then "Ya pasaron" (muted) |
| Detail | 7, sticky: it stays in view while the list scrolls (in Flutter, two scroll views side by side inside the page, so it needs no sliver tricks) | `EventDetailPanel`: photo `AspectRatio(16/9)`, max height 360, kicker category, title 26 / 700, 2 x 2 facts (Cuándo, Dónde, Precio, Apuntados) between hairlines, description `maxWidth 640`, buttons "Me apunto" (filled) + "Ver en multitecua.com" (`line`, open-in-new), intrinsic |

Selection lives in the URL (`/agenda?e=<id>`), first upcoming event selected by default; `/event/:id`
still opens the full detail page (inside the shell, reading width). Filter: `MtChips` in the head
(the v2 chip; Agenda still uses the older `MtFilterBar` with a red filled "Todo", DK1-13).
Widget change: new `EventRow` and `EventDetailPanel` (reuse `EventRsvpButton`, `eventCardWhen`);
`EventCard` (148 px banner) stays for phone only (DK1-8: at 1920 the banner is 1640 x 148, 11:1).

### Yo (04) - settings layout

| | From 1440 | 1280 to 1439 | 1024 to 1279 |
|---|---|---|---|
| Member card | span 4, sticky | span 5, sticky | one column, card on top |
| Settings | span 8 | span 7 | reading width 744 |

Settings column: "Avisos" (switch rows), "Apariencia e idioma" (two `MtSettingRow`s with the
control on the right: `MtSegmented` theme **360** wide, language **240** wide; today both stretch
to 616 and 680, DK1-14), "Tu cuenta" rows, "Salir de Multitec" as a danger zone card (text left,
`MtBtn.danger` right, intrinsic).

### Junta (05)

Head with kicker. Three figure cards (span 4 each, Martian Mono 34, label 13, the Claude one with a
bar of used / 150). Then split 7 / 5: left "Altas por aprobar" (empty state with icon, or one row
per request with "Revisar" right, the review in a dialog) and "Servicios de la asociación" (status
word right of the name **inside a card of the column width**, so name and status are 600 apart at
most, not 1000 as today, DK1-10); right "Enlaces de la junta".

### Detail screens (06, 07)

Reading width 744 with breadcrumb head: Mi cuota (06: fee card, then "Tarjeta y recibos" | "Pagos"
as 6 / 6 inside the 8 columns, then a danger zone "Cancelar la renovación"), Renovar, Pagos,
Cancelar cuota (stepper centred on the 744 column, actions in an `MtActionRow`: "Continuar" line
left of "Mantener mi cuota" filled, both intrinsic), Claude manage (account cards 2 per row when
there are 2), Minecraft, Avisos, Evento, Solicitud, Unirse.
**Claude choose / add (07)** use the full 1128 column: tiers left span 7 (side by side from 1440,
stacked below), "Qué pagas" summary card right span 5, sticky at top 40, the pay button inside it.

## 8. Dialogs instead of bottom sheets (08, 09; DK1-11)

From 1024 px every `showModalBottomSheet` becomes a centred dialog. One helper:

```dart
Future<T?> showMtSheet<T>(BuildContext context, {required WidgetBuilder builder,
    String? title, double width = 480}) {
  if (!context.isDesktop) {
    return showModalBottomSheet<T>(context: context, showDragHandle: true, builder: builder);
  }
  return showDialog<T>(
    context: context,
    barrierColor: MtPalette.gris5.withValues(alpha: .62),
    builder: (ctx) => Dialog(
      // centred on the content area right of the rail, like the page column
      insetPadding: const EdgeInsets.fromLTRB(248 + 32, 32, 32, 32),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width, maxHeight: MediaQuery.sizeOf(ctx).height - 96),
        child: Padding(padding: const EdgeInsets.all(24), child: builder(ctx)),
      ),
    ),
  );
}
```

| Today | Change |
|---|---|
| `photo_sheet.dart` `showModalBottomSheet` | `showMtSheet(width: 480)`; buttons "Cerrar" (line) + "Cambiar foto en Google" (filled, open-in-new) in a right-aligned row; close X 44 top right |
| `junta_screen.dart:175` review sheet | `showMtSheet(width: 560)` |
| `services_screen.dart:464` Cloud apps sheet | `showMtSheet(width: 560)` |
| `demo_scenario_sheet.dart` | `showMtSheet` (demo only) |
| `AlertDialog`s (`claude_manage_screen.dart:67`, `confirmation_dialog.dart`, `info_dialog.dart`) | `constraints: BoxConstraints(maxWidth: 480)`, `actionsAlignment: MainAxisAlignment.end`, `actionsPadding: EdgeInsets.fromLTRB(24, 0, 24, 24)`, buttons `MtBtn` intrinsic (cancel `line`, destructive `danger`) |

Dialog: radius 14, border 1 `line`, fill `inkRaised`, padding 24, title 20 / 700, body 16 `textDim`,
24 above the actions, Esc and the scrim close it, focus goes to the first action and returns to the
opener. Snack bars on desktop: `SnackBarBehavior.floating` with `width: 480`, centred on the content area.

## 9. Hover, focus, cursor (DK1-15)

| Element | Hover | Focus (keyboard) |
|---|---|---|
| `MtListRow`, `EventRow`, rail item | fill light Gris 1 on a Blanco card / dark Gris 4 at 40 %; the fill spans the card edge to edge (the row's `InkWell` gets `customBorder` and the group's 16 padding moves inside the row) | 2 px `accent` outline, offset 2, radius = the element's |
| `MtBtn` filled / line / danger | filled `accentHover`; line fill `inkSunken` + border `stateOff`; danger fill `warn` 8 % | same 2 px outline |
| Chips, segmented options | border `stateOff` | 2 px outline |

Theme: `hoverColor` and `focusColor` set from these tokens in `buildMtTheme`; `FocusTraversalGroup`
per page so Tab goes rail -> head actions -> content in reading order. Clickable rows already get
`SystemMouseCursors.click` from `InkWell`.

## 10. Images

- Event photo: `AspectRatio(16 / 9)`, `BoxFit.cover`, max height 360 in the detail pane; 104 x
  full height in the compact card (Planes). Never a fixed 148 px banner on desktop.
- Placeholder while loading: `inkSunken` box of the same size (DK1-16: at 1920 the Planes event
  photo slot is empty while it loads, no box).
- Member photo: unchanged (hexagon 40 / 64).

## 11. Typography on large screens

| Role | Phone | Desktop S | Desktop M / L |
|---|---|---|---|
| Page title | 26 | 26 | **34** |
| Lede | 13 | 16 | 16 |
| Section title | 13 / 700 +0.1em | same | same |
| Body | 16 | 16 | 16, paragraphs max 640 (68 ch) |
| Detail title (Agenda pane, Claude choose) | 26 | 26 | 26 |

No other size changes: the 13 / 16 / 20 / 26 / 34 scale stays.

## 12. Order of work (one PR each, all behind `context.isDesktop`)

1. `MtLayout`, `mt_breakpoints.dart`, `MtDesktopPage`, `MtPageHead`, `MtGrid`; `MtBtn` intrinsic on desktop.
2. Router: detail routes under their branches (rail kept), breadcrumb heads in `MtScreen` / `SubscriptionsScaffold`.
3. Planes, Servicios, Yo, Junta on `MtDesktopPage`.
4. Agenda list + detail.
5. `showMtSheet` + dialog constraints; hover / focus theme.
6. Golden tests at 1024, 1280, 1440, 1920 for the four tabs (light, dark) so the column stays centred.

Checks for each PR (measured on the build, as in the audit): content column centred (left gap =
right gap +- 1 px) at 1280, 1440, 1920, 2560; no button wider than 360; no paragraph over 75
characters per line; page title at the same y on every tab; wheel scrolls anywhere right of the rail.

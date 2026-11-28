# 03 Design language for Multitec app v2

Research date 2026-11-28. Read-only on every source repo. Screenshots in `shots/`.

## 1. Which source is "the Stripe web with cool designs"

Candidates checked:

| Candidate | What it is | Verdict |
|---|---|---|
| `origin/stripe-inscription` (MultiWeb, last commit 2026-01-02, merged as PR #38) | Old Bootstrap 3 + jQuery site, a plain `inscripcion.html` with price tag, "approval box" with left border, Font Awesome from a CDN. | Not it. Functionally the first Stripe page, visually the 2016 template. Superseded. |
| `multiweb` `main` `src/inscripcion.html` (redesign of 2026-09-05, assets v22) | Price card (12 EUR / year), "Suscribirse" + "Gestionar mi suscripción" (Stripe portal), board-approval box, 11 perks with hex checks, 3-step hexagon stepper, red CTA band. | **This is the Stripe membership design.** |
| `claude-seats` (claude.multitecua.com) | Stripe subscriptions for Claude seats. Template + CSS in `app/static/page-index.css`: photo hero with scrim, price ladder (struck price, discount, pay today), hexagon-numbered steps, two plan cards, doors, notices. | Strongest "sales" design, built to look like the official site. |
| `formulario-inscripcion` (GitHub, 2024) | Flask form, one `style.css`, logo + favicon only. | Pre-Stripe, ignore. |
| `multiweb-nuxt` | Tailwind/Nuxt experiment. | Not used for the redesign (not studied further). |
| `mt-info` | Hub; gives the light/dark switch (`tema.css`/`tema.js`). | Reuse the theme logic, not the look. |

**Answer: the Stripe design is the multiweb 2026-09 `inscripcion.html` (membership via Stripe) together with the `claude-seats` sales page (Stripe seats).** Both share one language, defined by `docs/design/brand-multitec.css` plus `tokens.css`. The app should follow that language. The changelog confirms the flow: Payment Link `buy.stripe.com/...`, renewal via n8n `/webhook/renovar`, portal at `billing.stripe.com/p/login/...`, board approval up to 48 h, automatic refund if rejected (CHANGELOG 2026-09-26, 2026-09-29).

Caveat on screenshots: `claude-seats/rendered/*.html` is a stale August render (no hero photo, Martian Mono not wired). The live template is newer (see `page-index.css`). Use the CSS, not the shot, as the truth. The multiweb site is light only (no dark variant); the dark scheme comes from `brand-multitec.css` and the mt-info `tema.css`.

Shots:
- `shots/multiweb-inscripcion-light-mobile.png`, `shots/multiweb-inscripcion-light-desktop.png`
- `shots/multiweb-home-light-desktop.png`, `shots/multiweb-home-light-mobile.png`
- `shots/claude-seats-index-light-mobile.png` (stale render)

## 2. Palette

Source of truth: Multitec brandbook p.20, copied verbatim in `brand-multitec.css`. Rule from the design docs: no hex outside the brandbook; no `#000`/`#fff` as page ground; Multitec has one accent (red), so colour is never the only status signal.

Brand ramps:

| Token | Hex |
|---|---|
| Rojo (primary) | `#A30006` |
| Rojo 1 | `#FF3A41` |
| Rojo 2 | `#FF0009` |
| Rojo 3 | `#DB0008` |
| Rojo 4 | `#630004` |
| Rojo 5 | `#330002` |
| Gris | `#BCBFBE` |
| Gris 1 | `#F6F6F6` |
| Gris 2 | `#DEE5E5` |
| Gris 3 | `#7C8484` |
| Gris 4 | `#505353` |
| Gris 5 | `#1E2121` |
| Blanco | `#FFFFFF` |

Semantic mapping:

| Role | Light | Dark |
|---|---|---|
| background (`ink`) | Gris 1 `#F6F6F6` | Gris 5 `#1E2121` |
| surface raised (`ink-raised`) | Blanco `#FFFFFF` | `#1E2121` (same, separated by line) |
| surface sunken | Gris 2 `#DEE5E5` | `#1E2121` |
| line | Gris 2 `#DEE5E5` | Gris 4 `#505353` |
| text | Gris 5 `#1E2121` | Gris 1 `#F6F6F6` |
| text-dim | Gris 4 `#505353` (7.4:1) | Gris `#BCBFBE` (9.1:1) |
| accent / primary | Rojo `#A30006` (8.6:1) | Rojo 1 `#FF3A41` (5.4:1) |
| on-accent | Blanco | Rojo 5 `#330002` (6.4:1) |
| hover on accent | Rojo 4 `#630004` | Rojo 3 `#DB0008` (proposal, not on site; site has no dark hover) |
| warn / danger text | Rojo | Rojo 1 |
| ok text | text colour (no green) | text colour |
| state off | Gris 3 | Gris 3 |
| dark band (events wheel, footer) | Gris 5 `#1E2121`, accent Rojo 1 | same |

Only non-brand colours in the sources: the board dots in claude-seats (`#7B4FD1` Premium, `#1F9D5B` Standard). Treat as an exception, avoid in the app unless the board view needs it.

Note: the current app `AppColors` already uses the brand ramp (primary `#A30006`, `#FF3A41`...) but `textPrimary #212121` is off-brand (should be `#1E2121`), and it has success/warning/info colours the brand does not define.

## 3. Typography

- Family: **Ubuntu** (brandbook p.22), weights 400 body, 500 UI (buttons, nav), 700 headings. Self-hosted woff2. Files: `/home/quantumpc/code/mt-info/site/static/fonts/Ubuntu-{400,500,700}.woff2` (also in claude-seats). Flutter needs TTF/OTF, so take Ubuntu from Google Fonts / `google_fonts` package, or convert; bundle it (privacy: no runtime CDN, same rule as the web).
- Mono: Martian Mono (`MartianMono.woff2`, 300-700) for data only: prices in the seat page, IDs, codes. Optional in the app; use for amounts and member numbers.
- Headings: uppercase, letter-spacing about 0.02em (h1) to 0.08em (small section titles), line-height 1.15. Kicker: 13px, weight 500/700, uppercase, letter-spacing 0.14-0.18em, red.
- Body: 16px, line-height 1.55, max measure 68ch.
- Scale (1.25 ratio, nothing functional under 13): 13 / 16 / 20 / 26 / 34 / 44; hero clamp 34 to 56.

| Web role | px | Flutter TextTheme slot |
|---|---|---|
| t-hero | 34-56 | displayLarge (w700, upper) |
| t-2xl | 44 | displayMedium (prices) |
| t-xl | 34 | headlineLarge (w700, upper) |
| t-lg | 26 | headlineMedium |
| t-md | 20 | titleLarge (w700) / lede |
| t-base | 16 | bodyLarge / labelLarge (w500) |
| t-sm | 13 | bodySmall / labelSmall (kicker: w500, upper, +0.14em) |

## 4. Shape language

- The **hexagon** from the logo is the single decorative shape. Regular, flat top/bottom, points left/right (`--hex`). Uses on the web: step numbers (36px), pillar numbers (56px), list bullets (8-10px), contact icons (44px), perk checks, door icons (34x38).
- Pointy-top variant (`--hex-pointy`) frames the hero photo (`hex-frame`, aspect 25/27) with two decorative hex marks (red, grey `#BCBFBE` at 80%).
- Everything else is **blocky**: radii 3 / 5 / 8 px, cards 14px (`--r-xl`) on the price card. No pills, no badges/chips, no coloured left-border alerts (documented AI tell).
- Flutter: a `HexagonBorder extends ShapeBorder` (flat-top and pointy variants) plus `ClipPath` for photos. Geometry:
  - flat-top: points `(0,.5) (.25,.067) (.75,.067) (1,.5) (.75,.933) (.25,.933)`
  - pointy-top: `(.5,0) (.933,.25) (.933,.75) (.5,1) (.067,.75) (.067,.25)` (hero frame uses 96.77%/3.23%).

## 5. Spacing, sizing, elevation

- 4px base: 4 / 8 / 12 / 16 / 24 / 32 / 48 / 64 (nothing in between). The app's `AppSizes` has extras (6, 10, 14, 20, 40, 52...); prune to this set.
- Tap target 44 px min (buttons 44, large 52). Menu rows 48. Phone first.
- Section rhythm: block padding clamp(56, 9vw, 104); gutter clamp(16, 4vw, 40); content wrap 1180.
- Separation by whitespace and 1px hairline first; a raised surface only for something genuinely detached (price card). Never card in card.
- Elevation: almost none. Cards = 1px `line` border on `ink-raised`, no shadow. Shadows only on the dark events wheel (`0 20px 44px rgba(0,0,0,.5)`, `0 10px 26px rgba(0,0,0,.38)`) and the sticky header (blur 10px translucent `rgba(246,246,246,.92)`). Flutter: `elevation: 0`, `surfaceTintColor: transparent`, border instead.

## 6. Iconography

- Simple solid glyphs, 20px (`.ic`), `currentColor`, drawn as SVG symbols (check, arrow, telegram, globe, credit card, user-gear, lock, shield, envelope). Font Awesome Free 6 (CC BY 4.0) for credit-card/user-gear; the rest are hand drawn or brand icons.
- Solid shapes, not 1px strokes (vanish at small size). Menu icon is the only stroked one (2.5px, round caps).
- Icons inside hexagons for feature/contact markers (white or on-accent on red).
- Flutter: use SVGs via `flutter_svg` (copy the symbols) or Material Symbols "rounded/sharp" filled weight 500; keep 20/24px.

## 7. Photos and illustration

- Real photographs of the association (hackathons, game jams, events), WebP, never stock. Hero: one photo inside a pointy hexagon frame with caption ("Gamejam Alicante 2025, en el Parque Científico"). Seat page: photo band with scrim `rgba(30,33,33,.78)` and white text (fixed colours, not tokens, because text sits on a photo).
- Event cards: photo full-bleed with dark gradient and uppercase title; emblem (partner logos) in the corner.
- No illustrations, no gradients, no mascots. Decoration = hexagons only.

## 8. Motion

- 160 ms (range 120-200), `cubic-bezier(.2,.6,.3,1)`. No bounce, elastic or spring. Colour/border transitions on hover, rotation (not bounce) for disclosure arrows, 600 ms image zoom on tiles, 3D events wheel (translateZ/Y, 450 ms filter) as the only showpiece.
- Everything under `prefers-reduced-motion: reduce` is switched off.
- Flutter: `Curves` equivalent `Cubic(.2,.6,.3,1)`, `Duration(milliseconds: 160)`; respect `MediaQuery.disableAnimations`; use `PageTransitionsTheme` with a fade-through or plain slide, no springs.

## 9. Tone of copy

- Spanish first for members (default), English one tap away (flags/EN link); both languages kept in one table with a test that fails if they diverge. App: `l10n` with `es` as default and `en`.
- Plain, specific, short. Say the thing, give the reason once, at the point of confusion. Examples from the site: "Una cuota al año y estás dentro.", "Si no se aprueba, se devuelve el dinero automáticamente.", "Puedes cancelar tu suscripción en cualquier momento."
- Never the long dash, never first person plural ("hemos", "nuestro", "nosotros"), no exclamations, no apologies, no emoji in body copy, no "simply/just".
- Pages talk to the reader ("tú", "tu cuenta"), never about whoever asked for it; member pages never mention Sergio or his setup (memory notes).
- Status is a word, not only a colour: "Pagado", "Pendiente de aprobación de la junta (hasta 48 h)", "Cancelado el 28 de septiembre".
- Note: existing site copy still contains "Escríbenos"/"Colaboran con nosotros" (imperative/third person, acceptable) and the old seat page uses a long dash; do not copy those.

## 10. Components worth reusing

1. **Price card** (multiweb `.price-card`): kicker "CUOTA DE SOCIO", price `12 €` t-2xl bold red + "al año" t-md dim, one line of explanation, primary filled button + ghost button ("Gestionar mi suscripción"), small dim reassurance line. Radius 14, 1px line, raised surface.
2. **Price ladder / two numbers** (claude-seats `.ladder`, `.numbers`): struck list price, discount in red, "pagas hoy" largest; "hoy" vs "cada mes" side by side in mono. Good for renewal and early-renewal explanation.
3. **Hexagon stepper** (`.steps`): 3 steps "Paga la cuota / La junta aprueba tu alta / Recibe la bienvenida", hex number 36px, bold title + dim sentence. Map to a membership status timeline in the app (current step filled red, done = check, future = Gris 3 outline hex).
4. **Approval box** (`.approval`): bordered block, uppercase 16px heading, dim body, footnote. No coloured left tab.
5. **Perk list**: hex check + text, hairline separators.
6. **Hero**: kicker + uppercase H1 with one red word ("SOMOS MULTITEC"), sub 26px 500, lede dim, two CTAs (filled + outlined), hexagon photo; stats strip (`+250 socios`, `2018`, `+120 eventos`, `13 ediciones`) in red bold with uppercase captions.
7. **Section signature**: uppercase title with 40x4 red rule below (`.title::after`).
8. **Red CTA band** (end of page): full-bleed Rojo, white uppercase heading, white button.
9. **Doors** (outlined link rows with hex icon and one-line description). Outlined, never filled.
10. **Notice**: bordered `ink-raised` box with word-led heading in warn colour (`Atención.`), dim body.
11. **Status text, not badges**: dim by default; red only when action is needed; the legend is a collapsed `details`.
12. **Sticky translucent header**: logo left, links, filled "Inscríbete", EN link, light/dark switch.
13. **Theme switch** (mt-info): follows OS by default, user choice persisted (`localStorage 'tema'`) and applied before first paint; moon icon shows when it would go dark, sun when light. Every Multitec web ships it (memory note, 2026-10-07), so the app must also expose Light / Dark / System.
14. **Events wheel**: dark Gris 5 band with 3D carousel, per-event accent ring. Optional showpiece, expensive in Flutter; consider a simple horizontal card carousel.

## 11. Avoid

- Inter/Roboto/Arial/system as primary font; purple gradients; pill chips and capsule badges; coloured left-border alerts; card in card; shadows everywhere; bounce/spring motion; `#000`/`#fff` as page ground; white text on mid-tone accents (fails AA); inventing a green "success" colour (brand has none); tables on phones (stack rows); emoji in copy; long dash; "nosotros/hemos"; anything that mentions the household or Sergio's machines; the household teal/green palette (`tokens.css` alone is for home panels, not for Multitec).
- Hardcoded hex outside the brandbook; Bootstrap/Font Awesome CDN look of the old `stripe-inscription` branch.

## 12. Flutter proposal

### 12.1 Colour: `ThemeExtension`

```dart
@immutable
class MtColors extends ThemeExtension<MtColors> {
  const MtColors({
    required this.ink, required this.inkRaised, required this.inkSunken,
    required this.line, required this.text, required this.textDim,
    required this.accent, required this.onAccent, required this.accentHover,
    required this.warnText, required this.stateOff, required this.darkBand,
    required this.darkBandAccent,
  });
  final Color ink, inkRaised, inkSunken, line, text, textDim, accent,
      onAccent, accentHover, warnText, stateOff, darkBand, darkBandAccent;

  static const light = MtColors(
    ink: Color(0xFFF6F6F6), inkRaised: Color(0xFFFFFFFF), inkSunken: Color(0xFFDEE5E5),
    line: Color(0xFFDEE5E5), text: Color(0xFF1E2121), textDim: Color(0xFF505353),
    accent: Color(0xFFA30006), onAccent: Color(0xFFFFFFFF), accentHover: Color(0xFF630004),
    warnText: Color(0xFFA30006), stateOff: Color(0xFF7C8484),
    darkBand: Color(0xFF1E2121), darkBandAccent: Color(0xFFFF3A41),
  );
  static const dark = MtColors(
    ink: Color(0xFF1E2121), inkRaised: Color(0xFF1E2121), inkSunken: Color(0xFF1E2121),
    line: Color(0xFF505353), text: Color(0xFFF6F6F6), textDim: Color(0xFFBCBFBE),
    accent: Color(0xFFFF3A41), onAccent: Color(0xFF330002), accentHover: Color(0xFFDB0008),
    warnText: Color(0xFFFF3A41), stateOff: Color(0xFF7C8484),
    darkBand: Color(0xFF1E2121), darkBandAccent: Color(0xFFFF3A41),
  );
  // copyWith / lerp omitted
}
```

Dark has no raised surface step on the web (palette lacks one). In the app a raised card in dark may add a 1px `line` border; do not invent a lighter grey.

### 12.2 ColorScheme / ThemeData mapping

| Web token | Flutter |
|---|---|
| ink | `scaffoldBackgroundColor`, `ColorScheme.surface` |
| ink-raised | `cardTheme.color`, `surfaceContainerLow` |
| ink-sunken | `surfaceContainerHighest` |
| line | `ColorScheme.outlineVariant`, `dividerTheme.color`, border colour |
| text | `onSurface` |
| text-dim | `onSurfaceVariant` |
| accent | `primary` (and `secondary`; brand has one accent) |
| on-accent | `onPrimary` |
| warn/danger | `error` = accent (same red), `onError` = onAccent |
| Gris `#BCBFBE` | `tertiary` / decorative hex |

```dart
ThemeData mtTheme(Brightness b) {
  final c = b == Brightness.light ? MtColors.light : MtColors.dark;
  final scheme = ColorScheme(
    brightness: b, primary: c.accent, onPrimary: c.onAccent,
    secondary: c.accent, onSecondary: c.onAccent,
    error: c.accent, onError: c.onAccent,
    surface: c.ink, onSurface: c.text, onSurfaceVariant: c.textDim,
    outline: c.line, outlineVariant: c.line,
    surfaceContainerLow: c.inkRaised, surfaceContainerHighest: c.inkSunken,
  );
  const r = BorderRadius.all(Radius.circular(5));
  return ThemeData(
    useMaterial3: true, colorScheme: scheme, scaffoldBackgroundColor: c.ink,
    fontFamily: 'Ubuntu', extensions: [c, MtSpacing.base, MtShape.base],
    textTheme: mtTextTheme(c),
    visualDensity: VisualDensity.standard,
    splashFactory: NoSplash.splashFactory,           // no ripples/bounce; hover colour instead
    appBarTheme: AppBarTheme(backgroundColor: c.ink.withOpacity(.92), surfaceTintColor: Colors.transparent,
        elevation: 0, scrolledUnderElevation: 0, foregroundColor: c.text),
    cardTheme: CardThemeData(elevation: 0, color: c.inkRaised, surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: const BorderRadius.all(Radius.circular(14)),
            side: BorderSide(color: c.line))),
    dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        backgroundColor: c.accent, foregroundColor: c.onAccent, minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 24), shape: const RoundedRectangleBorder(borderRadius: r),
        textStyle: const TextStyle(fontWeight: FontWeight.w500, letterSpacing: .02 * 16)).copyWith(
        backgroundColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.hovered) || s.contains(WidgetState.pressed) ? c.accentHover : c.accent))),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
        foregroundColor: c.accent, minimumSize: const Size(44, 44),
        side: BorderSide(color: c.accent, width: 2), shape: const RoundedRectangleBorder(borderRadius: r))),
    // ghost = TextButton with side line, see MtButton.ghost
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: c.inkRaised,
        border: OutlineInputBorder(borderRadius: r, borderSide: BorderSide(color: c.line)),
        focusedBorder: OutlineInputBorder(borderRadius: r, borderSide: BorderSide(color: c.accent, width: 2))),
    navigationBarTheme: NavigationBarThemeData(backgroundColor: c.ink, indicatorColor: Colors.transparent,
        indicatorShape: const HexagonBorder(), labelTextStyle: ...),
    chipTheme: /* avoid; use plain text status */,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(), // or ZoomPage... off
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder()}),
  );
}
```

Focus ring: `focusColor`/`FocusTheme` 3px accent outline, offset 3 (web `:focus-visible`).

### 12.3 Other extensions

```dart
class MtSpacing extends ThemeExtension<MtSpacing> {
  static const base = MtSpacing(s1:4,s2:8,s3:12,s4:16,s5:24,s6:32,s7:48,s8:64, tap:44, tapLg:52);
}
class MtShape extends ThemeExtension<MtShape> {
  // rSm 3, r 5, rLg 8, rXl 14; hexFlat / hexPointy paths; rule 40x4
  static const base = MtShape(rSm:3, r:5, rLg:8, rXl:14);
}
class MtMotion { static const dur = Duration(milliseconds:160);
  static const ease = Cubic(.2,.6,.3,1); }
```

Text theme: Ubuntu, sizes from section 3; headline styles `letterSpacing` .02em and uppercase applied via widget (`MtTitle` with the 40x4 red rule, `MtKicker`). `MtPrice` widget uses `fontFeatures` / Martian Mono for amounts.

### 12.4 Reusable widgets to build first

`HexagonBorder`/`HexClip`, `HexNumber`, `MtTitle` (uppercase + rule), `MtKicker`, `PriceCard`, `MembershipStepper` (3 hex steps), `ApprovalNotice`, `PerkList`, `HeroHex`, `StatStrip`, `CtaBand`, `DoorTile`, `StatusText`, `ThemeModeSwitch` (system / light / dark, persisted).

## 13. Brand assets

All paths absolute, copy into `assets/` (list in `pubspec.yaml`).

| Asset | Path | Notes |
|---|---|---|
| Logo, red, horizontal | `/home/quantumpc/code/multiweb/assets/images/multitec-logo.webp` | 1080x200, on light |
| Logo, white | `/home/quantumpc/code/multiweb/assets/images/multitec-logo-blanco.webp` | 2780x1563 canvas, for dark/red bands |
| Logo app icon (existing) | `multitec-app/assets/pngs/multitec_logo.png`, `multitec_icon.png` | already in the app repo |
| Hexagon favicon (SVG, theme aware: `#A30006` / `#FF3A41`) | `/home/quantumpc/code/claude-seats/app/static/favicon.svg` and `/home/quantumpc/code/mt-info/site/static/favicon.svg` | single flat-top-ish hex, path `M16 1 31 8.5 31 23.5 16 31 1 23.5 1 8.5Z`; vector source for app icon |
| Favicon set | `/home/quantumpc/code/mt-info/site/static/{favicon.ico,apple-touch-icon.png}`; `/home/quantumpc/code/multiweb/assets/images/favicon.webp` (64x64) | |
| OG card | `/home/quantumpc/code/multiweb/assets/images/og-card.jpg` | 1200x630 |
| Hero photo | `/home/quantumpc/code/multiweb/assets/images/hero.webp` | 960x960, hexagon frame |
| Banner / inscripción photo | `multitec-banner.webp` (1280x852), `multitec-inscripcion.webp` (752x747) | same folder |
| Activity photos | `act-{cienciathon,cohetes,comunidad,gamejam,gdg,talleres}.webp` | same folder |
| Events photos | `/home/quantumpc/code/multiweb/assets/images/events/*.webp` | |
| Partner emblems | `/home/quantumpc/code/multiweb/assets/images/emblems/*.webp` (eps, gamejam, gdg, multitec, nasa-space-apps, pca, ua) | |
| Fonts | `/home/quantumpc/code/mt-info/site/static/fonts/Ubuntu-{400,500,700}.woff2`, `MartianMono.woff2` | woff2 for web; Flutter needs TTF (get from Google Fonts) |
| Design docs / CSS | `/home/quantumpc/code/quantumpc-management-agent/docs/design/{DESIGN,PRODUCT}.md`, `tokens.css`, `brand-multitec.css` | source of tokens |
| Theme switch | `/home/quantumpc/code/mt-info/site/static/tema.{css,js}` | behaviour spec |
| Brandbook | `Multitec_Brandbook.pdf` (p.20 colours, p.22 type, p.24 hexagon) | not located on disk in this research |

Logo vector (SVG) of the full wordmark was not found in these repos (only webp and the single hexagon SVG); ask the board for the brandbook PDF/source for a vector wordmark.

## 14. Open points

- Dark variant of the public site does not exist; dark tokens come from `brand-multitec.css` and need a design check in the app (flat dark with line borders).
- `accentHover` in dark is a proposal (Rojo 3); the brand gives no hover rule for dark.
- Verify AA for any text on `Rojo 1` fills uses `Rojo 5`, not white.
- claude-seats screenshot is stale; re-render from the live app if a visual reference of the new hero is needed.

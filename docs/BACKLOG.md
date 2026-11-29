# Multitec app: backlog

Live app: https://app.multitecua.com. Sergio adds requests in the chat; the orchestrator writes
them here and hands each one to a worker. A worker takes ONE item, sets it to `doing`, does it,
verifies it (tests + deploy + a check of the live app) and sets it to `done` with the commit.
After a batch of items, the auditors re-check the app.

States: `todo`, `doing (worker)`, `done (commit)`, `blocked (why)`.

## From Sergio

| # | Asked | Request | State |
|---|---|---|---|
| S-1 | 2026-11-29 | Help screen (`help_and_feedback_screen.dart`): the bug report / feature idea mail goes to `direccion@multitecua.com`, not a personal Gmail; remove the "invite the developer to a coffee" entry and its strings (the app belongs to the community). Keep the bug report entry, improve its template (no placeholder typos like "problem"). | done (a43275a; web: screen not routed since F2, old address gone from bundle) |
| S-2 | 2026-11-29 | Planes home, bottom section "Lo siguiente": the title does not say what it is. Call it "Próximo evento" (EN "Next event") when it shows an event; if it also shows an announcement, give that its own clear title ("Último aviso" / "Latest notice") instead of mixing both under one vague header. Each item says what it is at a glance. | done (36bd98f, live in rev mt-app-00015) |
| S-3 | 2026-11-29 | Do not announce Cloud (Autodespliegue) anywhere in the app: it is a beta nobody has tested. Remove the Cloud card from Servicios and any other mention, behind a flag that is off. | done (d15098d + d9b8ac5; live rev mt-app-00029: no Cloud row and 0 Cloud strings in main.dart.js) |
| S-4 | 2026-11-29 | Toggle switches (Yo: Cobros y renovación, Eventos nuevos, Avisos de Claude): the square thumb is too big inside the red track and sticks out at the corner. Redesign the switch so it looks right in light and dark. | done (23eeb18: MtSwitch, blocky track, hexagon thumb 5 px clear, light and dark) |
| S-5 | 2026-11-29 | Servicios list mixes Google tools, other services and Claude, and shows English texts in the Spanish UI ("The association's chat"). Group it into clear sections (e.g. Suscripciones / Claude, Servicios Multitec, Google Workspace, Comunidad), localised names and descriptions, distinct icons. | done (23eeb18: Tus suscripciones, Servicios Multitec, Google Workspace, Comunidad, Junta; Spanish names and one icon per service in the app) |
| S-6 | 2026-11-29 | Claude is a core subscription next to the fee: more prominent and attractive on Planes AND in Servicios, both to manage it and to subscribe. Real tiers from claude-seats: **Premium 45 EUR/month** and **Standard 10 EUR/month** (Standard is new, 2026-11-27); the app wrongly calls the 45 EUR seat "Standard". A member can hold **several seats** (several subscriptions on one address): the whole design must show 0, 1 or N seats clearly, per seat its tier, state and next charge, and how to add another, so nobody gets confused. Server must return a list of seats with tier from claude-seats' own tier logic (tier_for_refs). | done (server c2cceaa GET/POST /claude/seats and per-account actions; app 23eeb18, 7abe0e3: 0/1/N accounts, every state, own espacio and day, manage, choose and add) |
| S-7 | 2026-11-29 | Design audit and improvement rounds over the whole app (buttons, components, hierarchy), with total creative freedom, until the design auditor has no findings. | done for round D (23eeb18, 3aec764: v2 components, desktop rail from 1024 px, D2 re-audit minors fixed); next: design audit of the live build |
| S-8 | 2026-11-29 | When every audit is clean: build an Android APK (Cloud Build Android template) and publish it as a **GitHub Release** of Multitec-UA/multitec-app so Sergio and any tester can download and install it. Needs M-6 first (the phone app must reach the member API with real data, not demo). Release notes in Spanish: what it is, how to install (allow unknown sources), that it is a test build. | todo (last, after M-6 and clean audits) |
| S-9 | 2026-11-29 | Everything opens NATIVELY: an email link opens the phone's mail app (mailto), Google Chat / Gmail / Calendar / Drive / Maps / Telegram / WhatsApp / Discord links open their installed apps (Android app links, `url_launcher` with `LaunchMode.externalApplication`, the right URL schemes, and the Android `<queries>` entries), never an in-app browser; same behaviour in the web app on a phone (plain https/mailto links that Android hands to the app). Test on Android: every link in Servicios, Yo/Ayuda and event detail. | done (937a974, live rev mt-app-00029; Android 15 emulator: mailto->Gmail, Calendar, Maps, Drive open their apps, the rest go to Chrome, never in-app; mail.google.com goes to Chrome because Gmail does not claim it; Chat, Discord, Telegram and WhatsApp were not installed there) |
| S-10 | 2026-11-29 | Profile photo: the app shows the member's Google profile photo automatically when they have one (web: server fetches it for the verified email, e.g. Admin SDK Directory `users.photos` or People API with the house's Workspace delegation, cached, served same-origin; mobile: Firebase `photoURL`). No photo: a person silhouette placeholder, not just an initial. Tapping the avatar or the name offers "Cambiar foto", which opens Google's own photo page (`https://myaccount.google.com/personal-info`, profile picture), in the native app/browser per S-9. Header avatar and Yo card. | done (server c2cceaa /me photo and same-origin /me/photo; house feed qpc-app-feed 6e56648a; app 23eeb18: avatar, silhouette, Cambiar foto sheet) |

## Open from the mission

| # | Item | State |
|---|---|---|
| M-1 | Audit round 1 fixes: server (F1) | done (deployed, rev mt-app-00007) |
| M-2 | Audit round 1 fixes: app (F2) | done |
| M-3 | Audit round 1 fixes: infra (F3) | done |
| M-4 | Cloud Build templates for Flutter web and Android; GitHub workflows disabled, kept | doing (M4) |
| M-5 | Audit round 2 (security, functional, design) until no objections | todo |
| M-6 | Mobile apps reach the member API (Firebase ID token on an `api.` host, see MOBILE.md). Prerequisite of S-8. | built and live (f277807, 72bef7c; mt-api at api.multitecua.com, ADR 0118); live Google sign-in **blocked (Sergio)**: enable the Google provider in Firebase `multitecweb` (one console click, MOBILE.md), (the signing key SHA-1/256, M-8, is done) |
| M-7 | Dedicated restricted Stripe key `mt-app-stripe-key` for the app | blocked (Sergio creates it in Stripe) |
| M-8 | Android signing keystore in Secret Manager for Play | done 2026-11-29: upload key (RSA 4096, alias `upload`, to 2056) in secrets `multitec-app-upload-keystore` / `-key-properties` of `multitecweb`, read only by `mt-app-android-build-sa`; SHA-1/256 on the Firebase app; build ea79534e release-signed, apksigner SHA-256 `3e998cc5…8cd39d` (multitec-terrafrom 156e902) |
| M-9 | iOS build path (no macOS on Cloud Build) | blocked (Sergio picks an option) |
| M-10 | server CSP: drop `accounts.google.com/gsi/client` (the app no longer loads it); keep `fonts.gstatic.com` (CanvasKit fallback fonts) | todo |
| M-11 | Privacy policy link points to https://www.google.com: point it to Multitec's real privacy page (find it on multitecua.com / info hub; if none exists, report it) | todo (round 2 fixes) |
| M-12 | English seat card "Today" line overflows at 390 px on the charge day | todo (round 2 fixes) |
| M-13 | App starts blank when the browser sends no language (date-format init): fall back to Spanish | todo (round 2 fixes) |
| M-14 | "Correo" opens Chrome even with Gmail installed (Gmail does not claim mail.google.com links): on Android launch the Gmail app (package com.google.android.gm) with a web fallback | todo (round 2 fixes) |

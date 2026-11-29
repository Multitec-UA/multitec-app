# Multitec app: backlog

Live app: https://app.multitecua.com. Sergio adds requests in the chat; the orchestrator writes
them here and hands each one to a worker. A worker takes ONE item, sets it to `doing`, does it,
verifies it (tests + deploy + a check of the live app) and sets it to `done` with the commit.
After a batch of items, the auditors re-check the app.

States: `todo`, `doing (worker)`, `done (commit)`, `blocked (why)`.

## From Sergio

| # | Asked | Request | State |
|---|---|---|---|
| S-1 | 2026-11-29 | Help screen (`help_and_feedback_screen.dart`): the bug report / feature idea mail goes to `direccion@multitecua.com`, not a personal Gmail; remove the "invite the developer to a coffee" entry and its strings (the app belongs to the community). Keep the bug report entry, improve its template (no placeholder typos like "problem"). | doing (backlog worker) |
| S-2 | 2026-11-29 | Planes home, bottom section "Lo siguiente": the title does not say what it is. Call it "Próximo evento" (EN "Next event") when it shows an event; if it also shows an announcement, give that its own clear title ("Último aviso" / "Latest notice") instead of mixing both under one vague header. Each item says what it is at a glance. | doing (backlog worker) |

## Open from the mission

| # | Item | State |
|---|---|---|
| M-1 | Audit round 1 fixes: server (F1) | done (deployed, rev mt-app-00007) |
| M-2 | Audit round 1 fixes: app (F2) | doing (F2) |
| M-3 | Audit round 1 fixes: infra (F3) | done |
| M-4 | Cloud Build templates for Flutter web and Android; GitHub workflows disabled, kept | doing (M4) |
| M-5 | Audit round 2 (security, functional, design) until no objections | todo |
| M-6 | Mobile apps reach the member API (Firebase ID token on an `api.` host, see MOBILE.md) | todo |
| M-7 | Dedicated restricted Stripe key `mt-app-stripe-key` for the app | blocked (Sergio creates it in Stripe) |
| M-8 | Android signing keystore in Secret Manager for Play | blocked (Sergio) |
| M-9 | iOS build path (no macOS on Cloud Build) | blocked (Sergio picks an option) |

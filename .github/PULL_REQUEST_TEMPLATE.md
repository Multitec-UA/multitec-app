<!--
  Thanks for contributing!

  Provide a description of your changes below and a general summary in the title

  Please look at the following checklist to ensure that your PR can be accepted quickly:
-->

## Description

<!--- Describe your changes in detail -->

## Type of Change

<!--- Put an `x` in all the boxes that apply: -->

- [ ] ✨ New feature (non-breaking change which adds functionality)
- [ ] 🛠️ Bug fix (non-breaking change which fixes an issue)
- [ ] ❌ Breaking change (fix or feature that would cause existing functionality to change)
- [ ] 🧹 Code refactor
- [ ] ✅ Build configuration change
- [ ] 📝 Documentation
- [ ] 🗑️ Chore

## Architecture checklist

<!--- The review checklist from docs/ARCHITECTURE.md. Tick what applies; explain any unticked box. -->

See [docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md#review-checklist).

- [ ] Code is in the right layer and folder; `domain/` imports no Flutter, Dio, Firebase or `data/`
- [ ] Remote datasource on `NetworkService` with a mock that implements it; freezed DTOs with `toDomain()`
- [ ] Repositories only call, map and wrap in `guardAsync`; contracts return `Result`
- [ ] Every write goes through a use case; cubits get use cases, not the service locator
- [ ] Cubits extend `SafeCubit`; freezed state in its own file with `RequestStatus` and `Failure?`
- [ ] One-shot effects via `BlocListener` + `listenWhen`; no `locator` in widgets; `setState` only for local selection
- [ ] Exceptions mapped only by `FailureMapper`; failures shown through `toLocalizedMessage`
- [ ] Registration only in `service_locator.dart`, right lifetime, remote/mock by `Environment.hasMtApi`
- [ ] `core` imports no feature outside `core/router` and `app.dart`
- [ ] Tests mirror `lib/` and cover the change; data-contract golden updated only on purpose
- [ ] Strings in both ARB files; no hand-written file over ~400 lines
- [ ] `fvm flutter analyze` and `fvm flutter test` pass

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

- [ ] New code sits in the right layer and folder; `domain/` imports no Flutter, Dio, Firebase or `data/`.
- [ ] Remote datasources use `NetworkService`; each has a mock that `implements` it; DTOs are freezed with `toDomain()`.
- [ ] Repositories only call the datasource, map, and wrap in `guardAsync`; contracts return `Result`.
- [ ] Every write goes through a use case; cubits receive use cases, not the service locator.
- [ ] Cubits extend `SafeCubit`; state is freezed in its own file with `RequestStatus` and `Failure?`.
- [ ] One-shot effects use `BlocListener` + `listenWhen`; widgets do not call `locator`; `setState` only for local selection.
- [ ] Exceptions become failures only in `FailureMapper`; failures reach the screen through `toLocalizedMessage`.
- [ ] Registration only under `lib/core/di/` (the area's `*_registrations.dart`), with the right lifetime and remote/mock chosen per `MockArea`; release builds honour no partial mock.
- [ ] Platform plugins are reached through a constructor seam with the real plugin as default, and tests use the seam.
- [ ] Calls that can overlap are guarded: shared in-flight reads in repositories, `startRun`/`isLatestRun` in cubit loads, each with a concurrency test.
- [ ] No personal or payment value reaches an exception message, `debugMessage`, log or report; parse errors name fields and types only.
- [ ] A screen a user may reach but not use renders a restricted screen in place rather than redirecting.
- [ ] `core` imports no feature outside the composition roots (`core/router`, `app.dart`).
- [ ] Tests mirror `lib/`, cover the change, and the data-contract golden is updated only on purpose.
- [ ] Screen goldens are regenerated on Linux (`tool/goldens/update.sh`) and only when the screen changed on purpose.
- [ ] New strings are in both ARB files; no hand-written file over ~400 lines.
- [ ] `fvm flutter analyze` and `fvm flutter test` pass.

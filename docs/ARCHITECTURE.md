# Architecture rules

The written rules for Multitec App. Every change, by a person or an agent, follows them, and pull requests are reviewed against the [Review checklist](#review-checklist) at the end.

When a rule and the code disagree, the rule wins: fix the code or change the rule in the same pull request.

## Quick path: a new feature

1. `mason make feature --name my_feature` (see [bricks/feature](../bricks/feature)). It generates every file below plus its tests.
2. `fvm dart run build_runner build --delete-conflicting-outputs`, then `fvm dart format lib test`.
3. Register the datasource, repository, use cases and cubit in the area's registration file under `lib/core/di/` ([DI](#dependency-injection)).
4. Add the route in `lib/core/router` ([Router](#router)) and the strings to both ARB files.
5. `fvm flutter analyze` and `fvm flutter test` must pass.

The smallest complete example in the code is `lib/features/announcements`.

## Feature layout

```text
lib/features/<feature>/
├── data/
│   ├── datasources/   <feature>_remote_datasource.dart, <feature>_mock_datasource.dart
│   ├── dtos/          <thing>_dto.dart
│   └── repositories/  <feature>_repository_impl.dart
├── domain/
│   ├── entities/      <thing>.dart
│   ├── repositories/  <feature>_repository.dart
│   └── usecases/      <verb>_<thing>_usecase.dart
└── presentation/
    ├── cubits/        <name>_cubit.dart, <name>_state.dart
    ├── screens/       <name>_screen.dart
    └── widgets/       <screen>/<part>.dart
```

| Rule | Detail |
|---|---|
| Dependencies point inward | `presentation` → `domain` ← `data`. `domain` imports neither. |
| A feature does not reach into another feature's `data/` | Use the other feature's domain contract or use case. |
| Shared code lives in `lib/core` | UI components in `core/ui`, errors in `core/exceptions`, networking in `core/network`. A helper two features need moves to `core`. |
| Features without data are allowed | `me` and `app` have only `presentation/`. |

## Data layer

| Piece | Rule | Example |
|---|---|---|
| `XRemoteDataSource` | A concrete class on `NetworkService` (Dio). It knows the endpoint and the JSON shape, returns DTOs and throws (Dio errors, `FormatException`). It never catches. | `announcements/data/datasources/announcements_remote_datasource.dart` |
| `XMockDataSource` | `implements XRemoteDataSource` with demo data for the demo build. Dates come from the injected `Clock`. | `announcements/data/datasources/announcements_mock_datasource.dart` |
| `XLocalDataSource` | Only for data kept on the device, on `LocalStorageService` or `LocalDatabase`. | `settings/data/datasources/settings_local_datasource.dart` |
| DTO | `@Freezed(toJson: false)` + `json_serializable`, `fromJson`, and a one-way `toDomain()`. `@JsonKey` names the wire fields. Add `toJson` only when a request sends it. | `announcements/data/dtos/announcement_dto.dart` |
| `XRepositoryImpl` | Calls the datasource, maps with `toDomain()`, and wraps each method in `guardAsync(..., hint: 'XRepository.method')`. No `try/catch`, no business rules. | `announcements/data/repositories/announcements_repository_impl.dart` |
| Expected refusals | A datasource that must say "no" with a known code throws `ApiRefusal('code')` (for example `not_available`). It becomes an `AppFailure` and is not reported as an error. | `core/exceptions/app_exception.dart` |
| Plugin seams | A class that calls a platform plugin (Firebase, `path_provider`, `url_launcher`, ...) receives it through an optional constructor parameter whose default is the real plugin, so its test runs without a platform channel. | `SembastIoOpener({documentsDirectory})` in `core/database/openers/sembast_io_opener.dart`, `AuthRemoteDataSource({firebaseAuth})`, `IapAuthDataSource({openSelf})` |
| Shared in-flight reads | When callers that run together need the same request, the repository keeps the running `Future` and hands it to every caller until it ends; nothing is kept after that. | `_me()` (`/v1/me`) in `subscriptions/data/repositories/subscriptions_repository_impl.dart` |

JSON helpers for the member API (`getJson`, `getList`) are in `core/network/apis/mt_api/mt_api_json.dart`; readers for odd fields (`readUri`) in `core/network/json_readers.dart`.

Every member API GET goes through `MtApiCache` (`core/network/apis/mt_api/mt_api_cache.dart`): network first, and the last good answer only on a connection failure or a 500/502/503/504, never after a 401/403. Answers are kept per member and `DeviceDataRepository.clear()` deletes them when the session ends. A read that must never come from the device receives `MtApiCache.networkOnly` through its datasource constructor (`readOptions` in `SubscriptionsRemoteDataSource`); the wiring lives in `subscriptions_registrations.dart`.

**Parse errors carry no personal data.** A malformed answer can hold a member's name, email, payment data or token. An error built from it says what went wrong and where (message, field names, types), never the value that failed to parse. `ErrorReporter` passes every error through `reportableError` (`core/exceptions/reportable_error.dart`), which drops a `FormatException`'s source (for a body Dio could not decode, the whole body), an `ArgumentError`'s value and a `DioException`'s response, so `guardAsync` reports and logs are safe by default. Do not put a payload value in an exception message, a `debugMessage` or a log line yourself.

## Domain layer

Pure Dart: no Flutter, no Dio, no Firebase, no JSON.

| Piece | Rule | Example |
|---|---|---|
| Entity | `@freezed`, no `fromJson`/`toJson`. | `announcements/domain/entities/announcement.dart` |
| Repository contract | An abstract class whose methods return `Future<Result<T, Failure>>` and never throw. Use `Unit` for "no value". | `announcements/domain/repositories/announcements_repository.dart` |
| Use case | One action per class. No base class, a `const` constructor, a single `call()`. | `subscriptions/domain/usecases/cancel_membership_usecase.dart` |
| Ports | When `core` or the domain needs something a feature provides, the domain names an interface and the data layer fills it. | `core/network/token_source.dart`, `auth/domain/repositories/device_data_repository.dart` |

**Use cases.**

- Writes (create, change, delete, pay, RSVP): always through a use case. No exceptions.
- Reads: through a use case by default; the brick generates one.
- The only exception: a cubit that performs no writes at all may call a repository read directly, when the use case would just forward the call.

When in doubt, add the use case.

## Presentation layer

| Rule | Detail | Example |
|---|---|---|
| Cubits extend `SafeCubit` | It drops `emit` after `close`. Cubits receive use cases through the constructor. | `announcements/presentation/cubits/announcements_cubit.dart` |
| State in its own file | `@freezed`, with `RequestStatus status` and `Failure? failure`, plus the data. Derived values are getters on the state. | `announcements/presentation/cubits/announcements_state.dart` |
| Keep the last good data | A refresh that fails keeps the previous items and sets `failure`. | `AnnouncementsCubit.load` |
| The newest load wins | A `load` that can overlap another (pull to refresh, a reload after a language switch, a refresh after an action) takes `final run = startRun();` first and returns without emitting when `!isLatestRun(run)` after its awaits. `SafeCubit` keeps the counter. | `ServicesCubit.load`, `SubscriptionsCubit.load` |
| One-shot effects | Snackbars, opening a page, navigation after an action: a `BlocListener` with `listenWhen`, usually in an effects widget wrapping the screen. Never from `build`. | `MembershipActionsEffects` in `subscriptions/presentation/widgets/subscription_actions.dart` |
| App-wide cubits | `App` provides the cubits every screen may read (`SubscriptionsCubit`, theme, locale, notification switches) above the router. Screens read them without a fallback; a test that pumps such a screen provides them (helpers in `test/helpers/pump_mt.dart`). | `features/app/presentation/app.dart`, `services/presentation/screens/minecraft_screen.dart` |
| No service locator in widgets | Widgets read cubits with `context.read`/`watch`/`BlocBuilder`. The route or `App` creates them. | `core/router/routes/route_pages.dart` |
| Server capabilities | Hide actions the server cannot do with `context.serverAllows(ServerFeature.x)`. | `events/presentation/widgets/event_actions.dart` |
| `setState` | Only for local UI selection (hover, the selected item). Never for loaded data or results of actions. | `_picked` in `events/presentation/screens/agenda_screen.dart` |
| Errors on screen | `failure.toLocalizedMessage(context)`. Never show `code` or `debugMessage`. | `core/exceptions/failure_localization.dart` |
| Strings | Every visible string in `lib/core/l10n/arb/app_en.arb` and `app_es.arb`. | |

## Errors

```text
datasource throws ──▶ guardAsync ──▶ FailureMapper ──▶ Result.error(Failure) ──▶ cubit state ──▶ toLocalizedMessage
```

| Piece | Rule |
|---|---|
| `Result<T, Failure>` | From `multiple_result`. Repositories and use cases return it; callers use `when`, `tryGetSuccess`, `tryGetError`. |
| `Failure` | A `sealed` class in `core/exceptions/failure.dart` (`NetworkFailure`, `TimeoutFailure`, `GenericFailure`, `AppFailure`, ...). Add a subtype only when something produces it. |
| `FailureMapper` | The only place that turns an exception into a `Failure`. Do not build failures from exceptions anywhere else. |
| `AppException` | A `sealed` app exception with a `code` (`AuthDomainNotAllowedException`, `ApiRefusal`). It maps to `AppFailure(code)`. |
| `guardAsync` / `guardSync` | Report the error (except `ApiRefusal`) and map it. They are the only `try/catch` in the data layer. |
| `failure_localization.dart` | The only translator from a `Failure` to text. |

## Dependency injection

All registration lives in `lib/core/di/`, one file per area: `core_registrations.dart` (preferences, local database, API cache, clock, member API client), `settings_registrations.dart`, `auth_registrations.dart`, `subscriptions_registrations.dart` and `content_registrations.dart` (events, announcements, links, services, notifications, board). `serviceLocatorSetUp` in `service_locator.dart` chooses the mocked areas once and calls each `register*` function in order. Nothing outside `lib/core/di/` calls `locator.register*`.

| What | Lifetime |
|---|---|
| Datasources, repositories, services, `Clock` | `registerLazySingleton` |
| Use cases | `registerFactory` |
| Screen and tab cubits | `registerFactory`, provided with `BlocProvider(create: ...)` |
| App-wide cubits (`ThemeCubit`, `LocaleCubit`) | `registerLazySingleton`, provided with `BlocProvider.value` so the widget tree never closes them |

Remote or mock is chosen once, at registration, **per area**. `serviceLocatorSetUp` computes `final mocks = buildMockAreas();`, a `Set<MockArea>` (`core/config/mock_areas.dart`), and each datasource asks for its own area:

```dart
..registerLazySingleton<AnnouncementsRemoteDataSource>(
  () => mocked(MockArea.announcements)
      ? AnnouncementsMockDataSource(l<Clock>())
      : AnnouncementsRemoteDataSource(l<MtApiClient>()),
)
```

| Build | Mocked areas |
|---|---|
| Web behind IAP (`MT_WEB_IAP=true`) | none |
| Demo (`MT_DEMO=true`) | every area, sign-in included, in any build mode |
| No member API (plain web build without `MT_API_BASE_URL`) | every data area; sign-in stays real |
| Release with a member API | none: `MT_MOCKS` is ignored, so a partial mock can never ship |
| Debug or profile with a member API | the areas in `--dart-define MT_MOCKS=events,links` (`all` for every one); an unknown name fails at start-up |

`registerContentDataSources(locator, mocks)` holds the choice for events, announcements, links, services, notifications and the board, and is tested on its own. A mocked area never reaches into a real one: demo notifications build from demo events and announcements even when those areas are real.

Classes never read `Environment` or `locator` to decide what to do; they receive what they need through the constructor.

## Router

| Rule | Detail |
|---|---|
| `createAppRouter(...)` | Built once in `bootstrap.dart` with its dependencies (`AuthService`, `Clock`). No global router. |
| Redirects | Driven by the auth status through `RouterRefresh` (`core/router/router_refresh.dart`). |
| Route groups | Large groups live in part files under `core/router/routes/` (`subscription_routes.dart`, `claude_routes.dart`, ...). |
| Composition roots | `core/router` and `features/app/presentation/app.dart` may import feature screens and cubits and read `locator`: they wire the app. Nothing else in `core` imports a feature. |
| `core/network` never imports a feature | It depends on ports such as `TokenSource`, which `AuthService` implements. |
| Paths | Add the path to the `AppRoute` enum; old paths stay as redirects. |
| Restricted screens are shown in place | A screen the current user may reach but not use renders a "not for you" screen in place of its content (the route stays, so Back and deep links keep working) instead of redirecting from the router. Multitec has no guest mode today: signed out, every path redirects to sign-in, and role limits are already handled in place by the screens (`VisitorsOnly`, `JuntaScreen` loads nothing for a non-board member). If a guest mode is added, guard its user-only routes this way. Example in the sister app Movenqo: `_guestGuarded(const ProfileScreen())` in its `core/router/app_router.dart` renders `GuestRestrictedScreen` for a guest. |

## Testing

| Rule | Detail |
|---|---|
| `test/` mirrors `lib/` | `lib/features/x/data/repositories/x_repository_impl.dart` → `test/features/x/data/repositories/x_repository_impl_test.dart`. |
| Tools | `flutter_test`, `bloc_test` for cubits, `mocktail` for mocks (`class MockX extends Mock implements X {}`). |
| Test first | Write the failing test for a rule, then the code. Each behavior change comes with its test. |
| What to test per layer | DTO parsing, repository mapping and failure mapping with a mocked datasource, use cases, cubit state sequences with `blocTest`, and widgets through the public UI. |
| Shared helpers | `test/helpers` (`pump_mt.dart`, `mt_api_mock.dart`, `demo_repositories.dart`, ...). Reuse them before writing new fakes. |
| Data contract golden | `test/core/network/data_contract` records every repository's answer to the same fixtures. A diff fails the test; accept an intended change with `UPDATE_CONTRACT=1 fvm flutter test test/core/network/data_contract` and commit the golden. |
| Screen goldens | A screen's look is pinned by a golden test tagged `golden` (`@Tags(['golden'])`), light and dark at 390x844, on demo data and `testClock`; baselines live in `goldens/` next to the test (`goldenFile` in `test/helpers/golden.dart`). They are generated on Linux only, with `tool/goldens/update.sh`, and only on purpose; never `--update-goldens` on macOS, where they fail by design (`--exclude-tags golden`). |
| Time | Inject `Clock`; never call `DateTime.now()` in code under test. |
| Plugins | Test through the plugin seam (a fake `FirebaseAuth`, a temporary folder); never call a plugin's platform channel. |
| Concurrency | A guard comes with a test that overlaps two calls with `Completer`s: the shared read hits the datasource once, the stale load is dropped. |
| Privacy | A parse or error-path change comes with a malformed payload holding a personal value, asserting the value is absent from the report and the `Failure` (`test/core/exceptions/guard_test.dart`). |

## File size

Keep hand-written files under about **400 lines**. Split by responsibility, not by line count: a screen's parts go into `presentation/widgets/<screen>/` (for example `services/presentation/widgets/minecraft/`). Generated files (`*.freezed.dart`, `*.g.dart`, `l10n/gen`) do not count.

## Naming

| Kind | File | Class |
|---|---|---|
| Remote datasource | `x_remote_datasource.dart` | `XRemoteDataSource` |
| Mock datasource | `x_mock_datasource.dart` | `XMockDataSource` |
| DTO | `x_dto.dart` | `XDto` |
| Repository contract / impl | `x_repository.dart` / `x_repository_impl.dart` | `XRepository` / `XRepositoryImpl` |
| Use case | `verb_x_usecase.dart` | `VerbXUseCase` |
| Cubit / state | `x_cubit.dart` / `x_state.dart` | `XCubit` / `XState` |
| Screen | `x_screen.dart` | `XScreen` |
| Effects widget | in the widget file it serves | `XEffects` |

Folders are plural (`cubits/`, `usecases/`, `datasources/`). Code, comments and docs are in English; user-facing strings live in the ARB files.

## Review checklist

Pull requests are reviewed against this list (also in `.github/PULL_REQUEST_TEMPLATE.md`).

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

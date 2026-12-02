/// Data sources that can be backed by mocks instead of the real backend.
/// Mocking is per source, so e.g. the schedule can be mocked while auth stays
/// real.
enum MockTarget { auth, schedule }

/// Immutable per-entrypoint configuration, built in each `main_*.dart` and
/// threaded through `bootstrap` into the service locator.
///
/// Only carries concerns that belong in code rather than in dart-defines.
/// Which backend the app talks to (`MT_API_BASE_URL`, `MT_WEB_IAP`, `MT_DEMO`)
/// stays in `Environment`, so it is not duplicated here. `MT_DEMO` still mocks
/// every source on its own: it is a whole-app mode, not a per-source choice.
class AppConfig {
  const AppConfig({this.mocks = const {}});

  /// Data sources to back with mocks. Ignored in release builds (see
  /// [activeMocks]) so partial mocks can never ship to production.
  final Set<MockTarget> mocks;

  /// The mocks that apply to this build: none in release mode.
  Set<MockTarget> activeMocks({required bool releaseMode}) =>
      releaseMode ? const {} : mocks;
}

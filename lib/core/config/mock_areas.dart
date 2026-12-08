/// The parts of the app that can run on demo data instead of the real
/// service. Mocking is per area, so one feature can be mocked while the rest
/// talks to the member API.
enum MockArea {
  /// Google sign-in (Firebase).
  auth,
  subscriptions,
  events,
  announcements,
  links,
  services,
  notifications,
  junta;

  /// Every area that reads the member API: what a build without one shows.
  static final Set<MockArea> dataAreas = Set.unmodifiable({
    for (final a in values)
      if (a != auth) a,
  });

  /// Reads `--dart-define MT_MOCKS=events,links` (`all` names every area).
  /// An unknown name throws, so a typo fails at start-up instead of silently
  /// talking to the real service.
  static Set<MockArea> parse(String raw) {
    final names = [
      for (final n in raw.split(','))
        if (n.trim().isNotEmpty) n.trim(),
    ];
    if (names.contains('all')) return values.toSet();
    return {
      for (final n in names)
        values.firstWhere(
          (a) => a.name == n,
          orElse: () => throw ArgumentError.value(
            n,
            'MT_MOCKS',
            'Unknown area; use ${values.map((a) => a.name).join(', ')} or all',
          ),
        ),
    };
  }
}

/// `--dart-define MT_MOCKS=...`: the areas a development build mocks while
/// the rest uses the member API.
const String requestedMockAreas = String.fromEnvironment('MT_MOCKS');

/// The areas this build backs with demo data.
///
/// - the web build behind IAP: none, ever;
/// - `MT_DEMO=true`: every area (no Firebase, no API), in any build mode;
/// - no member API to talk to: every data area; sign-in stays real;
/// - a release build: none, whatever [requested] says, so a partial mock
///   can never ship;
/// - otherwise: the areas in [requested] (`MT_MOCKS`).
Set<MockArea> resolveMockAreas({
  required bool release,
  required bool webIap,
  required bool demo,
  required bool hasApi,
  required String requested,
}) {
  if (webIap) return const {};
  if (demo) return MockArea.values.toSet();
  if (!hasApi) return MockArea.dataAreas;
  if (release) return const {};
  return MockArea.parse(requested);
}

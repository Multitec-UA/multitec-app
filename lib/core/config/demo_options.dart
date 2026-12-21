import 'package:flutter/foundation.dart';

/// The demo web build's address options (screenshots, reviews), read once in
/// `bootstrap` and passed down as values, so no screen, route or shell reads
/// `Environment.demoMode` or the address itself.
///
/// In a build that is not the demo every option is off ([DemoOptions.off]),
/// whatever the address says.
@immutable
class DemoOptions {
  const DemoOptions({
    this.enabled = false,
    this.offline = false,
    this.darkTheme = false,
    this.scenario,
  });

  /// The options of [query] (the address's `?name=value` pairs) in a build
  /// that is ([demoMode]) or is not the demo.
  factory DemoOptions.fromQuery(
    Map<String, String> query, {
    required bool demoMode,
  }) {
    if (!demoMode) return off;
    return DemoOptions(
      enabled: true,
      offline: query['offline'] == '1',
      darkTheme: query['theme'] == 'dark',
      scenario: query['scenario'],
    );
  }

  /// Not the demo: nothing on.
  static const DemoOptions off = DemoOptions();

  /// A demo build: the hidden scenario switch (long-press on the avatar)
  /// and `?step=` links are on.
  final bool enabled;

  /// `?offline=1`: every read after the first load fails, to show the
  /// offline state.
  final bool offline;

  /// `?theme=dark`: the dark theme, whatever the member chose.
  final bool darkTheme;

  /// `?scenario=expiring`: the name of the demo scenario to show; null keeps
  /// the saved one.
  final String? scenario;

  /// `?step=2` or `?step=done` in [location], the address of a flow's route:
  /// open the flow at that point. Null when absent and always null outside
  /// the demo.
  String? stepOf(Uri location) =>
      enabled ? location.queryParameters['step'] : null;

  @override
  bool operator ==(Object other) =>
      other is DemoOptions &&
      other.enabled == enabled &&
      other.offline == offline &&
      other.darkTheme == darkTheme &&
      other.scenario == scenario;

  @override
  int get hashCode => Object.hash(enabled, offline, darkTheme, scenario);
}

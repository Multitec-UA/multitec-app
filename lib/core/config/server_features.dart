import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Actions the server can do for real today. The server sends them in
/// `/v1/me` as `features: {renew: true, ...}`; a missing key means the
/// action is off and the app hides its button. Demo data turns everything on.
enum ServerFeature {
  portal,
  cancel,
  resume,
  renew,
  join,
  seatRequest,
  seatCancel,
  seatResume,
  seatPortal,
  waitlist,
  minecraftAllow,
  rsvp,
  juntaDecide,

  /// Not an action: renewing keeps the days already paid (the member's
  /// renewal link starts the new year on the old expiry). Off means the
  /// renew screen must not promise it.
  renewKeepsDays;

  String get wireName => switch (this) {
    seatRequest => 'seat_request',
    seatCancel => 'seat_cancel',
    seatResume => 'seat_resume',
    seatPortal => 'seat_portal',
    minecraftAllow => 'minecraft_allow',
    juntaDecide => 'junta_decide',
    renewKeepsDays => 'renew_keeps_days',
    _ => name,
  };
}

class ServerFeatures extends ChangeNotifier {
  /// Everything on: demo data and tests.
  ServerFeatures.all() : _on = ServerFeature.values.toSet();

  /// Nothing on until the server says so: the real API.
  ServerFeatures.none() : _on = <ServerFeature>{};

  Set<ServerFeature> _on;

  bool allows(ServerFeature f) => _on.contains(f);

  /// Reads `features` from a `/v1/me` payload.
  void updateFromJson(Object? raw) {
    if (raw is! Map) return;
    final next = {
      for (final f in ServerFeature.values)
        if (raw[f.wireName] == true) f,
    };
    if (setEquals(next, _on)) return;
    _on = next;
    notifyListeners();
  }
}

/// Hands the app's [ServerFeatures] to the widgets below; they rebuild when
/// `/v1/me` changes it. Put once at the app root.
class ServerFeaturesScope extends InheritedNotifier<ServerFeatures> {
  const ServerFeaturesScope({
    required ServerFeatures features,
    required super.child,
    super.key,
  }) : super(notifier: features);
}

extension ServerFeaturesContext on BuildContext {
  /// True when the action may be shown. Without a [ServerFeaturesScope]
  /// above (widget tests that build screens directly) everything is allowed,
  /// like demo data.
  bool serverAllows(ServerFeature f) {
    final scope = dependOnInheritedWidgetOfExactType<ServerFeaturesScope>();
    return scope?.notifier?.allows(f) ?? true;
  }
}

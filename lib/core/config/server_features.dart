import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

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

/// True when the action may be shown. Without a registered store (widget
/// tests that build screens directly) everything is allowed, like demo data.
bool serverAllows(ServerFeature f) {
  final getIt = GetIt.instance;
  if (!getIt.isRegistered<ServerFeatures>()) return true;
  return getIt<ServerFeatures>().allows(f);
}

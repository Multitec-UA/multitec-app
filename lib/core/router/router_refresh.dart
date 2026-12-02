import 'dart:async';

import 'package:flutter/foundation.dart';

/// Adapts a stream (the auth status) to the `Listenable` go_router's
/// `refreshListenable` needs: each event re-runs the redirect.
class RouterRefresh extends ChangeNotifier {
  RouterRefresh(Stream<Object?> changes) {
    _sub = changes.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

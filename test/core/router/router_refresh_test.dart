import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/router/router_refresh.dart';

void main() {
  test('notifies the router on every auth change, until disposed', () async {
    final changes = StreamController<Object?>.broadcast();
    final refresh = RouterRefresh(changes.stream);
    var calls = 0;
    refresh.addListener(() => calls++);

    changes
      ..add('authenticated')
      ..add('unauthenticated');
    await Future<void>.delayed(Duration.zero);
    expect(calls, 2);

    refresh.dispose();
    changes.add('authenticated');
    await Future<void>.delayed(Duration.zero);
    expect(calls, 2);
    expect(changes.hasListener, isFalse);
    await changes.close();
  });
}

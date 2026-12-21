import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/config/server_features.dart';

import '../../helpers/mt_api_mock.dart';
import '../../helpers/pump_mt.dart';

void main() {
  Future<bool> allows(
    WidgetTester tester,
    ServerFeature f, {
    ServerFeatures? features,
  }) async {
    late bool allowed;
    final probe = Builder(
      builder: (context) {
        allowed = context.serverAllows(f);
        return const SizedBox.shrink();
      },
    );
    await tester.pumpWidget(
      features == null
          ? probe
          : ServerFeaturesScope(features: features, child: probe),
    );
    return allowed;
  }

  testWidgets('a feature the server has off is denied', (tester) async {
    final features = ServerFeatures.none()..updateFromJson({'cancel': true});
    expect(
      await allows(tester, ServerFeature.waitlist, features: features),
      isFalse,
    );
    expect(
      await allows(tester, ServerFeature.cancel, features: features),
      isTrue,
    );
  });

  testWidgets('without a store in the tree everything is allowed', (
    tester,
  ) async {
    expect(await allows(tester, ServerFeature.waitlist), isTrue);
  });

  testWidgets('a /v1/me update reaches the widgets that read it', (
    tester,
  ) async {
    final features = ServerFeatures.none();
    final seen = <bool>[];
    await tester.pumpWidget(
      ServerFeaturesScope(
        features: features,
        child: Builder(
          builder: (context) {
            seen.add(context.serverAllows(ServerFeature.renew));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    features.updateFromJson({'renew': true});
    await tester.pump();
    expect(seen, [false, true]);
  });
  group('ServerFeatures', () {
    test('reads the wire names and treats missing keys as off', () {
      final f = ServerFeatures.none()
        ..updateFromJson({
          'cancel': true,
          'seat_request': true,
          'waitlist': false,
          'renew_keeps_days': true,
        });
      expect(f.allows(ServerFeature.cancel), isTrue);
      expect(f.allows(ServerFeature.seatRequest), isTrue);
      expect(f.allows(ServerFeature.renewKeepsDays), isTrue);
      expect(f.allows(ServerFeature.waitlist), isFalse);
      expect(f.allows(ServerFeature.portal), isFalse);
    });

    Future<bool> allows(
      WidgetTester tester,
      ServerFeature f, {
      ServerFeatures? features,
    }) async {
      late bool allowed;
      final probe = Builder(
        builder: (context) {
          allowed = context.serverAllows(f);
          return const SizedBox.shrink();
        },
      );
      await tester.pumpWidget(
        features == null
            ? probe
            : ServerFeaturesScope(features: features, child: probe),
      );
      return allowed;
    }

    testWidgets('without a store everything is allowed (demo and old tests)', (
      tester,
    ) async {
      expect(await allows(tester, ServerFeature.waitlist), isTrue);
    });

    testWidgets('the real API starts with nothing allowed', (tester) async {
      expect(
        await allows(
          tester,
          ServerFeature.cancel,
          features: ServerFeatures.none(),
        ),
        isFalse,
      );
    });

    test('/v1/me updates the store', () async {
      final features = ServerFeatures.none();
      final repo = httpSubscriptionsRepository(
        apiWith({
          '/v1/me': {
            'role': 'socio',
            'features': {'portal': true},
          },
        }),
        () => testNow,
        features: features,
      );
      await repo.getProfile();
      expect(features.allows(ServerFeature.portal), isTrue);
      expect(features.allows(ServerFeature.cancel), isFalse);
    });
  });
}

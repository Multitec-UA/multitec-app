import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/config/server_features.dart';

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
}

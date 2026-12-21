import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

import '../../../../helpers/sized_app.dart';

/// Pumps [child] under a MediaQuery with the two motion settings: "Remove
/// animations" (Android, disableAnimations) and "Reduce motion" (iOS,
/// reduceMotion, readable since Flutter 3.50).
Future<void> pumpWithMotion(
  WidgetTester tester,
  Widget child, {
  bool disableAnimations = false,
  bool reduceMotion = false,
}) => pumpInApp(
  tester,
  Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: disableAnimations,
          reduceMotion: reduceMotion,
        ),
        child: child,
      ),
    ),
  ),
);

void main() {
  group('MtMotion.of', () {
    Future<Duration> durationWith(
      WidgetTester tester, {
      bool disableAnimations = false,
      bool reduceMotion = false,
    }) async {
      late Duration duration;
      await pumpWithMotion(
        tester,
        Builder(
          builder: (context) {
            duration = MtMotion.of(context);
            return const SizedBox();
          },
        ),
        disableAnimations: disableAnimations,
        reduceMotion: reduceMotion,
      );
      return duration;
    }

    testWidgets('is 160 ms by default', (tester) async {
      expect(await durationWith(tester), MtMotion.dur);
    });

    testWidgets('is zero when animations are disabled', (tester) async {
      expect(
        await durationWith(tester, disableAnimations: true),
        Duration.zero,
      );
    });

    testWidgets('is zero when the user asks for reduced motion', (
      tester,
    ) async {
      expect(await durationWith(tester, reduceMotion: true), Duration.zero);
    });
  });

  group('MtSkeleton', () {
    const skeleton = MtSkeleton(height: 40, radius: 8);

    testWidgets('pulses by default', (tester) async {
      await pumpWithMotion(tester, skeleton);
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('holds still when animations are disabled', (tester) async {
      await pumpWithMotion(tester, skeleton, disableAnimations: true);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('holds still when the user asks for reduced motion', (
      tester,
    ) async {
      await pumpWithMotion(tester, skeleton, reduceMotion: true);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}

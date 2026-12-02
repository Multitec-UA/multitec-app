import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_cubit.dart';
import 'package:multitec_app/features/junta/presentation/screens/junta_screen.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_band_surface.dart';

import '../../../../helpers/pump_mt.dart';
import '../../../../helpers/sized_app.dart';

double _lum(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double contrast(Color a, Color b) {
  final x = _lum(a);
  final y = _lum(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  // R4-desktop 1: the hovered band button had a 1.34 : 1 label.
  group('hover keeps the label readable (WCAG 4.5 : 1)', () {
    for (final b in Brightness.values) {
      test('page, ${b.name}', () {
        final c = MtColors.of(b);
        expect(contrast(c.accentHover, c.onAccent), greaterThanOrEqualTo(4.5));
      });
      test('Claude band, ${b.name}', () {
        final c = MtBandTheme.colors(b);
        expect(contrast(c.accentHover, c.onAccent), greaterThanOrEqualTo(4.5));
      });
    }
  });

  // R5-desktop 1: in dark the sunken grey was the card colour.
  group('dark: sunken fills differ from the card', () {
    testWidgets('Junta bar track', (tester) async {
      final kit = TestKit(DemoScenario.junta);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final cubit = JuntaCubit(DemoJuntaRepo(), DemoLinksRepo(), testClock);
      addTearDown(cubit.close);
      await cubit.load();
      size(tester, 1440, 1400);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: cubit),
            BlocProvider.value(value: kit.subscriptions),
          ],
          child: app(
            const Scaffold(body: JuntaScreen(clock: testClock)),
            theme: themeDark,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final bar = find.byWidgetPredicate((w) => w is ColoredBox);
      final parts = bar
          .evaluate()
          .where((e) => tester.getSize(find.byWidget(e.widget)).height == 8)
          .map((e) => (e.widget as ColoredBox).color)
          .toList();
      expect(parts, contains(MtColors.dark.accent));
      final track = parts.where((c) => c != MtColors.dark.accent).toList();
      expect(track, isNotEmpty);
      for (final c in track) {
        expect(c, isNot(MtColors.dark.inkRaised));
      }
    });

    testWidgets('line button hover', (tester) async {
      size(tester, 1440, 900);
      await tester.pumpWidget(
        app(
          Scaffold(
            body: Center(
              child: MtBtn(
                label: 'Ver',
                kind: MtBtnKind.line,
                onPressed: () {},
              ),
            ),
          ),
          theme: themeDark,
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Ver')));
      await tester.pumpAndSettle();
      final m = tester.widget<Material>(
        find.descendant(
          of: find.byType(MtBtn),
          matching: find.byType(Material),
        ),
      );
      expect(m.color, isNot(MtColors.dark.inkRaised));
      expect(m.color, isNot(Colors.transparent));
    });

    test('light keeps its value', () {
      expect(MtColors.light.sunkenFill, MtColors.light.inkSunken);
      expect(MtColors.dark.inkSunken, MtPalette.gris5);
    });
  });

  // R6-desktop 3: the dark Junta track was Gris 4 at 40 % (1.31 : 1), not
  // Gris 4 as in mockup 05 (2.09 : 1).
  for (final (name, theme, track) in [
    ('dark', themeDark, MtPalette.gris4),
    ('light', themeLight, MtColors.light.sunkenFill),
  ]) {
    testWidgets('Junta bar track in $name', (tester) async {
      final kit = TestKit(DemoScenario.junta);
      addTearDown(kit.dispose);
      await kit.subscriptions.load();
      final cubit = JuntaCubit(DemoJuntaRepo(), DemoLinksRepo(), testClock);
      addTearDown(cubit.close);
      await cubit.load();
      size(tester, 1440, 1400);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: cubit),
            BlocProvider.value(value: kit.subscriptions),
          ],
          child: app(
            const Scaffold(body: JuntaScreen(clock: testClock)),
            theme: theme,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final accent = theme.brightness == Brightness.dark
          ? MtColors.dark.accent
          : MtColors.light.accent;
      final parts = find
          .byWidgetPredicate((w) => w is ColoredBox)
          .evaluate()
          .where((e) => tester.getSize(find.byWidget(e.widget)).height == 8)
          .map((e) => (e.widget as ColoredBox).color)
          .where((c) => c != accent)
          .toList();
      expect(parts, isNotEmpty);
      for (final c in parts) {
        expect(c, track);
      }
    });
  }
}

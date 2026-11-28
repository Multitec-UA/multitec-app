import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';

import '../../../helpers/pump_mt.dart';

void main() {
  testWidgets('nav bar shows every label and a 44 px tap target each', (
    tester,
  ) async {
    var tapped = -1;
    await tester.pumpMt(
      Scaffold(
        bottomNavigationBar: MtNavBar(
          current: 0,
          onTap: (i) => tapped = i,
          items: const [
            MtNavItem(
              label: 'Planes',
              icon: Icons.hexagon_outlined,
              activeIcon: Icons.hexagon,
            ),
            MtNavItem(
              label: 'Agenda',
              icon: Icons.event_outlined,
              activeIcon: Icons.event,
            ),
            MtNavItem(
              label: 'Yo',
              icon: Icons.person_outline,
              activeIcon: Icons.person,
            ),
          ],
        ),
      ),
    );
    for (final l in ['Planes', 'Agenda', 'Yo']) {
      expect(find.text(l), findsOneWidget);
    }
    final box = tester.getSize(find.byType(InkWell).first);
    expect(box.height, greaterThanOrEqualTo(44));
    expect(box.width, greaterThanOrEqualTo(44));
    await tester.tap(find.text('Agenda'));
    expect(tapped, 1);
  });

  testWidgets('subscription card buttons are at least 44 px tall', (
    tester,
  ) async {
    await tester.pumpMt(
      Scaffold(
        body: MtSubscriptionCard(
          kicker: 'Cuota',
          statusLabel: 'Pagada',
          headline: 'Pagada hasta el 24 jun 2027.',
          primary: MtCardAction(label: 'Gestionar', onPressed: () {}),
          secondary: MtCardAction(label: 'Pagos', onPressed: () {}),
        ),
      ),
    );
    for (final b in [
      find.widgetWithText(FilledButton, 'Gestionar'),
      find.widgetWithText(OutlinedButton, 'Pagos'),
    ]) {
      expect(tester.getSize(b).height, greaterThanOrEqualTo(44));
    }
  });

  test('year strip marks the month that contains today', () {
    final end = DateTime(2027, 6, 24);
    expect(MtYearHexStrip.indexFor(DateTime(2026, 11, 20), end), 5);
    expect(MtYearHexStrip.indexFor(DateTime(2026, 6, 24), end), 0);
    expect(MtYearHexStrip.indexFor(DateTime(2027, 6, 23), end), 11);
    expect(MtYearHexStrip.indexFor(DateTime(2028, 1, 1), end), 12);
  });

  testWidgets('tick strip draws one tick per day', (tester) async {
    await tester.pumpMt(
      const Scaffold(body: MtTickStrip(total: 30, remaining: 8)),
    );
    expect(
      find.descendant(
        of: find.byType(MtTickStrip),
        matching: find.byType(DecoratedBox),
      ),
      findsNWidgets(30),
    );
  });

  testWidgets('offline banner says how old the data is', (tester) async {
    await tester.pumpMt(
      Scaffold(
        body: MtOfflineBanner(age: const Duration(minutes: 7), onRetry: () {}),
      ),
    );
    expect(find.textContaining('7 min'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('price card shows the struck list price and today amount', (
    tester,
  ) async {
    await tester.pumpMt(
      const Scaffold(
        body: MtPriceCard(
          heading: 'Modalidad Standard',
          rows: [
            MtPriceRow(label: 'Precio público', value: '90 €', struck: true),
          ],
          highlightLabel: 'Pagas hoy',
          highlightValue: '12,00 €',
        ),
      ),
    );
    expect(find.text('12,00 €'), findsOneWidget);
    final struck = tester.widget<Text>(find.text('90 €'));
    expect(struck.style?.decoration, TextDecoration.lineThrough);
  });
}

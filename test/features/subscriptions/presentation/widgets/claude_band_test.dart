import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_band_actions.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_nav.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude/claude_sell.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';

import '../../../../helpers/pump_context.dart';
import '../../../../helpers/pump_mt.dart';

void main() {
  testWidgets('one account but no espacio left: no "one in each" claim', (
    tester,
  ) async {
    final one = DemoClaudeAccounts(
      DemoClaude.premium,
    ).build(testNow).toDomain();
    final blocked = ClaudeAccounts(
      accounts: one.accounts,
      monthTotalCents: one.monthTotalCents,
      upcoming: one.upcoming,
      addBlocked: ClaudeAddBlocked.allWorkspacesTaken,
    );
    await tester.pumpMt(
      SingleChildScrollView(
        child: ClaudeBand(claude: blocked, nav: ClaudeNav.none()),
      ),
    );
    expect(find.text('Añadir cuenta'), findsNothing);
    expect(find.textContaining('Ya estás en todos los espacios'), findsOne);
    expect(
      find.textContaining('Tienes una cuenta en cada espacio'),
      findsNothing,
    );
  });

  // R2-5: "Añadir cuenta" never wraps; the buttons stack when it would.
  testWidgets('band buttons stack when "Añadir cuenta" cannot fit', (
    tester,
  ) async {
    final c = DemoClaudeAccounts(DemoClaude.premium).build(testNow).toDomain();
    Future<void> pump() => tester.pumpMt(
      Scaffold(
        body: ClaudeBandActions(claude: c, nav: ClaudeNav.none()),
      ),
    );
    expect(c.canAdd, isTrue);
    await pump();
    final manage = tester.getRect(find.text('Gestionar'));
    final add = tester.getRect(find.text('Añadir cuenta'));
    expect(add.top, greaterThan(manage.bottom));
    // One line: the label is as tall as one line of 16 px text.
    expect(add.height, lessThan(24));
    tester.view.physicalSize = const Size(800 * 3, 844 * 3);
    await tester.pump();
    expect(
      tester.getRect(find.text('Añadir cuenta')).top,
      tester.getRect(find.text('Gestionar')).top,
    );
  });

  // R2-6: no promised notice without a waitlist; one clean sentence.
  group('programme full', () {
    const full = ClaudeAccounts(
      accounts: [],
      addBlocked: ClaudeAddBlocked.programmeFull,
      capacityFree: 0,
      capacityTotal: 150,
    );

    testWidgets('waitlist off: no notice promised, no button', (tester) async {
      await tester.pumpMt(
        ServerFeaturesScope(
          features: ServerFeatures.none(),
          child: Scaffold(
            body: ClaudeSell(
              claude: full,
              nav: ClaudeNav(
                manage: () {},
                choose: () {},
                add: () {},
                portal: (_) {},
                waitlist: () {},
              ),
            ),
          ),
        ),
      );
      expect(find.textContaining('Vuelve a mirar más adelante'), findsOne);
      expect(find.textContaining('Recibes un aviso'), findsNothing);
      expect(find.text('Avisarme'), findsNothing);
    });

    testWidgets('the add note is one sentence with a full stop', (
      tester,
    ) async {
      late String? note;
      await withContext(tester, (context) {
        note = claudeAddBlockedNote(context, full);
      });
      expect(note, 'No quedan cuentas libres ahora.');
    });
  });
}

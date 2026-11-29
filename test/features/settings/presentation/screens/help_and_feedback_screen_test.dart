import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/features/settings/presentation/screens/help_and_feedback_screen.dart';

import '../../../../helpers/pump_mt.dart';

Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/core/l10n/arb/app_$lang.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  test('feedback goes to the association, never a personal address', () {
    expect(feedbackEmail, 'direccion@multitecua.com');
    final uri = feedbackMailUri(subject: 'Asunto', body: 'Línea 1\nLínea 2');
    expect(uri.scheme, 'mailto');
    expect(uri.path, 'direccion@multitecua.com');
    expect(uri.toString(), isNot(contains('gmail')));
    expect(uri.toString(), contains('subject=Asunto'));
    expect(uri.toString(), contains('L%C3%ADnea%201%0AL%C3%ADnea%202'));
  });

  testWidgets('only the bug report entry, no coffee invitation', (
    tester,
  ) async {
    tester.usePhoneSurface();
    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: themeLight,
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const HelpAndFeedbackScreen(),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.bug_report_rounded), findsOneWidget);
    expect(find.byIcon(Icons.coffee), findsNothing);
    expect(find.textContaining('café'), findsNothing);
    expect(find.text('Reportar un error o sugerir una idea'), findsOneWidget);
  });

  test('the coffee strings are gone and the template is clean', () {
    for (final lang in ['es', 'en']) {
      final arb = _arb(lang);
      expect(
        arb.keys.where((k) => k.contains('contactDeveloper')),
        isEmpty,
        reason: lang,
      );
      final body = arb['reportBugEmailBody'] as String;
      expect(body, isNot(contains('[')), reason: lang);
      expect(body, isNot(contains('—')), reason: lang);
      expect(body, isNot(contains(' \n')), reason: lang);
    }
    expect(_arb('es')['reportBugEmailBody'], isNot(contains('problem ')));
    expect(_arb('es')['reportBugEmailBody'], isNot(contains('problem]')));
  });
}

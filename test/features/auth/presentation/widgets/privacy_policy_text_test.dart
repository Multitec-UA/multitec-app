import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/features/auth/presentation/widgets/privacy_policy_text.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
  // M-11: no link to an unrelated site while Multitec has no privacy page.
  testWidgets('no privacy link without a real page', (tester) async {
    await tester.pumpMt(const Scaffold(body: PrivacyPolicyText()));
    expect(find.byType(RichText), findsNothing);
    await tester.pumpMt(
      const Scaffold(body: PrivacyPolicyText(url: 'https://example.org/p')),
    );
    expect(
      find.textContaining('política de privacidad', findRichText: true),
      findsOneWidget,
    );
  });
}

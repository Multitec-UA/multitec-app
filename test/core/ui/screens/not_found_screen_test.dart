import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/ui/screens/not_found_screen.dart';

import '../../../helpers/pump_mt.dart';

void main() {
  testWidgets('the 404 page comes from l10n', (tester) async {
    await tester.pumpMt(const NotFoundScreen());
    expect(find.text('Página no encontrada'), findsOneWidget);
    expect(find.text('Ir al inicio'), findsOneWidget);
  });
}

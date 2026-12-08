import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // R3-design 4 and R3-functional 4: copy that says what is there.
  group('copy', () {
    Map<String, dynamic> arb(String lang) =>
        jsonDecode(File('lib/core/l10n/arb/app_$lang.arb').readAsStringSync())
            as Map<String, dynamic>;

    test('the phone sign-in says "cuentas de Claude", never "asiento"', () {
      expect(
        arb('es')['signInWelcomeDescription'],
        contains('cuentas de Claude'),
      );
      expect(arb('es')['signInWelcomeDescription'], isNot(contains('asiento')));
      expect(
        arb('en')['signInWelcomeDescription'],
        contains('Claude accounts'),
      );
      expect(arb('en')['signInWelcomeDescription'], isNot(contains('seat')));
    });

    test('the Drive row names the member own Drive, which it opens', () {
      final doc =
          jsonDecode(File('server/app/data/links.json').readAsStringSync())
              as Map<String, dynamic>;
      final links = doc['links'] as List<dynamic>;
      final drive = links.firstWhere((l) => (l as Map)['id'] == 'drive') as Map;
      expect(drive['url'], 'https://drive.google.com/drive/my-drive');
      for (final text in [
        drive['title'],
        drive['description'],
        arb('es')['svDriveTitle'],
        arb('es')['svDriveSub'],
      ]) {
        expect(text, isNot(contains('asociación')));
        expect(text, isNot(contains('Multitec')));
      }
      expect(arb('es')['svDriveTitle'], 'Tu Drive');
      expect(arb('en')['svDriveTitle'], 'Your Drive');
    });
  });
}

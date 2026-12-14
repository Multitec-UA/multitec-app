import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/auth/data/datasources/iap_auth_datasource.dart';

void main() {
  group('IAP sign-in on the web', () {
    test('always signed in, no token, sign out goes to IAP', () async {
      Uri? opened;
      final signOut = Uri.parse(
        'https://app.example.test/_gcp_iap/clear_login_cookie',
      );
      final ds = IapAuthDataSource(
        signOutUrl: signOut,
        openSelf: (u) async {
          opened = u;
          return true;
        },
      );
      expect(ds.currentUser(), isNotNull);
      expect(ds.devicePhoto(), isNull);
      expect(await ds.getIdTokenOnce(), isNull);
      await ds.signOut();
      expect(opened, signOut);
    });
  });
}

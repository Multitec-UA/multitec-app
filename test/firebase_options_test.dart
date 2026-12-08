// S-8 (2026-11-30): the release APK could not sign in. Firebase had linked the
// Android app to the project's old Static Maps debug key, so Identity Toolkit
// answered 403 "Requests from this Android client application com.multitec.app
// are blocked". The app now has its own key (multitec-terrafrom,
// google_apikeys_key.firebase_android). These checks keep the two copies of the
// Android config in step with each other and with the upload certificate.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/firebase_options.dart';

const _uploadKeySha1 = 'bdf17c396f8f13576a1c51c94c9880a805d36e46';
const _oldMapsDebugKeyPrefix = 'AIzaSyCwZb';

void main() {
  final json =
      jsonDecode(File('android/app/google-services.json').readAsStringSync())
          as Map<String, dynamic>;
  final client = (json['client'] as List).cast<Map<String, dynamic>>().single;
  final info = client['client_info'] as Map<String, dynamic>;
  final key =
      ((client['api_key'] as List).single
              as Map<String, dynamic>)['current_key']
          as String;

  test('google-services.json and DefaultFirebaseOptions.android agree', () {
    const android = DefaultFirebaseOptions.android;
    expect(android.apiKey, key);
    expect(android.appId, info['mobilesdk_app_id']);
    expect(
      android.projectId,
      (json['project_info'] as Map<String, dynamic>)['project_id'],
    );
  });

  test('the Android key is not the old Static Maps debug key', () {
    expect(key.startsWith(_oldMapsDebugKeyPrefix), isFalse);
  });

  test('the config carries an Android OAuth client for the upload key', () {
    final oauth = (client['oauth_client'] as List).cast<Map<String, dynamic>>();
    final androidClients = oauth.where((c) => c['client_type'] == 1).toList();
    expect(androidClients, isNotEmpty);
    expect(
      androidClients.map(
        (c) => (c['android_info'] as Map<String, dynamic>)['certificate_hash'],
      ),
      contains(_uploadKeySha1),
    );
  });
}

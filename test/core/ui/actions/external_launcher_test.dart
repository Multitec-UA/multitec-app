import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/actions/external_launcher.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher/url_launcher.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/link.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../../helpers/pump_mt.dart';

class _FakeLauncher extends UrlLauncherPlatform
    with MockPlatformInterfaceMixin {
  final calls = <(String, LaunchOptions)>[];
  bool result = true;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    calls.add((url, options));
    return result;
  }
}

void main() {
  group('externalLaunch', () {
    final links = {
      'mailto:direccion@multitecua.com': '_top',
      'tel:+34600000000': '_top',
      'https://discord.gg/abc': null,
      'https://chat.google.com/': null,
      'https://mail.google.com/': null,
      'https://calendar.google.com/calendar/render?action=TEMPLATE': null,
      'https://drive.google.com/drive/my-drive': null,
      'https://maps.google.com/?q=EPS': null,
      'https://t.me/multitec': null,
      'https://wa.me/34600000000': null,
    };

    test('phone: every link goes to the apps, never in-app', () {
      for (final url in links.keys) {
        final how = externalLaunch(Uri.parse(url), web: false);
        expect(how.mode, LaunchMode.externalApplication, reason: url);
        expect(how.windowName, isNull, reason: url);
      }
    });

    test('web: mail and phone links stay in the tab, https opens a tab', () {
      links.forEach((url, window) {
        final how = externalLaunch(Uri.parse(url), web: true);
        expect(how.mode, LaunchMode.externalApplication, reason: url);
        expect(how.windowName, window, reason: url);
      });
    });
  });

  group('openExternal', () {
    late UrlLauncherPlatform saved;
    late _FakeLauncher fake;
    setUp(() {
      saved = UrlLauncherPlatform.instance;
      fake = _FakeLauncher();
      UrlLauncherPlatform.instance = fake;
    });
    tearDown(() => UrlLauncherPlatform.instance = saved);

    Future<BuildContext> pumpContext(WidgetTester tester) async {
      late BuildContext ctx;
      await tester.pumpMt(
        Scaffold(
          body: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
        ),
      );
      return ctx;
    }

    testWidgets('hands the link to the system as an external app', (
      tester,
    ) async {
      final ctx = await pumpContext(tester);
      await openExternal(ctx, Uri.parse('https://discord.gg/abc'));
      expect(fake.calls.single.$1, 'https://discord.gg/abc');
      expect(
        fake.calls.single.$2.mode,
        PreferredLaunchMode.externalApplication,
      );
      await tester.pump();
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('says so when nothing can open the link', (tester) async {
      final ctx = await pumpContext(tester);
      fake.result = false;
      await openExternal(ctx, Uri.parse('mailto:direccion@multitecua.com'));
      await tester.pump();
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  test('no screen calls launchUrl by itself (one way out for links)', () {
    final offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where(
          (f) =>
              !f.path.endsWith('external_launcher.dart') &&
              // Signing out of IAP replaces the page on purpose.
              !f.path.endsWith('iap_auth_datasource.dart'),
        )
        .where((f) => f.readAsStringSync().contains('launchUrl('))
        .map((f) => f.path)
        .toList();
    expect(offenders, isEmpty);
  });

  test('Android declares the intents it hands links to', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    expect(manifest, contains('<queries>'));
    for (final scheme in ['https', 'mailto', 'tel', 'geo']) {
      expect(manifest, contains('android:scheme="$scheme"'), reason: scheme);
    }
  });

  // M-14: on Android, "Correo" opens the Gmail app; the web page otherwise.
  group('Gmail', () {
    test('only mail.google.com on Android goes to Gmail', () {
      final mail = Uri.parse('https://mail.google.com/');
      expect(
        ownerAppOf(mail, web: false, platform: TargetPlatform.android),
        'com.google.android.gm',
      );
      expect(
        ownerAppOf(mail, web: true, platform: TargetPlatform.android),
        isNull,
      );
      expect(
        ownerAppOf(mail, web: false, platform: TargetPlatform.iOS),
        isNull,
      );
      expect(
        ownerAppOf(
          Uri.parse('https://drive.google.com/'),
          web: false,
          platform: TargetPlatform.android,
        ),
        isNull,
      );
    });

    test('asks Android for the Gmail app first', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(appsChannel, (call) async {
            calls.add(call);
            return true;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(appsChannel, null),
      );
      expect(
        await launchExternal(Uri.parse('https://mail.google.com/')),
        isTrue,
      );
      expect(calls.single.method, 'openApp');
      expect(calls.single.arguments, {'package': 'com.google.android.gm'});
    });
  });
}

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/config/demo_options.dart';
import 'package:multitec_app/core/router/app_router.dart';
import 'package:multitec_app/core/router/desktop_detail_frame.dart';
import 'package:multitec_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:multitec_app/features/auth/domain/services/auth_service.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/cancel_fee_screen.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  group('router', () {
    test('path aliases, trailing slash and old hash links', () {
      expect(normalizeLocation(Uri.parse('/')), '/planes');
      expect(normalizeLocation(Uri.parse('/fee/manage')), '/fee');
      expect(normalizeLocation(Uri.parse('/seat/cancel/')), '/seat/cancel');
      expect(normalizeLocation(Uri.parse('/agenda')), isNull);
      expect(
        normalizeLocation(Uri.parse('/'), legacyHash: '/seat/cancel'),
        '/seat/cancel',
      );
    });

    // S2: a notice opens from its address alone (reload, deep link), like
    // an event; nothing rides in `extra`.
    test('/notice/<id> resolves without extra; bare /notice does not', () {
      final router = createAppRouter(
        authService: AuthService(_MockAuthRepository()),
        clock: DateTime.now,
      );
      addTearDown(router.dispose);
      final config = router.configuration;

      final notice = config.findMatch(Uri.parse('/notice/an-2'));
      expect(notice.isError, isFalse);
      expect(notice.extra, isNull);
      expect(notice.pathParameters, {'id': 'an-2'});
      expect(notice.last.route, isA<GoRoute>());
      expect(notice.last.route.name, AppRoute.notice.name);

      // Like a bare /event: an unknown address, which opens Planes.
      expect(config.findMatch(Uri.parse('/notice')).isError, isTrue);
      expect(config.findMatch(Uri.parse('/event')).isError, isTrue);
    });
  });

  // S3: `?step=` opens the fee cancellation at a step, only when bootstrap
  // passed demo options (a demo build).
  group('/fee/cancel ?step=', () {
    Future<CancelFeeScreen> screenAt(
      WidgetTester tester,
      String location, {
      DemoOptions? demo,
    }) async {
      final router = demo == null
          ? createAppRouter(
              authService: AuthService(_MockAuthRepository()),
              clock: DateTime.now,
            )
          : createAppRouter(
              authService: AuthService(_MockAuthRepository()),
              clock: DateTime.now,
              demo: demo,
            );
      addTearDown(router.dispose);
      final uri = Uri.parse(location);
      final route = router.configuration.findMatch(uri).last.route;
      expect(route.name, AppRoute.feeCancel.name);
      await tester.pumpWidget(const SizedBox());
      final context = tester.element(find.byType(SizedBox));
      final page =
          route.pageBuilder!(
                context,
                GoRouterState(
                  router.configuration,
                  uri: uri,
                  matchedLocation: uri.path,
                  fullPath: route.path,
                  pathParameters: const {},
                  pageKey: const ValueKey('cancel'),
                ),
              )
              as MtDetailPage<void>;
      final frame = page.child as DesktopDetailFrame;
      final provider = frame.child as BlocProvider;
      return provider.child! as CancelFeeScreen;
    }

    testWidgets('demo, step=done: second step, confirms by itself', (
      tester,
    ) async {
      final screen = await screenAt(
        tester,
        '/fee/cancel?step=done',
        demo: const DemoOptions(enabled: true),
      );
      expect(screen.initialStep, 1);
      expect(screen.autoConfirm, isTrue);
    });

    testWidgets('demo, step=2: second step, waits for the member', (
      tester,
    ) async {
      final screen = await screenAt(
        tester,
        '/fee/cancel?step=2',
        demo: const DemoOptions(enabled: true),
      );
      expect(screen.initialStep, 1);
      expect(screen.autoConfirm, isFalse);
    });

    testWidgets('no demo options: step=done is ignored', (tester) async {
      final screen = await screenAt(tester, '/fee/cancel?step=done');
      expect(screen.initialStep, 0);
      expect(screen.autoConfirm, isFalse);
    });

    testWidgets('DemoOptions.off: step=done is ignored', (tester) async {
      final screen = await screenAt(
        tester,
        '/fee/cancel?step=done',
        demo: DemoOptions.off,
      );
      expect(screen.initialStep, 0);
      expect(screen.autoConfirm, isFalse);
    });
  });
}

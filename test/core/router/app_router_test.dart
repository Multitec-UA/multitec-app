import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/router/app_router.dart';
import 'package:multitec_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:multitec_app/features/auth/domain/services/auth_service.dart';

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
}

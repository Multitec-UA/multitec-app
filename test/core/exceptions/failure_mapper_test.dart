import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/exceptions/app_exception.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/failure_localization.dart';
import 'package:multitec_app/core/exceptions/failure_mapper.dart';

import '../../helpers/not_member_api.dart';
import '../../helpers/pump_mt.dart';

void main() {
  group('FailureMapper', () {
    late FailureMapper mapper;

    setUp(() {
      mapper = const FailureMapper();
    });

    group('DioException mapping', () {
      test('maps cancel to GenericFailure', () {
        final exception = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.cancel,
        );

        final result = mapper.map(exception);

        expect(result, isA<GenericFailure>());
        expect(result.code, 'request_cancelled');
      });

      test('maps timeout exceptions to TimeoutFailure', () {
        final timeoutTypes = [
          DioExceptionType.connectionTimeout,
          DioExceptionType.sendTimeout,
          DioExceptionType.receiveTimeout,
        ];

        for (final type in timeoutTypes) {
          final exception = DioException(
            requestOptions: RequestOptions(path: '/test'),
            type: type,
          );

          final result = mapper.map(exception);

          expect(result, isA<TimeoutFailure>());
          expect(result.code, 'timeout');
        }
      });

      test('maps badCertificate to NetworkFailure', () {
        final exception = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.badCertificate,
        );

        final result = mapper.map(exception);

        expect(result, isA<NetworkFailure>());
        expect(result.code, 'bad_certificate');
      });

      test('maps connectionError to NetworkFailure', () {
        final exception = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionError,
        );

        final result = mapper.map(exception);

        expect(result, isA<NetworkFailure>());
        expect(result.code, 'connection_error');
      });

      test('maps badResponse to GenericFailure with status code', () {
        final exception = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: 404,
          ),
        );

        final result = mapper.map(exception);

        expect(result, isA<GenericFailure>());
        expect(result.code, 'http_404');
      });
    });

    group('FirebaseAuthException mapping', () {
      test('password-account codes are generic Firebase failures', () {
        // Google sign-in never produces them: no failure type of their own.
        for (final code in [
          'email-already-in-use',
          'weak-password',
          'wrong-password',
        ]) {
          final result = mapper.map(FirebaseAuthException(code: code));

          expect(result, isA<GenericFailure>());
          expect(result.code, 'firebase_auth_error_$code');
        }
      });

      test('maps invalid credentials to InvalidCredentialsFailure', () {
        final codes = ['invalid-credential', 'invalid-email', 'user-disabled'];

        for (final code in codes) {
          final exception = FirebaseAuthException(code: code);
          final result = mapper.map(exception);

          expect(result, isA<InvalidCredentialsFailure>());
          expect(result.code, 'invalid_credentials');
        }
      });

      test('maps user-not-found to UserNotFoundFailure', () {
        final exception = FirebaseAuthException(code: 'user-not-found');

        final result = mapper.map(exception);

        expect(result, isA<UserNotFoundFailure>());
        expect(result.code, 'user_not_found');
      });
    });

    group('Network exceptions mapping', () {
      test('maps SocketException to NetworkFailure', () {
        const exception = SocketException('Connection failed');

        final result = mapper.map(exception);

        expect(result, isA<NetworkFailure>());
        expect(result.code, 'network_error');
      });

      test('maps TimeoutException to TimeoutFailure', () {
        final exception = TimeoutException('Request timeout');

        final result = mapper.map(exception);

        expect(result, isA<TimeoutFailure>());
        expect(result.code, 'timeout');
      });
    });

    group('PlatformException mapping', () {
      test('maps a platform error to UnknownFailure', () {
        // The app asks for no permission or location: no type for them.
        for (final code in ['PERMISSION_DENIED', 'LOCATION_UNAVAILABLE']) {
          final result = mapper.map(PlatformException(code: code));

          expect(result, isA<UnknownFailure>());
          expect(result.code, 'unknown');
        }
      });
    });

    group('App exceptions mapping', () {
      test('maps AuthDomainNotAllowedException to AppFailure', () {
        final exception = AuthDomainNotAllowedException();

        final result = mapper.map(exception);

        expect(result, isA<AppFailure>());
        expect(result.code, 'domain-not-allowed');
      });
    });

    group('Generic exceptions mapping', () {
      test('maps FormatException to GenericFailure', () {
        const exception = FormatException('Invalid format');

        final result = mapper.map(exception);

        expect(result, isA<GenericFailure>());
        expect(result.code, 'format_error');
      });

      test('maps unknown exception to UnknownFailure', () {
        final exception = Exception('Unknown error');

        final result = mapper.map(exception);

        expect(result, isA<UnknownFailure>());
        expect(result.code, 'unknown');
      });
    });
  });

  // Other personal paths (events, links...) keep their error card; it says
  // what is going on instead of "Prohibido".
  testWidgets('the error card explains not_member', (tester) async {
    final failure = const FailureMapper().map(refused('/v1/events'));
    expect(failure, isA<GenericFailure>());
    expect(failure.code, 'http_403:not_member');
    late String es;
    late String en;
    Widget probe(void Function(String) out, [Failure? f]) => Builder(
      builder: (context) {
        out((f ?? failure).toLocalizedMessage(context));
        return const SizedBox();
      },
    );
    await tester.pumpMt(probe((s) => es = s));
    await tester.pumpMt(probe((s) => en = s), locale: const Locale('en'));
    expect(es, startsWith('Tu cuenta todavía no figura como socia'));
    expect(en, startsWith("Your account is not on Multitec's member list"));
    final other = const FailureMapper().map(
      refused('/v1/events', code: 'forbidden'),
    );
    late String plain;
    await tester.pumpMt(probe((s) => plain = s, other));
    expect(plain, 'Prohibido.');
  });

  group('server error codes', () {
    test('ride after the status', () {
      final f = const FailureMapper().map(
        DioException(
          type: DioExceptionType.badResponse,
          requestOptions: RequestOptions(path: '/v1/membership/renew'),
          response: Response<dynamic>(
            statusCode: 409,
            data: {'code': 'resume_instead'},
            requestOptions: RequestOptions(path: '/v1/membership/renew'),
          ),
        ),
      );
      expect(f, isA<GenericFailure>());
      expect(f.code, 'http_409:resume_instead');
    });
  });
}

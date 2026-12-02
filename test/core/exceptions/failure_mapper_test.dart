import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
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
      test('maps email-already-in-use to EmailAlreadyInUseFailure', () {
        final exception = FirebaseAuthException(code: 'email-already-in-use');

        final result = mapper.map(exception);

        expect(result, isA<EmailAlreadyInUseFailure>());
        expect(result.code, 'email_already_in_use');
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

      test('maps weak-password to WeakPasswordFailure', () {
        final exception = FirebaseAuthException(code: 'weak-password');

        final result = mapper.map(exception);

        expect(result, isA<WeakPasswordFailure>());
        expect(result.code, 'weak_password');
      });

      test('maps user-not-found to UserNotFoundFailure', () {
        final exception = FirebaseAuthException(code: 'user-not-found');

        final result = mapper.map(exception);

        expect(result, isA<UserNotFoundFailure>());
        expect(result.code, 'user_not_found');
      });

      test('maps wrong-password to WrongPasswordFailure', () {
        final exception = FirebaseAuthException(code: 'wrong-password');

        final result = mapper.map(exception);

        expect(result, isA<WrongPasswordFailure>());
        expect(result.code, 'wrong_password');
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
      test('maps permission denied to PermissionFailure', () {
        final exception = PlatformException(code: 'PERMISSION_DENIED');

        final result = mapper.map(exception);

        expect(result, isA<PermissionFailure>());
        expect(result.code, 'permission_denied');
      });

      test('maps location error to LocationFailure', () {
        final exception = PlatformException(code: 'LOCATION_UNAVAILABLE');

        final result = mapper.map(exception);

        expect(result, isA<LocationFailure>());
        expect(result.code, 'location_unavailable');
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

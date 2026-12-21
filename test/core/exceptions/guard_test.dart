import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/exceptions/app_exception.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/me_dto.dart';

void main() {
  group('Guard', () {
    group('guardAsync', () {
      test('returns Success when operation succeeds', () async {
        final result = await guardAsync(() async => 'success');

        expect(result.isSuccess(), true);
        expect(result.tryGetSuccess(), 'success');
      });

      test('returns Error when operation throws exception', () async {
        final result = await guardAsync(
          () async => throw Exception('test error'),
        );

        expect(result.isError(), true);
        expect(result.tryGetError(), isA<Failure>());
      });

      test('maps specific exceptions correctly', () async {
        final result = await guardAsync(
          () async => throw const FormatException('invalid'),
        );

        expect(result.isError(), true);
        expect(result.tryGetError(), isA<GenericFailure>());
        expect(result.tryGetError()?.code, 'format_error');
      });
    });

    group('refusals', () {
      late List<String?> printed;
      late DebugPrintCallback original;

      setUp(() {
        printed = [];
        original = debugPrint;
        debugPrint = (message, {wrapWidth}) => printed.add(message);
      });

      tearDown(() => debugPrint = original);

      test('a refusal becomes AppFailure with its code and is not '
          'reported', () async {
        final result = await guardAsync<void>(
          () async => throw ApiRefusal('not_available'),
          hint: 'Test.refusal',
        );

        expect(result.tryGetError(), isA<AppFailure>());
        expect(result.tryGetError()?.code, 'not_available');
        expect(printed, isEmpty);
      });

      test('any other error is still reported', () async {
        await guardAsync<void>(
          () async => throw Exception('boom'),
          hint: 'Test.error',
        );

        expect(printed.join(), contains('Test.error'));
      });
    });

    group('a malformed answer never reports personal values', () {
      late List<String?> printed;
      late DebugPrintCallback original;
      const email = 'ana.garcia@multitecua.com';
      const name = 'Ana García';

      setUp(() {
        printed = [];
        original = debugPrint;
        debugPrint = (message, {wrapWidth}) => printed.add(message);
      });

      tearDown(() => debugPrint = original);

      void expectNoPersonalData(Failure? failure) {
        final report = printed.join('\n');
        expect(report, isNot(contains(email)));
        expect(report, isNot(contains(name)));
        expect(
          '${failure?.code} ${failure?.debugMessage}',
          isNot(contains(email)),
        );
      }

      test('a body that is not JSON: the error says where, not what', () async {
        // What Dio throws when the member API answers broken JSON: the
        // FormatException carries the whole body as its source.
        final result = await guardAsync<void>(
          () async => throw DioException(
            requestOptions: RequestOptions(path: '/v1/me'),
            error: const FormatException(
              'Unexpected end of input',
              '{"email": "$email", "first_name": "$name"',
              44,
            ),
          ),
          hint: 'Test.brokenJson',
        );

        expect(result.tryGetError()?.code, 'invalid_format');
        expect(printed.join(), contains('Unexpected end of input'));
        expectNoPersonalData(result.tryGetError());
      });

      test('a value that does not parse: its text is left out', () async {
        final result = await guardAsync<void>(
          () async => DateTime.parse(email),
          hint: 'Test.badDate',
        );

        expect(result.tryGetError()?.code, 'format_error');
        expect(printed.join(), contains('FormatException'));
        expectNoPersonalData(result.tryGetError());
      });

      test('a field of the wrong type: the report names types only', () async {
        final result = await guardAsync<void>(
          () async => MeDto.fromJson({
            'role': 'socio',
            'email': email,
            'first_name': ['Ana', name],
          }),
          hint: 'Test.wrongType',
        );

        expect(result.tryGetError()?.code, 'format_error');
        expectNoPersonalData(result.tryGetError());
      });

      test('an invalid argument: its value is left out', () async {
        final result = await guardAsync<void>(
          () async => throw ArgumentError.value(email, 'email', 'Not allowed'),
          hint: 'Test.argument',
        );

        expect(printed.join(), contains('email'));
        expect(printed.join(), contains('Not allowed'));
        expectNoPersonalData(result.tryGetError());
      });
    });

    group('guardSync', () {
      test('returns Success when operation succeeds', () {
        final result = guardSync(() => 'success');

        expect(result.isSuccess(), true);
        expect(result.tryGetSuccess(), 'success');
      });

      test('returns Error when operation throws exception', () {
        final result = guardSync(() => throw Exception('test error'));

        expect(result.isError(), true);
        expect(result.tryGetError(), isA<Failure>());
      });

      test('maps specific exceptions correctly', () {
        final result = guardSync(() => throw const FormatException('invalid'));

        expect(result.isError(), true);
        expect(result.tryGetError(), isA<GenericFailure>());
        expect(result.tryGetError()?.code, 'format_error');
      });
    });
  });
}

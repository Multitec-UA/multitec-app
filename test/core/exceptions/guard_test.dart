import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/exceptions/app_exception.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';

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

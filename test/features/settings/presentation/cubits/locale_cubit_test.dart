import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/settings/domain/entities/language_preference.dart';
import 'package:multitec_app/features/settings/domain/usecases/get_language_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/save_language_usecase.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';

class MockGetLanguageUseCase extends Mock implements GetLanguageUseCase {}

class MockSaveLanguageUseCase extends Mock implements SaveLanguageUseCase {}

void main() {
  group('LocaleCubit', () {
    late MockGetLanguageUseCase getLanguage;
    late MockSaveLanguageUseCase saveLanguage;
    const failure = GenericFailure();

    const tLocaleEn = Locale('en');
    const tLocaleEs = Locale('es');

    setUpAll(() {
      registerFallbackValue(const LanguagePreference('en'));
    });

    setUp(() {
      getLanguage = MockGetLanguageUseCase();
      saveLanguage = MockSaveLanguageUseCase();
    });

    LocaleCubit createCubit() =>
        LocaleCubit(getLanguage: getLanguage, saveLanguage: saveLanguage);

    test('initial state is null', () {
      final cubit = createCubit();

      expect(cubit.state, isNull);

      cubit.close();
    });

    group('init', () {
      blocTest<LocaleCubit, Locale?>(
        'emits the saved locale',
        build: () {
          when(
            () => getLanguage(),
          ).thenAnswer((_) async => const Success(LanguagePreference('en')));
          return createCubit();
        },
        act: (cubit) => cubit.init(),
        expect: () => [tLocaleEn],
        verify: (_) {
          verify(() => getLanguage()).called(1);
        },
      );

      blocTest<LocaleCubit, Locale?>(
        'emits the saved locale with its country',
        build: () {
          when(() => getLanguage()).thenAnswer(
            (_) async => const Success(LanguagePreference('es', 'ES')),
          );
          return createCubit();
        },
        act: (cubit) => cubit.init(),
        expect: () => [const Locale('es', 'ES')],
      );

      blocTest<LocaleCubit, Locale?>(
        'emits null when following the phone',
        build: () {
          when(
            () => getLanguage(),
          ).thenAnswer((_) async => const Success(null));
          return createCubit();
        },
        act: (cubit) => cubit.init(),
        expect: () => [null],
        verify: (_) {
          verify(() => getLanguage()).called(1);
        },
      );

      blocTest<LocaleCubit, Locale?>(
        'keeps following the phone when the saved language cannot be read',
        build: () {
          when(
            () => getLanguage(),
          ).thenAnswer((_) async => const Error(failure));
          return createCubit();
        },
        act: (cubit) => cubit.init(),
        expect: () => <Locale?>[],
        verify: (cubit) => expect(cubit.state, isNull),
      );
    });

    group('setLocale', () {
      blocTest<LocaleCubit, Locale?>(
        'emits the new locale and saves it',
        build: () {
          when(
            () => saveLanguage(any()),
          ).thenAnswer((_) async => const Success(unit));
          return createCubit();
        },
        act: (cubit) => cubit.setLocale(tLocaleEs),
        expect: () => [tLocaleEs],
        verify: (_) {
          verify(() => saveLanguage(const LanguagePreference('es'))).called(1);
        },
      );

      blocTest<LocaleCubit, Locale?>(
        'keeps the chosen locale on screen when the save fails',
        build: () {
          when(
            () => saveLanguage(any()),
          ).thenAnswer((_) async => const Error(failure));
          return createCubit();
        },
        act: (cubit) => cubit.setLocale(tLocaleEs),
        expect: () => [tLocaleEs],
        verify: (cubit) => expect(cubit.state, tLocaleEs),
      );
    });

    group('close', () {
      test('closes without errors', () async {
        final cubit = createCubit();

        await expectLater(cubit.close(), completes);
      });
    });
  });
}

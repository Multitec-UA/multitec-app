import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/features/settings/domain/entities/language_preference.dart';
import 'package:multitec_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  group('LocaleCubit', () {
    late SettingsRepository settingsRepository;

    const tLocaleEn = Locale('en');
    const tLocaleEs = Locale('es');

    setUpAll(() {
      registerFallbackValue(const LanguagePreference('en'));
    });

    setUp(() {
      settingsRepository = MockSettingsRepository();
    });

    LocaleCubit createCubit() => LocaleCubit(settingsRepository);

    test('initial state is null', () {
      final cubit = createCubit();

      expect(cubit.state, isNull);

      cubit.close();
    });

    group('init', () {
      blocTest<LocaleCubit, Locale?>(
        'emits saved locale when repository returns a locale',
        build: () {
          when(
            () => settingsRepository.getLanguage(),
          ).thenAnswer((_) async => const LanguagePreference('en'));
          return createCubit();
        },
        act: (cubit) => cubit.init(),
        expect: () => [tLocaleEn],
        verify: (_) {
          verify(() => settingsRepository.getLanguage()).called(1);
        },
      );

      blocTest<LocaleCubit, Locale?>(
        'emits null when repository returns null',
        build: () {
          when(
            () => settingsRepository.getLanguage(),
          ).thenAnswer((_) async => null);
          return createCubit();
        },
        act: (cubit) => cubit.init(),
        expect: () => [null],
        verify: (_) {
          verify(() => settingsRepository.getLanguage()).called(1);
        },
      );
    });

    group('setLocale', () {
      blocTest<LocaleCubit, Locale?>(
        'emits new locale and saves to repository',
        build: () {
          when(
            () => settingsRepository.saveLanguage(any()),
          ).thenAnswer((_) async => {});
          return createCubit();
        },
        act: (cubit) => cubit.setLocale(tLocaleEs),
        expect: () => [tLocaleEs],
        verify: (_) {
          verify(
            () =>
                settingsRepository.saveLanguage(const LanguagePreference('es')),
          ).called(1);
        },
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

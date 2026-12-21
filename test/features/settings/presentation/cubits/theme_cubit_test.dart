import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/settings/domain/entities/theme_preference.dart';
import 'package:multitec_app/features/settings/domain/usecases/get_theme_mode_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/save_theme_mode_usecase.dart';
import 'package:multitec_app/features/settings/presentation/cubits/theme_cubit.dart';

class MockGetThemeModeUseCase extends Mock implements GetThemeModeUseCase {}

class MockSaveThemeModeUseCase extends Mock implements SaveThemeModeUseCase {}

void main() {
  group('ThemeCubit', () {
    late MockGetThemeModeUseCase getThemeMode;
    late MockSaveThemeModeUseCase saveThemeMode;
    const failure = GenericFailure();

    setUpAll(() {
      registerFallbackValue(ThemePreference.system);
    });

    setUp(() {
      getThemeMode = MockGetThemeModeUseCase();
      saveThemeMode = MockSaveThemeModeUseCase();
    });

    ThemeCubit createCubit() =>
        ThemeCubit(getThemeMode: getThemeMode, saveThemeMode: saveThemeMode);

    test('initial state is ThemeMode.system', () {
      final cubit = createCubit();

      expect(cubit.state, equals(ThemeMode.system));

      cubit.close();
    });

    group('init', () {
      for (final (saved, mode) in [
        (ThemePreference.light, ThemeMode.light),
        (ThemePreference.dark, ThemeMode.dark),
        (ThemePreference.system, ThemeMode.system),
      ]) {
        blocTest<ThemeCubit, ThemeMode>(
          'emits $mode when the saved theme is ${saved.name}',
          build: () {
            when(() => getThemeMode()).thenAnswer((_) async => Success(saved));
            return createCubit();
          },
          act: (cubit) => cubit.init(),
          expect: () => [mode],
          verify: (_) {
            verify(() => getThemeMode()).called(1);
          },
        );
      }

      blocTest<ThemeCubit, ThemeMode>(
        'keeps the system default when the saved theme cannot be read',
        build: () {
          when(
            () => getThemeMode(),
          ).thenAnswer((_) async => const Error(failure));
          return createCubit();
        },
        act: (cubit) => cubit.init(),
        expect: () => <ThemeMode>[],
        verify: (cubit) => expect(cubit.state, ThemeMode.system),
      );
    });

    group('setThemeMode', () {
      for (final (mode, saved) in [
        (ThemeMode.light, ThemePreference.light),
        (ThemeMode.dark, ThemePreference.dark),
      ]) {
        blocTest<ThemeCubit, ThemeMode>(
          'emits $mode and saves it',
          build: () {
            when(
              () => saveThemeMode(any()),
            ).thenAnswer((_) async => const Success(unit));
            return createCubit();
          },
          act: (cubit) => cubit.setThemeMode(mode),
          expect: () => [mode],
          verify: (_) {
            verify(() => saveThemeMode(saved)).called(1);
          },
        );
      }

      blocTest<ThemeCubit, ThemeMode>(
        'keeps the chosen theme on screen when the save fails',
        build: () {
          when(
            () => saveThemeMode(any()),
          ).thenAnswer((_) async => const Error(failure));
          return createCubit();
        },
        act: (cubit) => cubit.setThemeMode(ThemeMode.dark),
        expect: () => [ThemeMode.dark],
        verify: (cubit) => expect(cubit.state, ThemeMode.dark),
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

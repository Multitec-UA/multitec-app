import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/settings/domain/entities/language_preference.dart';
import 'package:multitec_app/features/settings/domain/entities/theme_preference.dart';
import 'package:multitec_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:multitec_app/features/settings/domain/usecases/get_language_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/get_theme_mode_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/save_language_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/save_theme_mode_usecase.dart';

class _Repo extends Mock implements SettingsRepository {}

void main() {
  late _Repo repo;
  const failure = GenericFailure();
  const language = LanguagePreference('es', 'ES');

  setUpAll(() {
    registerFallbackValue(ThemePreference.system);
    registerFallbackValue(const LanguagePreference('en'));
  });
  setUp(() => repo = _Repo());

  group('GetThemeModeUseCase', () {
    test('returns the saved theme', () async {
      when(
        repo.getThemeMode,
      ).thenAnswer((_) async => const Success(ThemePreference.dark));
      final r = await GetThemeModeUseCase(repo)();
      expect(r.tryGetSuccess(), ThemePreference.dark);
      verify(repo.getThemeMode).called(1);
    });

    test('passes a failure through', () async {
      when(repo.getThemeMode).thenAnswer((_) async => const Error(failure));
      final r = await GetThemeModeUseCase(repo)();
      expect(r.tryGetError(), failure);
    });
  });

  group('SaveThemeModeUseCase', () {
    test('saves the theme', () async {
      when(
        () => repo.saveThemeMode(any()),
      ).thenAnswer((_) async => const Success(unit));
      final r = await SaveThemeModeUseCase(repo)(ThemePreference.light);
      expect(r.isSuccess(), isTrue);
      verify(() => repo.saveThemeMode(ThemePreference.light)).called(1);
    });

    test('passes a failure through', () async {
      when(
        () => repo.saveThemeMode(any()),
      ).thenAnswer((_) async => const Error(failure));
      final r = await SaveThemeModeUseCase(repo)(ThemePreference.light);
      expect(r.tryGetError(), failure);
    });
  });

  group('GetLanguageUseCase', () {
    test('returns the saved language', () async {
      when(repo.getLanguage).thenAnswer((_) async => const Success(language));
      final r = await GetLanguageUseCase(repo)();
      expect(r.tryGetSuccess(), language);
      verify(repo.getLanguage).called(1);
    });

    test('returns null when following the phone', () async {
      when(repo.getLanguage).thenAnswer((_) async => const Success(null));
      final r = await GetLanguageUseCase(repo)();
      expect(r.isSuccess(), isTrue);
      expect(r.tryGetSuccess(), isNull);
    });

    test('passes a failure through', () async {
      when(repo.getLanguage).thenAnswer((_) async => const Error(failure));
      final r = await GetLanguageUseCase(repo)();
      expect(r.tryGetError(), failure);
    });
  });

  group('SaveLanguageUseCase', () {
    test('saves the language', () async {
      when(
        () => repo.saveLanguage(any()),
      ).thenAnswer((_) async => const Success(unit));
      final r = await SaveLanguageUseCase(repo)(language);
      expect(r.isSuccess(), isTrue);
      verify(() => repo.saveLanguage(language)).called(1);
    });

    test('passes a failure through', () async {
      when(
        () => repo.saveLanguage(any()),
      ).thenAnswer((_) async => const Error(failure));
      final r = await SaveLanguageUseCase(repo)(language);
      expect(r.tryGetError(), failure);
    });
  });
}

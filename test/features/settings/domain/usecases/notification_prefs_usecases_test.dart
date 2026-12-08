import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/settings/domain/entities/notification_prefs.dart';
import 'package:multitec_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:multitec_app/features/settings/domain/usecases/get_notification_prefs_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/save_notification_prefs_usecase.dart';

class _Repo extends Mock implements SettingsRepository {}

void main() {
  late _Repo repo;
  const failure = GenericFailure();
  const prefs = NotificationPrefs(events: false, claude: true);

  setUpAll(() => registerFallbackValue(const NotificationPrefs()));
  setUp(() => repo = _Repo());

  group('GetNotificationPrefsUseCase', () {
    test('returns the saved switches', () async {
      when(
        repo.getNotificationPrefs,
      ).thenAnswer((_) async => const Success(prefs));
      final r = await GetNotificationPrefsUseCase(repo)();
      expect(r.tryGetSuccess(), prefs);
      verify(repo.getNotificationPrefs).called(1);
    });

    test('passes a failure through', () async {
      when(
        repo.getNotificationPrefs,
      ).thenAnswer((_) async => const Error(failure));
      final r = await GetNotificationPrefsUseCase(repo)();
      expect(r.tryGetError(), failure);
    });
  });

  group('SaveNotificationPrefsUseCase', () {
    test('saves the three switches', () async {
      when(
        () => repo.saveNotificationPrefs(any()),
      ).thenAnswer((_) async => const Success(unit));
      final r = await SaveNotificationPrefsUseCase(repo)(prefs);
      expect(r.isSuccess(), isTrue);
      verify(() => repo.saveNotificationPrefs(prefs)).called(1);
    });

    test('passes a failure through', () async {
      when(
        () => repo.saveNotificationPrefs(any()),
      ).thenAnswer((_) async => const Error(failure));
      final r = await SaveNotificationPrefsUseCase(repo)(prefs);
      expect(r.tryGetError(), failure);
    });
  });
}

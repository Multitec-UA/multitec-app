import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/settings/domain/entities/language_preference.dart';
import 'package:multitec_app/features/settings/domain/entities/notification_prefs.dart';
import 'package:multitec_app/features/settings/domain/entities/theme_preference.dart';

abstract class SettingsRepository {
  /// The saved theme; system when none was saved.
  Future<Result<ThemePreference, Failure>> getThemeMode();
  Future<Result<Unit, Failure>> saveThemeMode(ThemePreference mode);

  /// Null: follow the phone's language.
  Future<Result<LanguagePreference?, Failure>> getLanguage();

  /// The language last read or saved, without waiting: null until then, or
  /// when following the phone. A save shows here before it completes.
  LanguagePreference? get currentLanguage;
  Future<Result<Unit, Failure>> saveLanguage(LanguagePreference? language);

  /// The notification switches of Yo; the defaults when none were saved.
  Future<Result<NotificationPrefs, Failure>> getNotificationPrefs();
  Future<Result<Unit, Failure>> saveNotificationPrefs(NotificationPrefs prefs);
}

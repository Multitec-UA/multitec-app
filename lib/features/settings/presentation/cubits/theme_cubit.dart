import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/settings/domain/entities/theme_preference.dart';
import 'package:multitec_app/features/settings/domain/usecases/get_theme_mode_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/save_theme_mode_usecase.dart';

/// The app's theme: system until the saved one is read.
class ThemeCubit extends SafeCubit<ThemeMode> {
  ThemeCubit({
    required GetThemeModeUseCase getThemeMode,
    required SaveThemeModeUseCase saveThemeMode,
  }) : _getThemeMode = getThemeMode,
       _saveThemeMode = saveThemeMode,
       super(ThemeMode.system);

  final GetThemeModeUseCase _getThemeMode;
  final SaveThemeModeUseCase _saveThemeMode;

  /// Reads the saved theme; the system theme stays when it cannot be read.
  Future<void> init() async {
    final r = await _getThemeMode();
    if (r.tryGetSuccess() case final saved?) {
      emit(ThemeMode.values.byName(saved.name));
    }
  }

  /// Shows the theme at once, then saves it. A failed save keeps the theme
  /// on screen for this session.
  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);
    await _saveThemeMode(ThemePreference.values.byName(mode.name));
  }
}

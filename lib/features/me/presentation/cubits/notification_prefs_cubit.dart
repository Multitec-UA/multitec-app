import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_state.dart';
import 'package:multitec_app/features/settings/domain/usecases/get_notification_prefs_usecase.dart';
import 'package:multitec_app/features/settings/domain/usecases/save_notification_prefs_usecase.dart';

/// The three notification switches of Yo, kept by the settings.
class NotificationPrefsCubit extends SafeCubit<NotificationPrefsState> {
  NotificationPrefsCubit({
    required GetNotificationPrefsUseCase getPrefs,
    required SaveNotificationPrefsUseCase savePrefs,
  }) : _getPrefs = getPrefs,
       _savePrefs = savePrefs,
       super(const NotificationPrefsState());

  final GetNotificationPrefsUseCase _getPrefs;
  final SaveNotificationPrefsUseCase _savePrefs;

  /// Reads the saved switches; the defaults stay when they cannot be read.
  Future<void> init() async {
    final r = await _getPrefs();
    r.when(
      (prefs) => emit(
        state.copyWith(
          status: RequestStatus.success,
          prefs: prefs,
          failure: null,
        ),
      ),
      (f) => emit(state.copyWith(status: RequestStatus.failure, failure: f)),
    );
  }

  /// Shows the switch at once, then saves all three. When the save fails
  /// the switch goes back and [NotificationPrefsState.saveFailure] says why.
  Future<void> set({bool? charges, bool? events, bool? claude}) async {
    final before = state.prefs;
    final next = before.copyWith(
      charges: charges ?? state.charges,
      events: events ?? state.events,
      claude: claude ?? state.claude,
    );
    emit(state.copyWith(prefs: next, saveFailure: null));
    final r = await _savePrefs(next);
    if (r.tryGetError() case final f?) {
      // A newer change already replaced this one (and saves all three), so
      // only put the switch back when nothing changed meanwhile.
      final current = state.prefs == next ? before : state.prefs;
      emit(state.copyWith(prefs: current, saveFailure: f));
    }
  }
}

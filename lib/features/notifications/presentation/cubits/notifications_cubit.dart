import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:multitec_app/features/notifications/domain/usecases/mark_all_notifications_read_usecase.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notification_filter.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_state.dart';

/// The Avisos inbox: filter chips, unread count, mark everything read.
class NotificationsCubit extends SafeCubit<NotificationsState> {
  NotificationsCubit({
    required GetNotificationsUseCase getNotifications,
    required MarkAllNotificationsReadUseCase markAllRead,
    required Clock clock,
  }) : _getNotifications = getNotifications,
       _markAllRead = markAllRead,
       _clock = clock,
       super(const NotificationsState());

  final GetNotificationsUseCase _getNotifications;
  final MarkAllNotificationsReadUseCase _markAllRead;
  final Clock _clock;

  Future<void> load() async {
    final run = startRun();
    emit(state.copyWith(status: RequestStatus.loading, failure: null));
    final r = await _getNotifications();
    // A newer load (language switch, pull to refresh) started meanwhile: its
    // answer wins.
    if (!isLatestRun(run)) return;
    r.when(
      (list) => emit(
        state.copyWith(
          status: RequestStatus.success,
          items: list,
          lastUpdated: _clock(),
        ),
      ),
      (f) => emit(state.copyWith(status: RequestStatus.failure, failure: f)),
    );
  }

  void setFilter(NotificationFilter f) => emit(state.copyWith(filter: f));

  Future<void> markAllRead() async {
    final r = await _markAllRead();
    r.when(
      (_) =>
          emit(state.copyWith(items: [for (final n in state.items) n.read()])),
      (f) => emit(state.copyWith(failure: f)),
    );
  }
}

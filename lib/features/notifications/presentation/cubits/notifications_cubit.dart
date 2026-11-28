import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';
import 'package:multitec_app/features/notifications/domain/repositories/notifications_repository.dart';

enum NotificationFilter { all, charges, events, board }

class NotificationsState {
  const NotificationsState({
    this.status = RequestStatus.initial,
    this.items = const [],
    this.filter = NotificationFilter.all,
    this.lastUpdated,
    this.failure,
  });

  final RequestStatus status;
  final List<AppNotification> items;
  final NotificationFilter filter;
  final DateTime? lastUpdated;
  final Failure? failure;

  int get unread => items.where((n) => n.unread).length;

  List<AppNotification> get visible => items.where((n) {
    return switch (filter) {
      NotificationFilter.all => true,
      NotificationFilter.charges =>
        n.kind == NotificationKind.charge || n.kind == NotificationKind.payment,
      NotificationFilter.events => n.kind == NotificationKind.event,
      NotificationFilter.board =>
        n.kind == NotificationKind.board ||
            n.kind == NotificationKind.application,
    };
  }).toList();

  NotificationsState copyWith({
    RequestStatus? status,
    List<AppNotification>? items,
    NotificationFilter? filter,
    DateTime? lastUpdated,
    Object? failure = _keep,
  }) => NotificationsState(
    status: status ?? this.status,
    items: items ?? this.items,
    filter: filter ?? this.filter,
    lastUpdated: lastUpdated ?? this.lastUpdated,
    failure: identical(failure, _keep) ? this.failure : failure as Failure?,
  );
}

const Object _keep = Object();

class NotificationsCubit extends SafeCubit<NotificationsState> {
  NotificationsCubit(this._repo, this._clock)
    : super(const NotificationsState());

  final NotificationsRepository _repo;
  final Clock _clock;

  Future<void> load() async {
    emit(state.copyWith(status: RequestStatus.loading, failure: null));
    final r = await _repo.getNotifications();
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
    final r = await _repo.markAllRead();
    r.when(
      (_) =>
          emit(state.copyWith(items: [for (final n in state.items) n.read()])),
      (f) => emit(state.copyWith(failure: f)),
    );
  }
}

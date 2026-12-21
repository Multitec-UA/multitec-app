import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';

part 'announcements_state.freezed.dart';

@freezed
sealed class AnnouncementsState with _$AnnouncementsState {
  const factory AnnouncementsState({
    @Default(RequestStatus.initial) RequestStatus status,
    @Default(<Announcement>[]) List<Announcement> items,
    Failure? failure,
  }) = _AnnouncementsState;

  const AnnouncementsState._();

  /// Newest notice members can see (board-only notices left out).
  Announcement? get latestForMembers =>
      items.where((a) => !a.boardOnly).firstOrNull;

  Announcement? byId(String id) => items.where((a) => a.id == id).firstOrNull;
}

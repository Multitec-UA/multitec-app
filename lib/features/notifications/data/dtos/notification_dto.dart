// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/network/json_readers.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';

part 'notification_dto.freezed.dart';
part 'notification_dto.g.dart';

/// One entry of `GET /v1/notifications`.
@Freezed(toJson: false)
abstract class NotificationDto with _$NotificationDto {
  const factory NotificationDto({
    required String id,
    required DateTime at,
    @JsonKey(fromJson: readString) String? kind,
    @Default('') String title,
    @Default('') String detail,
    @Default(false) bool unread,
  }) = _NotificationDto;

  const NotificationDto._();

  factory NotificationDto.fromJson(Map<String, dynamic> json) =>
      _$NotificationDtoFromJson(json);

  AppNotification toDomain() => AppNotification(
    id: id,
    kind:
        NotificationKind.values.where((k) => k.name == kind).firstOrNull ??
        NotificationKind.event,
    title: title,
    detail: detail,
    at: at,
    unread: unread,
  );
}

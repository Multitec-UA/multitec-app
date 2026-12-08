// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NotificationDto _$NotificationDtoFromJson(Map<String, dynamic> json) =>
    _NotificationDto(
      id: json['id'] as String,
      at: DateTime.parse(json['at'] as String),
      kind: readString(json['kind']),
      title: json['title'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
      unread: json['unread'] as bool? ?? false,
    );

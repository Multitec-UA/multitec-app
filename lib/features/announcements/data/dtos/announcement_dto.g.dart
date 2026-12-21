// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'announcement_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AnnouncementDto _$AnnouncementDtoFromJson(Map<String, dynamic> json) =>
    _AnnouncementDto(
      id: json['id'] as String,
      title: json['title'] as String,
      publishedAt: DateTime.parse(json['published_at'] as String),
      summary: json['summary'] as String? ?? '',
      url: readUri(json['url']),
      boardOnly: json['board_only'] as bool? ?? false,
    );

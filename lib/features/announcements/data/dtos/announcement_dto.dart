// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/network/json_readers.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';

part 'announcement_dto.freezed.dart';
part 'announcement_dto.g.dart';

/// One entry of `GET /v1/announcements`.
@Freezed(toJson: false)
abstract class AnnouncementDto with _$AnnouncementDto {
  const factory AnnouncementDto({
    required String id,
    required String title,
    @JsonKey(name: 'published_at') required DateTime publishedAt,
    @Default('') String summary,
    @JsonKey(fromJson: readUri) Uri? url,
    @JsonKey(name: 'board_only') @Default(false) bool boardOnly,
  }) = _AnnouncementDto;

  const AnnouncementDto._();

  factory AnnouncementDto.fromJson(Map<String, dynamic> json) =>
      _$AnnouncementDtoFromJson(json);

  Announcement toDomain() => Announcement(
    id: id,
    title: title,
    summary: summary,
    publishedAt: publishedAt,
    url: url,
    boardOnly: boardOnly,
  );
}

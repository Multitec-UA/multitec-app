import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/network/json_readers.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';

part 'link_dto.freezed.dart';
part 'link_dto.g.dart';

/// One entry of `GET /v1/links`. Favourites are not the server's.
@Freezed(toJson: false)
abstract class LinkDto with _$LinkDto {
  const factory LinkDto({
    required String id,
    required String title,
    required Uri url,
    String? description,
    @JsonKey(fromJson: readString) String? category,
  }) = _LinkDto;

  const LinkDto._();

  factory LinkDto.fromJson(Map<String, dynamic> json) =>
      _$LinkDtoFromJson(json);

  QuickLink toDomain() => QuickLink(
    id: id,
    title: title,
    url: url,
    description: description,
    category:
        QuickLinkCategory.values.where((c) => c.name == category).firstOrNull ??
        QuickLinkCategory.tools,
  );
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'link_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LinkDto _$LinkDtoFromJson(Map<String, dynamic> json) => _LinkDto(
  id: json['id'] as String,
  title: json['title'] as String,
  url: Uri.parse(json['url'] as String),
  description: json['description'] as String?,
  category: readString(json['category']),
);

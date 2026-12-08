// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/domain/entities/{{name.snakeCase()}}.dart';

part '{{name.snakeCase()}}_dto.freezed.dart';
part '{{name.snakeCase()}}_dto.g.dart';

/// One entry of `GET /v1/{{name.paramCase()}}`. Read only: `toJson` is off
/// until a request needs to send it.
@Freezed(toJson: false)
abstract class {{name.pascalCase()}}Dto with _${{name.pascalCase()}}Dto {
  const factory {{name.pascalCase()}}Dto({
    required String id,
    @Default('') String title,
  }) = _{{name.pascalCase()}}Dto;

  const {{name.pascalCase()}}Dto._();

  factory {{name.pascalCase()}}Dto.fromJson(Map<String, dynamic> json) =>
      _${{name.pascalCase()}}DtoFromJson(json);

  /// One way: the domain never builds a DTO.
  {{name.pascalCase()}} toDomain() => {{name.pascalCase()}}(id: id, title: title);
}

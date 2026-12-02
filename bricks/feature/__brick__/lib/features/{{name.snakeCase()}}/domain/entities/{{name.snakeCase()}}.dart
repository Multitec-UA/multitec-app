import 'package:freezed_annotation/freezed_annotation.dart';

part '{{name.snakeCase()}}.freezed.dart';

/// Pure domain data: no JSON, no Flutter. The DTO builds it.
@freezed
abstract class {{name.pascalCase()}} with _${{name.pascalCase()}} {
  const factory {{name.pascalCase()}}({
    required String id,
    required String title,
  }) = _{{name.pascalCase()}};
}

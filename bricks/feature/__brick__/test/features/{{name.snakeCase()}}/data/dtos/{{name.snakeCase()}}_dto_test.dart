import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/data/dtos/{{name.snakeCase()}}_dto.dart';

void main() {
  test('toDomain reads every field', () {
    final item = {{name.pascalCase()}}Dto.fromJson({
      'id': 'a',
      'title': 'A',
    }).toDomain();
    expect(item.id, 'a');
    expect(item.title, 'A');
  });

  test('a missing title is empty', () {
    final item = {{name.pascalCase()}}Dto.fromJson({'id': 'a'}).toDomain();
    expect(item.title, '');
  });
}

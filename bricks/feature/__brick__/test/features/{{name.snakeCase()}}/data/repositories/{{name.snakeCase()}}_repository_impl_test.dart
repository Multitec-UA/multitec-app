import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/data/datasources/{{name.snakeCase()}}_remote_datasource.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/data/dtos/{{name.snakeCase()}}_dto.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/data/repositories/{{name.snakeCase()}}_repository_impl.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/domain/entities/{{name.snakeCase()}}.dart';

class Mock{{name.pascalCase()}}RemoteDataSource extends Mock
    implements {{name.pascalCase()}}RemoteDataSource {}

void main() {
  late Mock{{name.pascalCase()}}RemoteDataSource dataSource;
  late {{name.pascalCase()}}RepositoryImpl repository;

  setUp(() {
    dataSource = Mock{{name.pascalCase()}}RemoteDataSource();
    repository = {{name.pascalCase()}}RepositoryImpl(dataSource);
  });

  test('maps the DTOs to entities', () async {
    when(dataSource.get{{name.pascalCase()}}).thenAnswer(
      (_) async => const [{{name.pascalCase()}}Dto(id: 'a', title: 'A')],
    );

    final result = await repository.get{{name.pascalCase()}}();

    expect(result.tryGetSuccess(), const [{{name.pascalCase()}}(id: 'a', title: 'A')]);
  });

  test('a malformed answer is a format Failure', () async {
    when(dataSource.get{{name.pascalCase()}}).thenThrow(const FormatException('bad'));

    final failure = (await repository.get{{name.pascalCase()}}()).tryGetError();

    expect(failure, isA<GenericFailure>());
    expect(failure?.code, 'format_error');
  });
}

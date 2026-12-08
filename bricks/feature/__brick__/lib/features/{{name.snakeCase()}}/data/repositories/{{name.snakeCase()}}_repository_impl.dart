import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/data/datasources/{{name.snakeCase()}}_remote_datasource.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/domain/entities/{{name.snakeCase()}}.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/domain/repositories/{{name.snakeCase()}}_repository.dart';

/// Calls the datasource, maps DTOs to entities and wraps everything in
/// [guardAsync], which turns any exception into a [Failure].
class {{name.pascalCase()}}RepositoryImpl implements {{name.pascalCase()}}Repository {
  {{name.pascalCase()}}RepositoryImpl(this._dataSource);

  final {{name.pascalCase()}}RemoteDataSource _dataSource;

  @override
  Future<Result<List<{{name.pascalCase()}}>, Failure>> get{{name.pascalCase()}}() =>
      guardAsync(
        () async => [
          for (final dto in await _dataSource.get{{name.pascalCase()}}())
            dto.toDomain(),
        ],
        hint: '{{name.pascalCase()}}Repository.get{{name.pascalCase()}}',
      );
}

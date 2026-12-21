import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/domain/entities/{{name.snakeCase()}}.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/domain/repositories/{{name.snakeCase()}}_repository.dart';

/// One action, one class: no base class, a const constructor and `call()`.
class Get{{name.pascalCase()}}UseCase {
  const Get{{name.pascalCase()}}UseCase(this._repository);

  final {{name.pascalCase()}}Repository _repository;

  Future<Result<List<{{name.pascalCase()}}>, Failure>> call() =>
      _repository.get{{name.pascalCase()}}();
}

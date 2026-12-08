import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/domain/entities/{{name.snakeCase()}}.dart';

/// The contract the data layer fills. It never throws: every method returns
/// a [Result] with a [Failure] on error.
// ignore: one_member_abstracts
abstract class {{name.pascalCase()}}Repository {
  Future<Result<List<{{name.pascalCase()}}>, Failure>> get{{name.pascalCase()}}();
}

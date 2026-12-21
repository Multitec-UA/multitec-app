import 'package:multitec_app/features/{{name.snakeCase()}}/data/datasources/{{name.snakeCase()}}_remote_datasource.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/data/dtos/{{name.snakeCase()}}_dto.dart';

/// The demo build's data (registered when `Environment.hasMtApi` is false).
class {{name.pascalCase()}}MockDataSource
    implements {{name.pascalCase()}}RemoteDataSource {
  const {{name.pascalCase()}}MockDataSource();

  @override
  Future<List<{{name.pascalCase()}}Dto>> get{{name.pascalCase()}}() async => const [
    {{name.pascalCase()}}Dto(id: 'demo-1', title: 'First'),
    {{name.pascalCase()}}Dto(id: 'demo-2', title: 'Second'),
  ];
}

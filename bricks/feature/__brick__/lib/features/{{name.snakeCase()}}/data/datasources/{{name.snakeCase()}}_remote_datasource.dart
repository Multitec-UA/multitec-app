import 'package:multitec_app/core/network/apis/mt_api/mt_api_json.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/{{name.snakeCase()}}/data/dtos/{{name.snakeCase()}}_dto.dart';

/// `GET /v1/{{name.paramCase()}}`. The only class that knows the endpoint and
/// the JSON shape; it throws (Dio, FormatException) and never catches.
class {{name.pascalCase()}}RemoteDataSource {
  {{name.pascalCase()}}RemoteDataSource(this._api);

  final NetworkService _api;

  Future<List<{{name.pascalCase()}}Dto>> get{{name.pascalCase()}}() async => [
    // The member API wraps lists in an object: `{"{{name.snakeCase()}}": [...]}`.
    // The second argument is that key; change it if the endpoint uses another.
    for (final json in await _api.getList(
      '/v1/{{name.paramCase()}}',
      '{{name.snakeCase()}}',
    ))
      {{name.pascalCase()}}Dto.fromJson(json),
  ];
}

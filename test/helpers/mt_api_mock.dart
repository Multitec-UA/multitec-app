import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/network/network_service.dart';

/// A [NetworkService] whose answers each test sets.
class MockNetworkService extends Mock implements NetworkService {}

Response<dynamic> ok(Object? data, String path) => Response<dynamic>(
  data: data,
  statusCode: 200,
  requestOptions: RequestOptions(path: path),
);

/// A [MockNetworkService] answering `GET` on each path of [routes].
MockNetworkService apiWith(Map<String, Object?> routes) {
  final m = MockNetworkService();
  for (final MapEntry(key: path, value: body) in routes.entries) {
    when(() => m.get<dynamic>(path)).thenAnswer((_) async => ok(body, path));
  }
  return m;
}

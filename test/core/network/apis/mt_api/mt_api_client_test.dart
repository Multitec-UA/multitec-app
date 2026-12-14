import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_client.dart';
import 'package:multitec_app/core/network/token_source.dart';

/// Records each request as it reaches the network and answers 200.
class _RecordingApi implements HttpClientAdapter {
  final seen = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen.add(options);
    return ResponseBody.fromString('ok', 200);
  }

  @override
  void close({bool force = false}) {}
}

class _Token implements TokenSource {
  @override
  Future<String?> freshToken({bool forceRefresh = false}) async => 'tok';
}

void main() {
  late _RecordingApi api;

  setUp(() => api = _RecordingApi());

  MtApiClient client({required bool webIap}) => MtApiClient(
    tokens: _Token(),
    languageCode: () => 'es',
    baseUrl: 'https://api.example.test',
    webIap: webIap,
    httpClientAdapter: api,
  );

  test('the native apps send the ID token to the given base URL', () async {
    await client(webIap: false).get<String>('/v1/me');

    final request = api.seen.single;
    expect(request.uri.origin, 'https://api.example.test');
    expect(request.uri.path, '/v1/me');
    expect(request.uri.queryParameters['lang'], 'es');
    expect(request.headers['Authorization'], 'Bearer tok');
    expect(request.headers.containsKey('X-Requested-With'), isFalse);
  });

  test(
    'behind IAP no token is sent and IAP answers 401, not a redirect',
    () async {
      await client(webIap: true).get<String>('/v1/me');

      final request = api.seen.single;
      expect(request.uri.origin, 'https://api.example.test');
      expect(request.uri.queryParameters['lang'], 'es');
      expect(request.headers.containsKey('Authorization'), isFalse);
      expect(request.headers['X-Requested-With'], 'XMLHttpRequest');
    },
  );
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/network/interceptors/language_interceptor.dart';

/// Records what each request carried and answers 200.
class _Recorder implements HttpClientAdapter {
  final seen = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    seen.add(options);
    return ResponseBody.fromString(
      jsonEncode({'ok': true}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('reads the injected language on every request', () async {
    var language = 'es';
    final api = _Recorder();
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/api'))
      ..httpClientAdapter = api
      ..interceptors.add(LanguageInterceptor(() => language));

    await dio.get<dynamic>('/v1/services');
    language = 'en';
    await dio.get<dynamic>('/v1/services');
    await dio.post<dynamic>('/v1/ips');

    expect(api.seen.map((o) => o.headers['Accept-Language']), [
      'es',
      'en',
      'en',
    ]);
    expect(api.seen[0].queryParameters['lang'], 'es');
    expect(api.seen[1].queryParameters['lang'], 'en');
    // Only GETs carry `?lang=`.
    expect(api.seen[2].queryParameters.containsKey('lang'), isFalse);
  });

  group('next to the request', () {
    late _Recorder api;
    late Dio dio;

    setUp(() {
      api = _Recorder();
      dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = api
        ..interceptors.add(LanguageInterceptor(() => 'es'));
    });

    test(
      'a GET carries Accept-Language and ?lang, next to its query',
      () async {
        await dio.get<dynamic>('/v1/links', queryParameters: {'q': 'x'});

        final request = api.seen.single;
        expect(request.headers['Accept-Language'], 'es');
        expect(request.queryParameters, {'q': 'x', 'lang': 'es'});
      },
    );

    test('a POST carries the header only', () async {
      await dio.post<dynamic>('/v1/seat', data: {'a': 1});

      final request = api.seen.single;
      expect(request.headers['Accept-Language'], 'es');
      expect(request.queryParameters, isEmpty);
    });
  });
}

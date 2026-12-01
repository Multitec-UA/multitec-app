import 'dart:typed_data';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/l10n/locale_provider.dart';
import 'package:multitec_app/core/network/interceptors/language_interceptor.dart';

class _Recorder implements HttpClientAdapter {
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

void main() {
  late AppLocaleProvider provider;
  late _Recorder api;
  late Dio dio;

  setUp(() {
    provider = AppLocaleProvider();
    api = _Recorder();
    dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = api
      ..interceptors.add(LanguageInterceptor(provider));
  });

  group('AppLocaleProvider', () {
    test('is Spanish until the member picks a language', () {
      expect(provider.languageCode, 'es');
    });

    test('follows the picked language and goes back to Spanish', () {
      provider.locale = const Locale('en');
      expect(provider.languageCode, 'en');

      provider.locale = null;
      expect(provider.languageCode, 'es');
    });
  });

  group('LanguageInterceptor', () {
    test(
      'a GET carries Accept-Language and ?lang, next to its query',
      () async {
        await dio.get<String>('/v1/links', queryParameters: {'q': 'x'});

        final request = api.seen.single;
        expect(request.headers['Accept-Language'], 'es');
        expect(request.queryParameters, {'q': 'x', 'lang': 'es'});
      },
    );

    test('a POST carries the header only', () async {
      await dio.post<String>('/v1/seat', data: {'a': 1});

      final request = api.seen.single;
      expect(request.headers['Accept-Language'], 'es');
      expect(request.queryParameters, isEmpty);
    });

    test('reads the language on each request', () async {
      await dio.get<String>('/v1/links');
      provider.locale = const Locale('en');
      await dio.get<String>('/v1/links');

      expect(api.seen.map((r) => r.queryParameters['lang']), ['es', 'en']);
      expect(api.seen.last.headers['Accept-Language'], 'en');
    });
  });
}

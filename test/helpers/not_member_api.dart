import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';

import 'mt_api_mock.dart';

/// The api host's answer, byte for byte what `ApiError(403, "not_member")`
/// sends (server/app/main.py `caller`).
DioException refused(String path, {String code = 'not_member'}) {
  final options = RequestOptions(path: path);
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: 403,
      data: {'code': code},
    ),
  );
}

/// Every personal GET refused, as for an account in no member feed.
MockNetworkService notMemberApi({String code = 'not_member'}) {
  final m = MockNetworkService();
  when(() => m.get<dynamic>(any())).thenAnswer(
    (i) async => throw refused(i.positionalArguments[0] as String, code: code),
  );
  return m;
}

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/features/links/data/datasources/links_mock_datasource.dart';
import 'package:multitec_app/features/links/data/datasources/links_remote_datasource.dart';

import '../../../../helpers/mt_api_mock.dart';

void main() {
  test('remote: GET /v1/links', () async {
    final api = apiWith({
      '/v1/links': {
        'links': [
          {'id': 'discord', 'title': 'Discord', 'url': 'https://discord.gg/x'},
        ],
      },
    });
    final links = await LinksRemoteDataSource(api).getLinks();
    expect(links.single.id, 'discord');
    verify(() => api.get<dynamic>('/v1/links')).called(1);
  });

  test("mock: the server's ids, in its order", () async {
    final links = await LinksMockDataSource().getLinks();
    expect(links.length, 14);
    expect(links.first.id, 'discord');
    expect(links.last.id, 'cms');
    expect(links.first.url, Uri.parse('https://example.invalid/discord'));
  });
}

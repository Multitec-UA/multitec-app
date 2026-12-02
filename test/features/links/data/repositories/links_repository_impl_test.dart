import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/links/data/datasources/links_remote_datasource.dart';
import 'package:multitec_app/features/links/data/dtos/link_dto.dart';
import 'package:multitec_app/features/links/data/repositories/links_repository_impl.dart';

class MockLinksDataSource extends Mock implements LinksRemoteDataSource {}

void main() {
  late MockLinksDataSource ds;
  late LinksRepositoryImpl repo;

  setUp(() {
    ds = MockLinksDataSource();
    repo = LinksRepositoryImpl(ds);
  });

  test('favourites are kept for the loaded links only', () async {
    expect(
      (await repo.setFavourite('discord', favourite: true)).tryGetError()?.code,
      'link_not_found',
    );
    when(ds.getLinks).thenAnswer(
      (_) async => [
        LinkDto(
          id: 'discord',
          title: 'Discord',
          url: Uri.parse('https://d.gg'),
        ),
      ],
    );
    expect((await repo.getLinks()).tryGetSuccess()!.single.id, 'discord');
    final fav = (await repo.setFavourite(
      'discord',
      favourite: true,
    )).tryGetSuccess()!;
    expect(fav.favourite, isTrue);
  });

  test('a bad answer is a Failure', () async {
    when(ds.getLinks).thenThrow(const FormatException('bad'));
    expect((await repo.getLinks()).tryGetError(), isA<GenericFailure>());
  });
}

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

  test('the links come from the datasource as entities', () async {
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
  });

  test('a bad answer is a Failure', () async {
    when(ds.getLinks).thenThrow(const FormatException('bad'));
    expect((await repo.getLinks()).tryGetError(), isA<GenericFailure>());
  });
}

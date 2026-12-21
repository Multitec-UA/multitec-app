import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_remote_datasource.dart';
import 'package:multitec_app/features/announcements/data/dtos/announcement_dto.dart';
import 'package:multitec_app/features/announcements/data/repositories/announcements_repository_impl.dart';

class MockAnnouncementsDataSource extends Mock
    implements AnnouncementsRemoteDataSource {}

void main() {
  late MockAnnouncementsDataSource ds;
  late AnnouncementsRepositoryImpl repo;

  setUp(() {
    ds = MockAnnouncementsDataSource();
    repo = AnnouncementsRepositoryImpl(ds);
  });

  test('maps the DTOs', () async {
    when(ds.getAnnouncements).thenAnswer(
      (_) async => [
        AnnouncementDto(id: 'a', title: 'A', publishedAt: DateTime(2026)),
      ],
    );
    final list = (await repo.getAnnouncements()).tryGetSuccess()!;
    expect(list.single.title, 'A');
    expect(list.single.summary, '');
  });

  test('a malformed answer is a format Failure', () async {
    when(ds.getAnnouncements).thenThrow(const FormatException('bad'));
    final f = (await repo.getAnnouncements()).tryGetError();
    expect(f, isA<GenericFailure>());
    expect(f?.code, 'format_error');
  });
}

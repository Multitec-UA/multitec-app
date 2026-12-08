import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:multitec_app/features/announcements/domain/usecases/get_announcements_usecase.dart';

class MockAnnouncementsRepository extends Mock
    implements AnnouncementsRepository {}

void main() {
  late AnnouncementsRepository repository;
  late GetAnnouncementsUseCase useCase;

  setUp(() {
    repository = MockAnnouncementsRepository();
    useCase = GetAnnouncementsUseCase(repository);
  });

  test('returns the repository list', () async {
    final list = [
      Announcement(
        id: '1',
        title: 'Asamblea',
        summary: 'Asamblea general',
        publishedAt: DateTime(2026, 11, 20),
      ),
    ];
    when(
      () => repository.getAnnouncements(),
    ).thenAnswer((_) async => Success(list));

    final result = await useCase();

    expect(result.tryGetSuccess(), list);
    verify(() => repository.getAnnouncements()).called(1);
  });

  test('passes the repository failure through', () async {
    const failure = GenericFailure(code: 'boom');
    when(
      () => repository.getAnnouncements(),
    ).thenAnswer((_) async => const Error(failure));

    final result = await useCase();

    expect(result.tryGetError(), failure);
  });
}

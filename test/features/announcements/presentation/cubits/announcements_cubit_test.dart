import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/announcements/domain/usecases/get_announcements_usecase.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_cubit.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_state.dart';

class MockGetAnnouncementsUseCase extends Mock
    implements GetAnnouncementsUseCase {}

void main() {
  late GetAnnouncementsUseCase getAnnouncements;

  final tList = [
    Announcement(
      id: '1',
      title: 'Asamblea',
      summary: 'Asamblea general',
      publishedAt: DateTime(2026, 11, 20),
    ),
  ];
  const tFailure = GenericFailure(code: 'boom');

  setUp(() => getAnnouncements = MockGetAnnouncementsUseCase());

  test('starts initial and empty', () {
    final cubit = AnnouncementsCubit(getAnnouncements);
    expect(cubit.state, const AnnouncementsState());
    expect(cubit.state.status, RequestStatus.initial);
    cubit.close();
  });

  blocTest<AnnouncementsCubit, AnnouncementsState>(
    'load: loading then success with the list',
    setUp: () =>
        when(() => getAnnouncements()).thenAnswer((_) async => Success(tList)),
    build: () => AnnouncementsCubit(getAnnouncements),
    act: (cubit) => cubit.load(),
    expect: () => [
      const AnnouncementsState(status: RequestStatus.loading),
      AnnouncementsState(status: RequestStatus.success, items: tList),
    ],
    verify: (_) => verify(() => getAnnouncements()).called(1),
  );

  blocTest<AnnouncementsCubit, AnnouncementsState>(
    'load: loading then failure, the last good list kept',
    setUp: () => when(
      () => getAnnouncements(),
    ).thenAnswer((_) async => const Error(tFailure)),
    build: () => AnnouncementsCubit(getAnnouncements),
    seed: () => AnnouncementsState(status: RequestStatus.success, items: tList),
    act: (cubit) => cubit.load(),
    expect: () => [
      AnnouncementsState(status: RequestStatus.loading, items: tList),
      AnnouncementsState(
        status: RequestStatus.failure,
        items: tList,
        failure: tFailure,
      ),
    ],
  );
}

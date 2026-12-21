import 'dart:async';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/links/domain/usecases/get_links_usecase.dart';
import 'package:multitec_app/features/services/domain/entities/cloud_app.dart';
import 'package:multitec_app/features/services/domain/entities/service_highlights.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/domain/usecases/get_cloud_apps_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/get_minecraft_status_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/get_service_highlights_usecase.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_cubit.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_state.dart';

class _GetStatus extends Mock implements GetMinecraftStatusUseCase {}

class _GetApps extends Mock implements GetCloudAppsUseCase {}

class _GetHighlights extends Mock implements GetServiceHighlightsUseCase {}

class _GetLinks extends Mock implements GetLinksUseCase {}

void main() {
  late _GetStatus getStatus;
  late _GetApps getApps;
  late _GetHighlights getHighlights;
  late _GetLinks getLinks;
  final now = DateTime(2026, 11, 28, 10);
  const failure = NetworkFailure();
  const server = ServiceStatus(
    online: true,
    playersOnline: 3,
    playersMax: 20,
    version: '26.3',
  );
  const highlights = ServiceHighlights(
    libraryBooks: 240,
    discordOnline: 7,
    driveNewDocs: 2,
  );
  final apps = [
    CloudApp(
      name: 'wiki',
      url: Uri.parse('https://wiki.example'),
      status: CloudAppStatus.running,
    ),
  ];
  final links = [
    QuickLink(
      id: 'books',
      title: 'Biblioteca',
      url: Uri.parse('https://books.example'),
      category: QuickLinkCategory.values.first,
    ),
  ];

  setUp(() {
    getStatus = _GetStatus();
    getApps = _GetApps();
    getHighlights = _GetHighlights();
    getLinks = _GetLinks();
    when(getStatus.call).thenAnswer((_) async => const Success(server));
    when(getApps.call).thenAnswer((_) async => Success(apps));
    when(getHighlights.call).thenAnswer((_) async => const Success(highlights));
    when(getLinks.call).thenAnswer((_) async => Success(links));
  });

  ServicesCubit build({bool cloud = false}) => ServicesCubit(
    getMinecraftStatus: getStatus,
    getCloudApps: getApps,
    getHighlights: getHighlights,
    getLinks: getLinks,
    clock: () => now,
    cloud: cloud,
  );

  blocTest<ServicesCubit, ServicesState>(
    'loads every part together',
    build: () => build(cloud: true),
    act: (c) => c.load(),
    expect: () => [
      const ServicesState(status: RequestStatus.loading),
      ServicesState(
        status: RequestStatus.success,
        minecraft: server,
        apps: apps,
        highlights: highlights,
        links: links,
        lastUpdated: now,
      ),
    ],
  );

  blocTest<ServicesCubit, ServicesState>(
    'with Cloud off the apps are not asked for',
    build: build,
    act: (c) => c.load(),
    verify: (c) {
      expect(c.state.apps, isEmpty);
      verifyNever(getApps.call);
    },
  );

  blocTest<ServicesCubit, ServicesState>(
    'one part failing keeps the rest and marks the load failed',
    build: build,
    setUp: () =>
        when(getHighlights.call).thenAnswer((_) async => const Error(failure)),
    act: (c) => c.load(),
    expect: () => [
      const ServicesState(status: RequestStatus.loading),
      ServicesState(
        status: RequestStatus.failure,
        minecraft: server,
        links: links,
        failure: failure,
      ),
    ],
    verify: (c) => expect(c.state.isError, isTrue),
  );

  blocTest<ServicesCubit, ServicesState>(
    'a failed refresh over loaded data is stale',
    build: build,
    seed: () => ServicesState(
      status: RequestStatus.success,
      links: links,
      lastUpdated: now,
    ),
    setUp: () =>
        when(getLinks.call).thenAnswer((_) async => const Error(failure)),
    act: (c) => c.load(),
    verify: (c) {
      expect(c.state.isStale, isTrue);
      expect(c.state.failure, failure);
    },
  );

  blocTest<ServicesCubit, ServicesState>(
    'the query is kept in the state',
    build: build,
    act: (c) => c.setQuery('drive'),
    expect: () => [const ServicesState(query: 'drive')],
  );

  test('a load that ends after a newer one is dropped '
      '(a reload after a language switch)', () async {
    final answers = <Completer<Result<List<QuickLink>, Failure>>>[];
    when(getLinks.call).thenAnswer((_) {
      final c = Completer<Result<List<QuickLink>, Failure>>();
      answers.add(c);
      return c.future;
    });
    final cubit = build();

    final first = cubit.load();
    final second = cubit.load();
    answers[1].complete(Success(links));
    await second;
    answers[0].complete(const Error(failure));
    await first;

    expect(cubit.state.status, RequestStatus.success);
    expect(cubit.state.links, links);
    expect(cubit.state.failure, isNull);
    await cubit.close();
  });
}

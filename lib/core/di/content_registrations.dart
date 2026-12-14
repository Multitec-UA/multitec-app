import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:get_it/get_it.dart';
import 'package:multitec_app/core/config/mock_areas.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_client.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_mock_datasource.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_remote_datasource.dart';
import 'package:multitec_app/features/announcements/data/repositories/announcements_repository_impl.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:multitec_app/features/announcements/domain/usecases/get_announcements_usecase.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_cubit.dart';
import 'package:multitec_app/features/events/data/datasources/events_mock_datasource.dart';
import 'package:multitec_app/features/events/data/datasources/events_remote_datasource.dart';
import 'package:multitec_app/features/events/data/repositories/events_repository_impl.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';
import 'package:multitec_app/features/events/domain/usecases/get_events_usecase.dart';
import 'package:multitec_app/features/events/domain/usecases/set_attending_usecase.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/junta/data/datasources/junta_mock_datasource.dart';
import 'package:multitec_app/features/junta/data/datasources/junta_remote_datasource.dart';
import 'package:multitec_app/features/junta/data/repositories/junta_repository_impl.dart';
import 'package:multitec_app/features/junta/domain/repositories/junta_repository.dart';
import 'package:multitec_app/features/junta/domain/usecases/decide_approval_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_junta_summary_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_pending_approvals_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_service_health_usecase.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_cubit.dart';
import 'package:multitec_app/features/links/data/datasources/links_mock_datasource.dart';
import 'package:multitec_app/features/links/data/datasources/links_remote_datasource.dart';
import 'package:multitec_app/features/links/data/repositories/links_repository_impl.dart';
import 'package:multitec_app/features/links/domain/repositories/links_repository.dart';
import 'package:multitec_app/features/links/domain/usecases/get_links_usecase.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_mock_datasource.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:multitec_app/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:multitec_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:multitec_app/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:multitec_app/features/notifications/domain/usecases/mark_all_notifications_read_usecase.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:multitec_app/features/services/data/datasources/services_mock_datasource.dart';
import 'package:multitec_app/features/services/data/datasources/services_remote_datasource.dart';
import 'package:multitec_app/features/services/data/repositories/services_repository_impl.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';
import 'package:multitec_app/features/services/domain/usecases/allow_minecraft_ip_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/get_cloud_apps_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/get_minecraft_status_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/get_service_highlights_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/remove_minecraft_ip_usecase.dart';
import 'package:multitec_app/features/services/presentation/cubits/minecraft_cubit.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_cubit.dart';

/// Events, announcements, links, services, notifications and the board:
/// each area's datasource is its demo version when [mocks] names it, the
/// member API otherwise.
@visibleForTesting
void registerContentDataSources(GetIt l, Set<MockArea> mocks) {
  bool mocked(MockArea a) => mocks.contains(a);
  l
    ..registerLazySingleton<EventsRemoteDataSource>(
      () => mocked(MockArea.events)
          ? EventsMockDataSource(l<Clock>())
          : EventsRemoteDataSource(l<MtApiClient>()),
    )
    ..registerLazySingleton<AnnouncementsRemoteDataSource>(
      () => mocked(MockArea.announcements)
          ? AnnouncementsMockDataSource(l<Clock>())
          : AnnouncementsRemoteDataSource(l<MtApiClient>()),
    )
    ..registerLazySingleton<LinksRemoteDataSource>(
      () => mocked(MockArea.links)
          ? LinksMockDataSource()
          : LinksRemoteDataSource(l<MtApiClient>()),
    )
    ..registerLazySingleton<ServicesRemoteDataSource>(
      () => mocked(MockArea.services)
          ? ServicesMockDataSource(l<Clock>())
          : ServicesRemoteDataSource(l<MtApiClient>()),
    )
    ..registerLazySingleton<NotificationsRemoteDataSource>(
      () => mocked(MockArea.notifications)
          // Demo notices come from demo events and announcements: the shared
          // ones when those areas are mocked too, their own otherwise.
          ? _demoNotifications(
              l<Clock>(),
              mocked(MockArea.events)
                  ? l<EventsRemoteDataSource>()
                  : EventsMockDataSource(l<Clock>()),
              mocked(MockArea.announcements)
                  ? l<AnnouncementsRemoteDataSource>()
                  : AnnouncementsMockDataSource(l<Clock>()),
            )
          : NotificationsRemoteDataSource(l<MtApiClient>()),
    )
    ..registerLazySingleton<JuntaRemoteDataSource>(
      () => mocked(MockArea.junta)
          ? JuntaMockDataSource()
          : JuntaRemoteDataSource(l<MtApiClient>()),
    );
}

/// The demo notices, fed with the domain events and announcements of
/// [events] and [announcements].
NotificationsMockDataSource _demoNotifications(
  Clock clock,
  EventsRemoteDataSource events,
  AnnouncementsRemoteDataSource announcements,
) => NotificationsMockDataSource(
  clock,
  events: () async => [for (final e in await events.getEvents()) e.toDomain()],
  announcements: () async => [
    for (final a in await announcements.getAnnouncements()) a.toDomain(),
  ],
);

/// Events, announcements, links, services, notifications and the board:
/// datasources, repositories, use cases and cubits.
void registerContent(GetIt locator, Set<MockArea> mocks) {
  /// Events, announcements, links, services and board ///
  // Datasources: the member API, or demo data for each mocked area. A
  // release build mocks only when it has no member API at all.
  registerContentDataSources(locator, mocks);
  // Repositories
  locator
    ..registerLazySingleton<EventsRepository>(
      () => EventsRepositoryImpl(
        locator<EventsRemoteDataSource>(),
        // Relative image addresses are served by the member API itself.
        apiBase: mocks.contains(MockArea.events)
            ? null
            : Uri.parse(Environment.apiBaseUrl),
      ),
    )
    ..registerLazySingleton<AnnouncementsRepository>(
      () =>
          AnnouncementsRepositoryImpl(locator<AnnouncementsRemoteDataSource>()),
    )
    ..registerLazySingleton<LinksRepository>(
      () => LinksRepositoryImpl(locator<LinksRemoteDataSource>()),
    )
    ..registerLazySingleton<ServicesRepository>(
      () => ServicesRepositoryImpl(locator<ServicesRemoteDataSource>()),
    )
    ..registerLazySingleton<NotificationsRepository>(
      () =>
          NotificationsRepositoryImpl(locator<NotificationsRemoteDataSource>()),
    )
    ..registerLazySingleton<JuntaRepository>(
      () => JuntaRepositoryImpl(locator<JuntaRemoteDataSource>()),
    );

  /// Tabs and detail screens ///
  locator
    ..registerFactory(() => GetEventsUseCase(locator<EventsRepository>()))
    ..registerFactory(() => SetAttendingUseCase(locator<EventsRepository>()))
    ..registerFactory(
      () => AgendaCubit(
        getEvents: locator<GetEventsUseCase>(),
        setAttending: locator<SetAttendingUseCase>(),
        clock: locator<Clock>(),
      ),
    );
  locator
    ..registerFactory(
      () => GetAnnouncementsUseCase(locator<AnnouncementsRepository>()),
    )
    ..registerFactory(
      () => AnnouncementsCubit(locator<GetAnnouncementsUseCase>()),
    );
  locator
    ..registerFactory(() => GetLinksUseCase(locator<LinksRepository>()))
    ..registerFactory(
      () => GetMinecraftStatusUseCase(locator<ServicesRepository>()),
    )
    ..registerFactory(
      () => AllowMinecraftIpUseCase(locator<ServicesRepository>()),
    )
    ..registerFactory(
      () => RemoveMinecraftIpUseCase(locator<ServicesRepository>()),
    )
    ..registerFactory(() => GetCloudAppsUseCase(locator<ServicesRepository>()))
    ..registerFactory(
      () => GetServiceHighlightsUseCase(locator<ServicesRepository>()),
    )
    ..registerFactory(
      () => ServicesCubit(
        getMinecraftStatus: locator<GetMinecraftStatusUseCase>(),
        getCloudApps: locator<GetCloudAppsUseCase>(),
        getHighlights: locator<GetServiceHighlightsUseCase>(),
        getLinks: locator<GetLinksUseCase>(),
        clock: locator<Clock>(),
        cloud: Environment.cloudEnabled,
      ),
    )
    ..registerFactory(
      () => MinecraftCubit(
        getStatus: locator<GetMinecraftStatusUseCase>(),
        allowIp: locator<AllowMinecraftIpUseCase>(),
        removeIp: locator<RemoveMinecraftIpUseCase>(),
        clock: locator<Clock>(),
      ),
    );
  locator
    ..registerFactory(() => GetJuntaSummaryUseCase(locator<JuntaRepository>()))
    ..registerFactory(
      () => GetPendingApprovalsUseCase(locator<JuntaRepository>()),
    )
    ..registerFactory(() => GetServiceHealthUseCase(locator<JuntaRepository>()))
    ..registerFactory(() => DecideApprovalUseCase(locator<JuntaRepository>()))
    ..registerFactory(
      () => JuntaCubit(
        getSummary: locator<GetJuntaSummaryUseCase>(),
        getApprovals: locator<GetPendingApprovalsUseCase>(),
        getHealth: locator<GetServiceHealthUseCase>(),
        getLinks: locator<GetLinksUseCase>(),
        decide: locator<DecideApprovalUseCase>(),
        clock: locator<Clock>(),
      ),
    );
  locator
    ..registerFactory(
      () => GetNotificationsUseCase(locator<NotificationsRepository>()),
    )
    ..registerFactory(
      () => MarkAllNotificationsReadUseCase(locator<NotificationsRepository>()),
    )
    ..registerFactory(
      () => NotificationsCubit(
        getNotifications: locator<GetNotificationsUseCase>(),
        markAllRead: locator<MarkAllNotificationsReadUseCase>(),
        clock: locator<Clock>(),
      ),
    );
}

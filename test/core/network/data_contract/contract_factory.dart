import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_mock_datasource.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_remote_datasource.dart';
import 'package:multitec_app/features/announcements/data/repositories/announcements_repository_impl.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:multitec_app/features/events/data/datasources/events_mock_datasource.dart';
import 'package:multitec_app/features/events/data/datasources/events_remote_datasource.dart';
import 'package:multitec_app/features/events/data/repositories/events_repository_impl.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';
import 'package:multitec_app/features/junta/data/datasources/junta_mock_datasource.dart';
import 'package:multitec_app/features/junta/data/datasources/junta_remote_datasource.dart';
import 'package:multitec_app/features/junta/data/repositories/junta_repository_impl.dart';
import 'package:multitec_app/features/junta/domain/repositories/junta_repository.dart';
import 'package:multitec_app/features/links/data/datasources/links_mock_datasource.dart';
import 'package:multitec_app/features/links/data/datasources/links_remote_datasource.dart';
import 'package:multitec_app/features/links/data/repositories/links_repository_impl.dart';
import 'package:multitec_app/features/links/domain/repositories/links_repository.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_mock_datasource.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:multitec_app/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:multitec_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:multitec_app/features/services/data/datasources/services_mock_datasource.dart';
import 'package:multitec_app/features/services/data/datasources/services_remote_datasource.dart';
import 'package:multitec_app/features/services/data/repositories/services_repository_impl.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_mock_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_remote_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/repositories/subscriptions_repository_impl.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';

SubscriptionsRepository liveSubs(
  NetworkService api,
  Clock clock, {
  String? Function()? devicePhoto,
}) => SubscriptionsRepositoryImpl(
  SubscriptionsRemoteDataSource(api, clock),
  clock,
  devicePhoto: devicePhoto,
);
SubscriptionsRepository demoSubs(DemoScenarioStore s, Clock clock) =>
    SubscriptionsRepositoryImpl(SubscriptionsMockDataSource(s, clock), clock);

EventsRepository liveEvents(NetworkService api) => EventsRepositoryImpl(
  EventsRemoteDataSource(api),
  apiBase: Environment.hasMtApi ? Uri.parse(Environment.apiBaseUrl) : null,
);
AnnouncementsRepository liveAnn(NetworkService api) =>
    AnnouncementsRepositoryImpl(AnnouncementsRemoteDataSource(api));
NotificationsRepository liveNotifs(NetworkService api) =>
    NotificationsRepositoryImpl(NotificationsRemoteDataSource(api));
JuntaRepository liveJunta(NetworkService api) =>
    JuntaRepositoryImpl(JuntaRemoteDataSource(api));
LinksRepository liveLinks(NetworkService api) =>
    LinksRepositoryImpl(LinksRemoteDataSource(api));
ServicesRepository liveServices(NetworkService api) =>
    ServicesRepositoryImpl(ServicesRemoteDataSource(api));

({
  EventsRepository events,
  AnnouncementsRepository ann,
  NotificationsRepository notifs,
})
demoAgenda(Clock clock) {
  final ev = EventsMockDataSource(clock);
  final an = AnnouncementsMockDataSource(clock);
  return (
    events: EventsRepositoryImpl(ev),
    ann: AnnouncementsRepositoryImpl(an),
    notifs: NotificationsRepositoryImpl(
      NotificationsMockDataSource(
        clock,
        events: () async => [
          for (final e in await ev.getEvents()) e.toDomain(),
        ],
        announcements: () async => [
          for (final a in await an.getAnnouncements()) a.toDomain(),
        ],
      ),
    ),
  );
}

JuntaRepository demoJunta() => JuntaRepositoryImpl(JuntaMockDataSource());
LinksRepository demoLinks() => LinksRepositoryImpl(LinksMockDataSource());
ServicesRepository demoServices(Clock clock) =>
    ServicesRepositoryImpl(ServicesMockDataSource(clock));

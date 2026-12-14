import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_mock_datasource.dart';
import 'package:multitec_app/features/announcements/data/repositories/announcements_repository_impl.dart';
import 'package:multitec_app/features/events/data/datasources/events_mock_datasource.dart';
import 'package:multitec_app/features/events/data/repositories/events_repository_impl.dart';
import 'package:multitec_app/features/junta/data/datasources/junta_mock_datasource.dart';
import 'package:multitec_app/features/junta/data/repositories/junta_repository_impl.dart';
import 'package:multitec_app/features/links/data/datasources/links_mock_datasource.dart';
import 'package:multitec_app/features/links/data/repositories/links_repository_impl.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_mock_datasource.dart';
import 'package:multitec_app/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:multitec_app/features/services/data/datasources/services_mock_datasource.dart';
import 'package:multitec_app/features/services/data/repositories/services_repository_impl.dart';

/// The app's repositories on the demo data sources, as the demo build wires
/// them.
class DemoEventsRepo extends EventsRepositoryImpl {
  DemoEventsRepo(Clock clock) : super(EventsMockDataSource(clock));
}

class DemoAnnouncementsRepo extends AnnouncementsRepositoryImpl {
  DemoAnnouncementsRepo(Clock clock)
    : super(AnnouncementsMockDataSource(clock));
}

/// Notices built on their own demo events and announcements.
class DemoNotificationsRepo extends NotificationsRepositoryImpl {
  DemoNotificationsRepo(Clock clock)
    : super(
        NotificationsMockDataSource(
          clock,
          events: () async => [
            for (final e in await EventsMockDataSource(clock).getEvents())
              e.toDomain(),
          ],
          announcements: () async => [
            for (final a in await AnnouncementsMockDataSource(
              clock,
            ).getAnnouncements())
              a.toDomain(),
          ],
        ),
      );
}

class DemoJuntaRepo extends JuntaRepositoryImpl {
  DemoJuntaRepo() : super(JuntaMockDataSource());
}

class DemoLinksRepo extends LinksRepositoryImpl {
  DemoLinksRepo() : super(LinksMockDataSource());
}

class DemoServicesRepo extends ServicesRepositoryImpl {
  DemoServicesRepo(Clock clock) : super(ServicesMockDataSource(clock));
}

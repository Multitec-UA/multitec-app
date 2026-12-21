import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/config/mock_areas.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_client.dart';
import 'package:multitec_app/core/preferences/local_storage_keys.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_mock_datasource.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_remote_datasource.dart';
import 'package:multitec_app/features/events/data/datasources/events_mock_datasource.dart';
import 'package:multitec_app/features/events/data/datasources/events_remote_datasource.dart';
import 'package:multitec_app/features/junta/data/datasources/junta_mock_datasource.dart';
import 'package:multitec_app/features/junta/data/datasources/junta_remote_datasource.dart';
import 'package:multitec_app/features/links/data/datasources/links_mock_datasource.dart';
import 'package:multitec_app/features/links/data/datasources/links_remote_datasource.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_mock_datasource.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:multitec_app/features/services/data/datasources/services_mock_datasource.dart';
import 'package:multitec_app/features/services/data/datasources/services_remote_datasource.dart';
import 'package:multitec_app/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:multitec_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';

import '../../helpers/pump_mt.dart';

class _MockApi extends Mock implements MtApiClient {}

void main() {
  group('content datasources, mock or remote per area', () {
    late GetIt l;

    setUp(() {
      l = GetIt.asNewInstance()
        ..registerSingleton<Clock>(() => DateTime(2026, 12, 8))
        ..registerSingleton<MtApiClient>(_MockApi());
    });

    tearDown(() => l.reset());

    test('mocks only the areas in the set', () {
      registerContentDataSources(l, {MockArea.events, MockArea.junta});

      expect(l<EventsRemoteDataSource>(), isA<EventsMockDataSource>());
      expect(l<JuntaRemoteDataSource>(), isA<JuntaMockDataSource>());
      expect(
        l<AnnouncementsRemoteDataSource>(),
        isNot(isA<AnnouncementsMockDataSource>()),
      );
      expect(l<LinksRemoteDataSource>(), isNot(isA<LinksMockDataSource>()));
      expect(
        l<ServicesRemoteDataSource>(),
        isNot(isA<ServicesMockDataSource>()),
      );
      expect(
        l<NotificationsRemoteDataSource>(),
        isNot(isA<NotificationsMockDataSource>()),
      );
    });

    test('every area mocked is the demo build', () {
      registerContentDataSources(l, MockArea.values.toSet());

      expect(l<EventsRemoteDataSource>(), isA<EventsMockDataSource>());
      expect(
        l<AnnouncementsRemoteDataSource>(),
        isA<AnnouncementsMockDataSource>(),
      );
      expect(l<LinksRemoteDataSource>(), isA<LinksMockDataSource>());
      expect(l<ServicesRemoteDataSource>(), isA<ServicesMockDataSource>());
      expect(
        l<NotificationsRemoteDataSource>(),
        isA<NotificationsMockDataSource>(),
      );
      expect(l<JuntaRemoteDataSource>(), isA<JuntaMockDataSource>());
    });

    test('mocked notifications never read the real events or notices', () {
      registerContentDataSources(l, {MockArea.notifications});

      // Building the mock must not need the remote events datasource to
      // answer: it uses demo events of its own.
      expect(
        l<NotificationsRemoteDataSource>(),
        isA<NotificationsMockDataSource>(),
      );
      expect(l<EventsRemoteDataSource>(), isNot(isA<EventsMockDataSource>()));
    });

    test('mocked notifications build their notices from demo events and '
        'announcements without calling the member API', () async {
      registerContentDataSources(l, {MockArea.notifications});

      final list = await l<NotificationsRemoteDataSource>().getNotifications();

      expect(list.map((n) => n.id), contains('n-an-1'));
      verifyZeroInteractions(l<MtApiClient>());
    });

    test('no area mocked is the member API build', () {
      registerContentDataSources(l, const {});

      expect(l<EventsRemoteDataSource>(), isNot(isA<EventsMockDataSource>()));
      expect(l<JuntaRemoteDataSource>(), isNot(isA<JuntaMockDataSource>()));
    });
  });

  group('the language the API client sends', () {
    late MemoryStorage storage;
    late SettingsRepositoryImpl settings;
    late LocaleCubit locale;

    setUp(() {
      storage = MemoryStorage();
      settings = SettingsRepositoryImpl(SettingsLocalDataSource(storage));
      locale = localeCubitOn(settings);
    });

    tearDown(() => locale.close());

    test('is Spanish until the member chooses', () {
      expect(apiLanguageCode(settings), 'es');
    });

    test('is the saved language once the app has read it', () async {
      storage.data[LocalStorageKeys.locale] = 'en';
      await locale.init();
      expect(apiLanguageCode(settings), 'en');
    });

    test('follows an in-app change at once, before it is saved', () {
      // Not awaited: the reload the switch triggers must already ask in the
      // new language.
      locale.setLocale(const Locale('en'));
      expect(apiLanguageCode(settings), 'en');
    });
  });
}

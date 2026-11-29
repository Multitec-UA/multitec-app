import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/failure_mapper.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/auth/data/datasources/iap_auth_datasource.dart';
import 'package:multitec_app/features/events/data/repositories/http_events_repository.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_actions.dart';
import 'package:multitec_app/features/junta/data/repositories/http_junta_repository.dart';
import 'package:multitec_app/features/links/data/repositories/http_links_repository.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/notifications/data/repositories/http_notifications_repository.dart';
import 'package:multitec_app/features/services/data/repositories/http_services_repository.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/repositories/http_subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

import '../../helpers/pump_mt.dart';

class MockNetworkService extends Mock implements NetworkService {}

Response<dynamic> ok(Object? data, String path) => Response<dynamic>(
  data: data,
  statusCode: 200,
  requestOptions: RequestOptions(path: path),
);

MockNetworkService api(Map<String, Object> routes) {
  final m = MockNetworkService();
  routes.forEach((path, body) {
    when(() => m.get<dynamic>(path)).thenAnswer((_) async => ok(body, path));
  });
  return m;
}

void main() {
  tearDown(() async {
    if (GetIt.instance.isRegistered<ServerFeatures>()) {
      await GetIt.instance.reset();
    }
  });

  group('ServerFeatures', () {
    test('reads the wire names and treats missing keys as off', () {
      final f = ServerFeatures.none()
        ..updateFromJson({
          'cancel': true,
          'seat_request': true,
          'waitlist': false,
          'renew_keeps_days': true,
        });
      expect(f.allows(ServerFeature.cancel), isTrue);
      expect(f.allows(ServerFeature.seatRequest), isTrue);
      expect(f.allows(ServerFeature.renewKeepsDays), isTrue);
      expect(f.allows(ServerFeature.waitlist), isFalse);
      expect(f.allows(ServerFeature.portal), isFalse);
    });

    test('without a store everything is allowed (demo and old tests)', () {
      expect(serverAllows(ServerFeature.waitlist), isTrue);
    });

    test('the real API starts with nothing allowed', () {
      GetIt.instance.registerSingleton(ServerFeatures.none());
      expect(serverAllows(ServerFeature.cancel), isFalse);
    });

    test('/v1/me updates the store', () async {
      final features = ServerFeatures.none();
      final repo = HttpSubscriptionsRepository(
        api({
          '/v1/me': {
            'role': 'socio',
            'features': {'portal': true},
          },
        }),
        () => testNow,
        features: features,
      );
      await repo.getProfile();
      expect(features.allows(ServerFeature.portal), isTrue);
      expect(features.allows(ServerFeature.cancel), isFalse);
    });
  });

  group('IAP sign-in on the web', () {
    test('always signed in, no token, sign out goes to IAP', () async {
      Uri? opened;
      final ds = IapAuthDataSource(
        openSelf: (u) async {
          opened = u;
          return true;
        },
      );
      expect(ds.getCurrentUser(), isNotNull);
      expect(await ds.getIdTokenOnce(), isNull);
      await ds.signOut();
      expect(opened?.path, '/_gcp_iap/clear_login_cookie');
    });
  });

  group('server error codes', () {
    test('ride after the status', () {
      final f = const FailureMapper().map(
        DioException(
          type: DioExceptionType.badResponse,
          requestOptions: RequestOptions(path: '/v1/membership/renew'),
          response: Response<dynamic>(
            statusCode: 409,
            data: {'code': 'resume_instead'},
            requestOptions: RequestOptions(path: '/v1/membership/renew'),
          ),
        ),
      );
      expect(f, isA<GenericFailure>());
      expect(f.code, 'http_409:resume_instead');
    });
  });

  group('Http repositories', () {
    test('events', () async {
      final repo = HttpEventsRepository(
        api({
          '/v1/events': {
            'events': [
              {
                'id': 'taller-x',
                'title': 'Taller X',
                'starts_at': '2026-12-10T18:00',
                'ends_at': null,
                'category': 'workshop',
                'image_url': null,
                'signup_url': 'https://example.org/x',
              },
              {
                'id': 'otro',
                'title': 'Otro',
                'starts_at': '2026-12-11',
                'category': 'nueva',
              },
            ],
          },
        }),
      );
      final events = (await repo.getEvents()).tryGetSuccess()!;
      expect(events.first.category, EventCategory.workshop);
      expect(events.first.startsAt, DateTime(2026, 12, 10, 18));
      expect(events.first.signupUrl?.host, 'example.org');
      expect(events.last.category, EventCategory.talk);
      expect(
        (await repo.setAttending('otro', attending: true)).isError(),
        isTrue,
      );
    });

    test('minecraft without dates or addresses from the server', () async {
      final repo = HttpServicesRepository(
        api({
          '/v1/minecraft': {
            'online': true,
            'players_online': 3,
            'players_max': 20,
            'version': '26.2',
            'access_until': '2027-08-20',
            'addresses': [
              {'id': 'addr-0', 'label': 'Casa', 'masked_ip': ''},
            ],
          },
        }),
      );
      final s = (await repo.getMinecraftStatus()).tryGetSuccess()!;
      expect(s.online, isTrue);
      expect(s.myAllowedIps.single.label, 'Casa');
      expect(s.myAllowedIps.single.addedAt.year, 1970);
      expect((await repo.allowMyIp()).isError(), isTrue);
    });

    test('junta, links and notifications', () async {
      final m = api({
        '/v1/junta/summary': {
          'members_count': 268,
          'pending_approvals': 0,
          'renewals_due': 14,
          'seats_used': 127,
          'seats_total': 150,
        },
        '/v1/junta/approvals': {'approvals': <Object>[]},
        '/v1/junta/services': {
          'services': [
            {'name': 'Minecraft', 'ok': true},
          ],
        },
        '/v1/links': {
          'links': [
            {
              'id': 'discord',
              'title': 'Discord',
              'url': 'https://discord.gg/x',
              'category': 'community',
            },
          ],
        },
        '/v1/notifications': {
          'notifications': [
            {
              'id': 'a',
              'kind': 'charge',
              'title': 'Cuota',
              'detail': '',
              'at': '2026-11-01T00:00:00',
              'unread': true,
            },
          ],
        },
      });
      final junta = HttpJuntaRepository(m);
      expect((await junta.getSummary()).tryGetSuccess()!.membersCount, 268);
      expect((await junta.getPendingApprovals()).tryGetSuccess(), isEmpty);
      expect((await junta.getServiceHealth()).tryGetSuccess()!.single.ok, true);

      final links = HttpLinksRepository(m);
      final l = (await links.getLinks()).tryGetSuccess()!;
      expect(l.single.category, QuickLinkCategory.community);
      expect(
        (await links.setFavourite(
          'discord',
          favourite: true,
        )).tryGetSuccess()!.favourite,
        isTrue,
      );

      final notes = HttpNotificationsRepository(m);
      expect(
        (await notes.getNotifications()).tryGetSuccess()!.single.unread,
        isTrue,
      );
      await notes.markAllRead();
      expect(
        (await notes.getNotifications()).tryGetSuccess()!.single.unread,
        isFalse,
      );
    });
  });

  group('flagged-off actions have no button', () {
    testWidgets('fee card: no "Actualizar tarjeta" without the portal', (
      tester,
    ) async {
      GetIt.instance.registerSingleton(ServerFeatures.none());
      final kit = TestKit(DemoScenario.feePaymentFailed);
      addTearDown(kit.dispose);
      final m = (await kit.repo.getMembership()).tryGetSuccess()!;
      await tester.pumpMt(
        Scaffold(
          body: SingleChildScrollView(
            child: FeeSubscriptionCard(
              membership: m,
              now: testNow,
              nav: PlanesNavigation.none(),
            ),
          ),
        ),
      );
      expect(find.text('Actualizar tarjeta'), findsNothing);
    });

    testWidgets('seat card: no "Avisarme" without the waitlist', (
      tester,
    ) async {
      GetIt.instance.registerSingleton(
        ServerFeatures.none()..updateFromJson({'seat_request': true}),
      );
      final kit = TestKit(DemoScenario.programmeFull);
      addTearDown(kit.dispose);
      final seat = (await kit.repo.getClaudeSeat()).tryGetSuccess()!;
      await tester.pumpMt(
        Scaffold(
          body: SingleChildScrollView(
            child: SeatSubscriptionCard(
              seat: seat,
              now: testNow,
              nav: PlanesNavigation.none(),
            ),
          ),
        ),
      );
      expect(find.text('Avisarme cuando haya plaza'), findsNothing);
    });

    testWidgets('event: no RSVP without sign-up; generic link label', (
      tester,
    ) async {
      GetIt.instance.registerSingleton(ServerFeatures.none());
      MtEvent ev({Uri? url}) => MtEvent(
        id: 'e',
        title: 'E',
        startsAt: testNow,
        category: EventCategory.talk,
        signupUrl: url,
      );
      await tester.pumpMt(
        Scaffold(
          body: Column(
            children: [
              EventRsvpButton(event: ev(), onToggle: () {}, onExternal: (_) {}),
              EventRsvpButton(
                event: ev(url: Uri.parse('https://example.org/e')),
                onToggle: () {},
                onExternal: (_) {},
              ),
            ],
          ),
        ),
      );
      expect(find.text('Apuntarme'), findsNothing);
      expect(find.text('Ver el evento'), findsOneWidget);
    });
  });
}

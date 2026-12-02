// M-18: api.multitecua.com answers `403 {"code": "not_member"}` on every
// personal path to an account that is in no member feed (server README,
// audit R2 security 3). The phone app shows that person the visitor screens,
// as the web does, never "Prohibido".
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/failure_localization.dart';
import 'package:multitec_app/core/exceptions/failure_mapper.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/subscriptions/data/datasources/subscriptions_remote_datasource.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/payment_page_dtos.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_accounts_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/screens/planes_screen.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/claude_band.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscription_cards.dart';

import '../../helpers/pump_mt.dart';

class MockNetworkService extends Mock implements NetworkService {}

/// The api host's answer, byte for byte what `ApiError(403, "not_member")`
/// sends (server/app/main.py `caller`).
DioException refused(String path, {String code = 'not_member'}) {
  final options = RequestOptions(path: path);
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: 403,
      data: {'code': code},
    ),
  );
}

/// Every personal GET refused, as for an account in no member feed.
MockNetworkService notMemberApi({String code = 'not_member'}) {
  final m = MockNetworkService();
  when(() => m.get<dynamic>(any())).thenAnswer(
    (i) async => throw refused(i.positionalArguments[0] as String, code: code),
  );
  return m;
}

void main() {
  group('repository', () {
    test('the profile is a visitor, and no action is switched on', () async {
      final features = ServerFeatures.none();
      final repo = httpSubscriptionsRepository(
        notMemberApi(),
        testClock,
        features: features,
      );
      final profile = (await repo.getProfile()).tryGetSuccess();
      expect(profile, isNotNull);
      expect(profile!.role, MemberRole.visitor);
      expect(ServerFeature.values.where(features.allows), isEmpty);
    });

    test('the fee is "not a member", with no application', () async {
      final repo = httpSubscriptionsRepository(notMemberApi(), testClock);
      final m = (await repo.getMembership()).tryGetSuccess();
      expect(m, isNotNull);
      expect(m!.state, MembershipState.notMember);
      expect(m.application, isNull);
    });

    test('Claude: no accounts, blocked because not a member', () async {
      final repo = httpSubscriptionsRepository(notMemberApi(), testClock);
      final c = (await repo.getClaudeAccounts()).tryGetSuccess();
      expect(c, isNotNull);
      expect(c!.accounts, isEmpty);
      expect(c.canAdd, isFalse);
      expect(c.addBlocked, ClaudeAddBlocked.notMember);
    });

    test('any other 403 is still an error', () async {
      final repo = httpSubscriptionsRepository(
        notMemberApi(code: 'forbidden'),
        testClock,
      );
      expect((await repo.getProfile()).isError(), isTrue);
      expect((await repo.getMembership()).isError(), isTrue);
      expect((await repo.getClaudeAccounts()).isError(), isTrue);
    });

    test('isNotMember wants the status AND the code', () {
      expect(
        SubscriptionsRemoteDataSource.isNotMember(refused('/v1/me')),
        isTrue,
      );
      expect(
        SubscriptionsRemoteDataSource.isNotMember(
          refused('/v1/me', code: 'forbidden'),
        ),
        isFalse,
      );
      final options = RequestOptions(path: '/v1/me');
      final notFound = DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: options,
          statusCode: 404,
          data: {'code': 'not_member'},
        ),
      );
      expect(SubscriptionsRemoteDataSource.isNotMember(notFound), isFalse);
      expect(
        SubscriptionsRemoteDataSource.isNotMember(StateError('x')),
        isFalse,
      );
    });
  });

  testWidgets('Planes shows the visitor screen, not an error', (tester) async {
    final repo = httpSubscriptionsRepository(notMemberApi(), testClock);
    final cubit = SubscriptionsCubit(
      getProfile: GetProfileUseCase(repo),
      getMembership: GetMembershipUseCase(repo),
      getClaudeAccounts: GetClaudeAccountsUseCase(repo),
      clock: testClock,
    );
    addTearDown(cubit.close);
    await cubit.load();
    expect(cubit.state.failure, isNull);
    expect(cubit.state.claudeFailure, isNull);

    await tester.pumpMt(
      Scaffold(
        body: PlanesScreen(
          nav: PlanesNavigation.none(),
          claudeNav: ClaudeNav.none(),
          clock: testClock,
          showNextUp: false,
        ),
      ),
      providers: [BlocProvider.value(value: cubit)],
    );
    expect(tester.takeException(), isNull);
    expect(find.text('No eres socio. Una cuota al año.'), findsOneWidget);
    expect(
      find.text('Las cuentas de Claude son para socios. Hazte socio primero.'),
      findsOneWidget,
    );
    expect(find.textContaining('Prohibido'), findsNothing);
  });

  // Other personal paths (events, links...) keep their error card; it says
  // what is going on instead of "Prohibido".
  testWidgets('the error card explains not_member', (tester) async {
    final failure = const FailureMapper().map(refused('/v1/events'));
    expect(failure, isA<GenericFailure>());
    expect(failure.code, 'http_403:not_member');
    late String es;
    late String en;
    Widget probe(void Function(String) out, [Failure? f]) => Builder(
      builder: (context) {
        out((f ?? failure).toLocalizedMessage(context));
        return const SizedBox();
      },
    );
    await tester.pumpMt(probe((s) => es = s));
    await tester.pumpMt(probe((s) => en = s), locale: const Locale('en'));
    expect(es, startsWith('Tu cuenta todavía no figura como socia'));
    expect(en, startsWith("Your account is not on Multitec's member list"));
    final other = const FailureMapper().map(
      refused('/v1/events', code: 'forbidden'),
    );
    late String plain;
    await tester.pumpMt(probe((s) => plain = s, other));
    expect(plain, 'Prohibido.');
  });

  // M-19: claude-seats preselects the tier from `?tier=`.
  group('the chosen tier rides to claude-seats', () {
    MockNetworkService seatsApi(String url) {
      final m = MockNetworkService();
      when(
        () => m.post<dynamic>(
          '/v1/claude/seats',
          data: any<dynamic>(named: 'data'),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          data: {'checkout_url': url},
          statusCode: 200,
          requestOptions: RequestOptions(path: '/v1/claude/seats'),
        ),
      );
      return m;
    }

    setUpAll(() => registerFallbackValue(Options()));

    test('added when the server leaves it out', () async {
      for (final (tier, key) in [
        (ClaudeTier.standard, 'standard'),
        (ClaudeTier.premium, 'premium'),
      ]) {
        final repo = httpSubscriptionsRepository(
          seatsApi('https://claude.multitecua.com/?lang=es'),
          testClock,
        );
        final uri = (await repo.addClaudeAccount(tier)).tryGetSuccess();
        expect(
          uri.toString(),
          'https://claude.multitecua.com/?lang=es&tier=$key',
        );
      }
    });

    test("the server's own tier is kept", () async {
      final repo = httpSubscriptionsRepository(
        seatsApi('https://claude.multitecua.com/?lang=es&tier=standard'),
        testClock,
      );
      final uri = (await repo.addClaudeAccount(
        ClaudeTier.standard,
      )).tryGetSuccess();
      expect(uri!.queryParametersAll['tier'], ['standard']);
    });

    test('another page is not touched', () {
      final stripe = Uri.parse('https://checkout.stripe.com/c/pay/cs_x');
      expect(CheckoutDto.withSeatsTier(stripe, ClaudeTier.standard), stripe);
    });
  });
}

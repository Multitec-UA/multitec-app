import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/payment_page_dtos.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';

import '../../../../helpers/mt_api_mock.dart';
import '../../../../helpers/pump_mt.dart';

void main() {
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
  group('Stripe redirect answers', () {
    test('redirectOf reads {action: redirect, url}', () {
      expect(
        RedirectDto.fromData({
          'action': 'redirect',
          'url': 'https://billing.stripe.com/p/session/x',
        }).toDomain()?.host,
        'billing.stripe.com',
      );
      expect(RedirectDto.fromData({'action': 'done'}).toDomain(), isNull);
      expect(RedirectDto.fromData(null).toDomain(), isNull);
      expect(
        () => RedirectDto.fromData({
          'action': 'redirect',
          'url': 'http://evil.example',
        }).toDomain(),
        throwsFormatException,
      );
    });
  });
}

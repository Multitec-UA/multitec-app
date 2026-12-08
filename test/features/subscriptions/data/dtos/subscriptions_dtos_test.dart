import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/cancel_info_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/me_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/membership_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/payment_page_dtos.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/application_outcome.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancellation_preview.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_role.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';

void main() {
  final now = DateTime(2026, 11, 28, 9);

  group('MeDto', () {
    test('maps a member', () {
      final me = MeDto.fromJson({
        'number': 1042,
        'first_name': 'Lucía',
        'member_until': '2027-05-12',
        'days_left': 165,
        'account_active': true,
        'role': 'junta',
        'email': 'lucia@multitecua.com',
      });
      expect(me.role, MemberRole.junta);
      expect(me.number, 1042);
      expect(me.memberUntil, DateTime(2027, 5, 12));
      final profile = me.toDomain();
      expect(profile.emailDomain, 'multitecua.com');
      expect(profile.firstName, 'Lucía');
    });

    test('a visitor is recognised by state or role', () {
      expect(MeDto.fromJson({'state': 'visitor'}).role, MemberRole.visitor);
      expect(MeDto.fromJson({'role': 'visitor'}).role, MemberRole.visitor);
    });

    test('unknown roles become socio and missing fields do not crash', () {
      final me = MeDto.fromJson({'role': 'wizard'});
      expect(me.role, MemberRole.socio);
      expect(me.toDomain().firstName, '');
    });

    test('email_domain wins over the email address', () {
      expect(
        MeDto.fromJson({
          'email_domain': 'a.org',
          'email': 'x@b.org',
        }).emailDomain,
        'a.org',
      );
      expect(MeDto.fromJson({'email': 'nope'}).emailDomain, isNull);
    });

    test('a wrong type is a type error, as before', () {
      expect(
        () => MeDto.fromJson({'first_name': 3}),
        throwsA(isA<TypeError>()),
      );
    });
  });

  group('MembershipDto', () {
    final me = MeDto.fromJson({'role': 'socio', 'member_until': '2027-05-12'});

    test('maps invoices and derives an active state', () {
      final dto = MembershipDto.fromJson({
        'next_charge': '2027-05-12',
        'cancel_at_period_end': false,
        'amount_cents': 1200,
        'invoices': [
          {
            'id': 'in_1',
            'issued_at': '2026-05-12',
            'amount_cents': 1200,
            'pdf_url': 'https://example.invalid/in_1.pdf',
          },
        ],
      });
      final m = dto.toDomain(me: me, now: now);
      expect(m.state, MembershipState.active);
      expect(m.autoRenew, isTrue);
      expect(m.nextChargeAt, DateTime(2027, 5, 12));
      expect(m.invoices.single.pdfUrl, isNotNull);
      expect(m.lastPayment?.id, 'in_1');
    });

    test('cancel_at_period_end means no automatic renewal', () {
      final m = MembershipDto.fromJson({
        'cancel_at_period_end': true,
        'next_charge': '2027-05-12',
      }).toDomain(me: me, now: now);
      expect(m.state, MembershipState.noAutoRenew);
      expect(m.nextChargeAt, isNull);
    });

    test('application paid_pending_approval wins', () {
      final visitorMe = MeDto.fromJson({'role': 'socio'});
      final m = MembershipDto.fromJson({
        'application': 'paid_pending_approval',
      }).toDomain(me: visitorMe, now: now);
      expect(m.state, MembershipState.pendingApproval);
    });

    test('state past_due means the payment failed', () {
      final m = MembershipDto.fromJson({
        'state': 'past_due',
      }).toDomain(me: me, now: now);
      expect(m.state, MembershipState.paymentFailed);
    });

    test('defaults: 12 EUR, no invoices, an invoice without fields', () {
      final dto = MembershipDto.fromJson({
        'invoices': [<String, dynamic>{}, 'x'],
        'last_payment': 'x',
      });
      expect(dto.amountCents, 1200);
      expect(dto.currency, 'EUR');
      final invoice = dto.toDomain(me: me, now: now).invoices.single;
      expect(invoice.id, '');
      expect(
        invoice.issuedAt,
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      );
      expect(invoice.paid, isTrue);
      expect(invoice.pdfUrl, isNull);
    });

    test('a visitor application becomes a membership with that outcome', () {
      final m = const MembershipApplicationDto(state: 'refunded')
          .toMembership()
          .toDomain(me: MeDto.fromJson({'state': 'visitor'}), now: now);
      expect(m.state, MembershipState.notMember);
      expect(m.application, ApplicationOutcome.refunded);
    });
  });

  group('CancelInfoDto', () {
    test('reads benefits by name and drops unknown ones', () {
      final p = CancelInfoDto.fromJson({
        'access_until': '2027-05-12',
        'kept': ['events', 'wizardry', 3],
        'lost': ['driveFiles'],
      }).toDomain(memberUntil: null, now: now);
      expect(p.accessUntil, DateTime(2027, 5, 12));
      expect(p.kept, [MembershipBenefit.events]);
      expect(p.lost, [MembershipBenefit.driveFiles]);
      expect(p.unaffected, isEmpty);
    });

    test('without access_until it ends on member_until, else now', () {
      final until = DateTime(2027, 1, 2);
      final info = CancelInfoDto.fromJson({'access_until': 'garbage'});
      expect(info.toDomain(memberUntil: until, now: now).accessUntil, until);
      expect(info.toDomain(memberUntil: null, now: now).accessUntil, now);
    });
  });

  group('payment pages', () {
    test('RedirectDto reads {action: redirect, url}', () {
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
      expect(
        () => RedirectDto.fromData({'action': 'redirect'}).toDomain(),
        throwsFormatException,
      );
    });

    test('PageUrlDto needs a url', () {
      expect(
        PageUrlDto.fromJson({
          'url': 'https://pay.example.invalid/x',
        }).toDomain(),
        Uri.parse('https://pay.example.invalid/x'),
      );
      expect(
        () => PageUrlDto.fromJson({'url': ''}).toDomain(),
        throwsFormatException,
      );
      expect(
        () => PageUrlDto.fromJson({'url': 3}).toDomain(),
        throwsFormatException,
      );
    });

    test('CheckoutDto must be https and lands on the tier', () {
      expect(
        () => CheckoutDto.fromJson({
          'checkout_url': 'javascript:alert(1)',
        }).toDomain(ClaudeTier.standard),
        throwsFormatException,
      );
      expect(
        () => const CheckoutDto().toDomain(ClaudeTier.standard),
        throwsFormatException,
      );
      expect(
        CheckoutDto.fromJson({
          'checkout_url': 'https://claude.multitecua.com/?lang=es',
        }).toDomain(ClaudeTier.standard).toString(),
        'https://claude.multitecua.com/?lang=es&tier=standard',
      );
      final stripe = Uri.parse('https://checkout.stripe.com/c/pay/cs_x');
      expect(CheckoutDto.withSeatsTier(stripe, ClaudeTier.standard), stripe);
    });
  });
}

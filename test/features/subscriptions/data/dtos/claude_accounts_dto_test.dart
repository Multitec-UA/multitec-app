import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/claude_accounts_dto.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';

/// The contract example of DESIGN-V2 ("API contract", `GET /claude/seats`).
Map<String, dynamic> contractJson() => {
  'seats': [
    {
      'id': 'sub_A1',
      'tier': 'premium',
      'state': 'active',
      'workspace': {'key': 'main', 'name': 'MultitecUA', 'charge_day': 28},
      'price_cents': 4500,
      'currency': 'EUR',
      'next_charge': {'date': '2026-12-28', 'amount_cents': 4500},
      'access_until': null,
      'card': {'brand': 'visa', 'last4': '4242'},
      'can_cancel': true,
      'can_resume': false,
    },
    {
      'id': 'sub_B2',
      'tier': 'standard',
      'state': 'past_due',
      'workspace': {
        'key': 'second',
        'name': 'Multitecua-Teams',
        'charge_day': 26,
      },
      'price_cents': 1000,
      'currency': 'EUR',
      'next_charge': {'date': '2026-12-26', 'amount_cents': 1000},
      'payment_failed_at': '2026-11-26',
      'amount_due_cents': 1000,
      'can_cancel': true,
      'can_resume': false,
    },
    // Unknown tier: the row is dropped, the screen still works.
    {
      'id': 'sub_C3',
      'tier': 'gold',
      'state': 'active',
      'workspace': {'key': 'x', 'name': 'X'},
    },
  ],
  'month_total_cents': 5500,
  'upcoming': [
    {
      'seat_id': 'sub_B2',
      'date': '2026-11-26',
      'amount_cents': 1000,
      'due': true,
    },
    {'seat_id': 'sub_B2', 'date': '2026-12-26', 'amount_cents': 1000},
    {'seat_id': 'sub_A1', 'date': '2026-12-28', 'amount_cents': 4500},
  ],
  'tiers': {
    'standard': {'price_cents': 1000, 'usage': '1.25', 'available': true},
    'premium': {
      'price_cents': 4500,
      'usage': '6.25',
      'list_price_cents': 9000,
      'available': true,
    },
  },
  'can_add': false,
  'add_blocked': 'all_workspaces_taken',
  'add_frees_on': null,
  'next_workspace': null,
  'first_charge': null,
  'capacity': {'free': 23, 'total': 150},
  'feed_age_seconds': 120,
};

void main() {
  group('GET /claude/seats parsing', () {
    test('reads every account with its own espacio and day', () {
      final c = ClaudeAccountsDto.fromJson(contractJson()).toDomain();
      expect(c.count, 2);
      expect(c.accounts.first.workspace.name, 'MultitecUA');
      expect(c.accounts.first.nextChargeDate, DateTime(2026, 12, 28));
      expect(c.accounts.last.workspace.chargeDay, 26);
      expect(c.accounts.last.state, ClaudeAccountState.pastDue);
      expect(c.pastDue?.id, 'sub_B2');
      expect(c.monthTotalCents, 5500);
      expect(c.addBlocked, ClaudeAddBlocked.allWorkspacesTaken);
      expect(c.canAdd, isFalse);
      expect(c.upcoming.first.due, isTrue);
      expect(c.nextCharge?.date, DateTime(2026, 12, 26));
      expect(c.tiers[ClaudeTier.premium]?.listPriceCents, 9000);
      expect(c.capacityFree, 23);
    });

    test('a first account gets the quote of its espacio', () {
      final c = ClaudeAccountsDto.fromJson({
        'seats': <Object>[],
        'can_add': true,
        'next_workspace': {
          'key': 'main',
          'name': 'MultitecUA',
          'charge_day': 28,
        },
        'first_charge': {
          'standard': {
            'amount_cents': 967,
            'days': 29,
            'anchor': '2026-12-28',
            'free_start': false,
          },
          'premium': {
            'amount_cents': 4350,
            'days': 29,
            'anchor': '2026-12-28',
            'free_start': false,
          },
        },
      }).toDomain();
      expect(c.isEmpty, isTrue);
      expect(c.nextWorkspace?.chargeDay, 28);
      expect(c.firstCharge[ClaudeTier.premium]?.amountCents, 4350);
      expect(c.firstCharge[ClaudeTier.standard]?.amountCents, 967);
    });

    test('garbage never throws', () {
      final c = ClaudeAccountsDto.fromJson({
        'seats': 'x',
        'upcoming': 3,
      }).toDomain();
      expect(c.isEmpty, isTrue);
      expect(c.monthTotalCents, 0);
    });
  });
}

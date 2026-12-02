import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/junta/data/dtos/junta_dtos.dart';

void main() {
  test('summary: numbers, anything else is 0', () {
    final s = JuntaSummaryDto.fromJson({
      'members_count': 268,
      'pending_approvals': 2.0,
      'renewals_due': 'x',
      'seats_used': 127,
      'seats_total': 150,
    }).toDomain();
    expect(s.membersCount, 268);
    expect(s.pendingApprovals, 2);
    expect(s.renewalsDue, 0);
    expect(s.seatsUsed, 127);
    expect(s.seatsTotal, 150);
  });

  test('approval and service health: empty defaults', () {
    final a = PendingApprovalDto.fromJson({
      'id': 'ap',
      'first_name': 'Ana',
      'paid_hours_ago': 6,
      'hours_left': 42,
    }).toDomain();
    expect(
      [a.id, a.firstName, a.paidHoursAgo, a.hoursLeft],
      ['ap', 'Ana', 6, 42],
    );
    final empty = PendingApprovalDto.fromJson({}).toDomain();
    expect([empty.id, empty.firstName, empty.hoursLeft], ['', '', 0]);
    final h = ServiceHealthDto.fromJson({}).toDomain();
    expect(h.name, '');
    expect(h.ok, isFalse);
  });
}

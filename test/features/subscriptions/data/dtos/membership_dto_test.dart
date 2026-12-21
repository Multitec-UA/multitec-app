import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/me_dto.dart';
import 'package:multitec_app/features/subscriptions/data/dtos/membership_dto.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
  group('partial failures', () {
    test('invoices_unavailable is read from the membership payload', () {
      final dto = MembershipDto.fromJson({'invoices_unavailable': true});
      final m = dto.toDomain(
        me: MeDto.fromJson({'role': 'member'}),
        now: testNow,
      );
      expect(m.invoicesUnavailable, isTrue);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';

void main() {
  const failure = NetworkFailure();

  test('copyWith: null clears a field, leaving it out keeps it', () {
    final s = const SubscriptionsState(
      status: RequestStatus.failure,
      failure: failure,
      claudeFailure: failure,
    ).copyWith(failure: null);
    expect(s.failure, isNull);
    expect(s.claudeFailure, failure);
    expect(s.status, RequestStatus.failure);
  });

  test('equal fields are equal states', () {
    final at = DateTime(2026, 11, 28);
    expect(
      SubscriptionsState(status: RequestStatus.success, lastUpdated: at),
      SubscriptionsState(status: RequestStatus.success, lastUpdated: at),
    );
    expect(
      const SubscriptionsState(),
      isNot(const SubscriptionsState(status: RequestStatus.loading)),
    );
  });

  test('Claude failing alone is not stale data', () {
    const s = SubscriptionsState(
      status: RequestStatus.failure,
      claudeFailure: failure,
    );
    expect(s.claudeMissing, isTrue);
    expect(s.isStale, isFalse);
  });
}

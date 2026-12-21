import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancel_reason.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';

class CancelMembershipUseCase {
  const CancelMembershipUseCase(this._repository);

  final SubscriptionsRepository _repository;

  Future<Result<Uri?, Failure>> call({CancelReason? reason}) =>
      _repository.cancel(reason: reason);
}

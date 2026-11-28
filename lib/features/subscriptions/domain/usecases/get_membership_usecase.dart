import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';

class GetMembershipUseCase {
  const GetMembershipUseCase(this._repository);

  final SubscriptionsRepository _repository;

  Future<Result<MembershipSubscription, Failure>> call() =>
      _repository.getMembership();
}

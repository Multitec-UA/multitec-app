import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';

class OpenBillingPortalUseCase {
  const OpenBillingPortalUseCase(this._repository);

  final SubscriptionsRepository _repository;

  /// The fee's portal. Each Claude account has its own
  /// ([SubscriptionsRepository.claudeAccountPortal]).
  Future<Result<Uri, Failure>> call() => _repository.openBillingPortal();
}

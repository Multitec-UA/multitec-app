import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';

class OpenClaudeAccountPortalUseCase {
  const OpenClaudeAccountPortalUseCase(this._repository);

  final SubscriptionsRepository _repository;

  /// Card and receipts of the account [id]: its own Stripe portal.
  Future<Result<Uri, Failure>> call(String id) =>
      _repository.claudeAccountPortal(id);
}

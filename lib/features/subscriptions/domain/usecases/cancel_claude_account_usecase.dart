import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';

class CancelClaudeAccountUseCase {
  const CancelClaudeAccountUseCase(this._repository);

  final SubscriptionsRepository _repository;

  /// Cancels the account [id] only. An address means "finish in Stripe".
  Future<Result<Uri?, Failure>> call(String id) =>
      _repository.cancelClaudeAccount(id);
}

import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';

class ResumeClaudeAccountUseCase {
  const ResumeClaudeAccountUseCase(this._repository);

  final SubscriptionsRepository _repository;

  /// Keeps the account [id] that was cancelling. An address means "finish
  /// in Stripe".
  Future<Result<Uri?, Failure>> call(String id) =>
      _repository.resumeClaudeAccount(id);
}

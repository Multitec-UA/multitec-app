import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';

class JoinClaudeWaitlistUseCase {
  const JoinClaudeWaitlistUseCase(this._repository);

  final SubscriptionsRepository _repository;

  Future<Result<Unit, Failure>> call() => _repository.joinClaudeWaitlist();
}

import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_accounts.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';

class GetClaudeAccountsUseCase {
  const GetClaudeAccountsUseCase(this._repository);

  final SubscriptionsRepository _repository;

  Future<Result<ClaudeAccounts, Failure>> call() =>
      _repository.getClaudeAccounts();
}

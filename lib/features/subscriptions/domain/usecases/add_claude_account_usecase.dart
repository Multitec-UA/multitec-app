import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';

class AddClaudeAccountUseCase {
  const AddClaudeAccountUseCase(this._repository);

  final SubscriptionsRepository _repository;

  /// The checkout page of a new account of [tier].
  Future<Result<Uri, Failure>> call(ClaudeTier tier) =>
      _repository.addClaudeAccount(tier);
}

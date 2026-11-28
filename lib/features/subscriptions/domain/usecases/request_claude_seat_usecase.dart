import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';

class RequestClaudeSeatUseCase {
  const RequestClaudeSeatUseCase(this._repository);

  final SubscriptionsRepository _repository;

  Future<Result<Uri, Failure>> call(ClaudeTier tier) =>
      _repository.requestClaudeSeat(tier);
}

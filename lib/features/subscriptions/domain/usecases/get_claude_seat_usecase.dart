import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';

class GetClaudeSeatUseCase {
  const GetClaudeSeatUseCase(this._repository);

  final SubscriptionsRepository _repository;

  Future<Result<ClaudeSeat, Failure>> call() => _repository.getClaudeSeat();
}

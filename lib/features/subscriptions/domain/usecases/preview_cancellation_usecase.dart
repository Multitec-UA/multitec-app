import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/cancellation_preview.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/subscriptions_repository.dart';

class PreviewCancellationUseCase {
  const PreviewCancellationUseCase(this._repository);

  final SubscriptionsRepository _repository;

  Future<Result<CancellationPreview, Failure>> call() =>
      _repository.previewCancellation();
}

import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/links/domain/repositories/links_repository.dart';

class GetLinksUseCase {
  const GetLinksUseCase(this._repository);

  final LinksRepository _repository;

  /// Every link, or only those of [category].
  Future<Result<List<QuickLink>, Failure>> call({
    QuickLinkCategory? category,
  }) async {
    final result = await _repository.getLinks();
    if (category == null) return result;
    return result.mapSuccess(
      (links) => links.where((l) => l.category == category).toList(),
    );
  }
}

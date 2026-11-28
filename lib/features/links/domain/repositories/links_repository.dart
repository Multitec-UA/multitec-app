import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';

abstract class LinksRepository {
  Future<Result<List<QuickLink>, Failure>> getLinks();

  Future<Result<QuickLink, Failure>> setFavourite(
    String linkId, {
    required bool favourite,
  });
}

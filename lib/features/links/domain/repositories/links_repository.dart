// A port: the domain names it and the data layer fills it, so it stays a
// class even with one member.
// ignore_for_file: one_member_abstracts

import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';

abstract class LinksRepository {
  Future<Result<List<QuickLink>, Failure>> getLinks();
}

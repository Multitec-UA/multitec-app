import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/junta/domain/entities/junta_summary.dart';

// ignore: one_member_abstracts
abstract class JuntaRepository {
  Future<Result<JuntaSummary, Failure>> getSummary();
}

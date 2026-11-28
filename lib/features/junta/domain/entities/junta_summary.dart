import 'package:freezed_annotation/freezed_annotation.dart';

part 'junta_summary.freezed.dart';

/// Aggregates only: the board never sees a member's data here.
@freezed
abstract class JuntaSummary with _$JuntaSummary {
  const factory JuntaSummary({
    required int membersCount,
    required int pendingApprovals,
    required int renewalsDue,
    required int seatsUsed,
    required int seatsTotal,
  }) = _JuntaSummary;
}

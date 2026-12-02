import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/junta/domain/entities/junta_summary.dart';
import 'package:multitec_app/features/junta/domain/entities/pending_approval.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';

part 'junta_state.freezed.dart';

@freezed
abstract class JuntaState with _$JuntaState {
  const factory JuntaState({
    @Default(RequestStatus.initial) RequestStatus status,
    JuntaSummary? summary,
    @Default(<PendingApproval>[]) List<PendingApproval> approvals,
    @Default(<ServiceHealth>[]) List<ServiceHealth> health,

    /// The board's own links.
    @Default(<QuickLink>[]) List<QuickLink> links,
    DateTime? lastUpdated,
    Failure? failure,
  }) = _JuntaState;

  const JuntaState._();

  bool get hasData => summary != null;
  bool get isError => !hasData && status.isFailure;
}

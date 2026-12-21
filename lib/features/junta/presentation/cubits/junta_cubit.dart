import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/junta/domain/usecases/decide_approval_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_junta_summary_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_pending_approvals_usecase.dart';
import 'package:multitec_app/features/junta/domain/usecases/get_service_health_usecase.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_state.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/links/domain/usecases/get_links_usecase.dart';

/// The board tab: aggregates, pending applications, house services and the
/// board's links. Each part that arrives is kept even when another fails.
class JuntaCubit extends SafeCubit<JuntaState> {
  JuntaCubit({
    required GetJuntaSummaryUseCase getSummary,
    required GetPendingApprovalsUseCase getApprovals,
    required GetServiceHealthUseCase getHealth,
    required GetLinksUseCase getLinks,
    required DecideApprovalUseCase decide,
    required Clock clock,
  }) : _getSummary = getSummary,
       _getApprovals = getApprovals,
       _getHealth = getHealth,
       _getLinks = getLinks,
       _decide = decide,
       _clock = clock,
       super(const JuntaState());

  final GetJuntaSummaryUseCase _getSummary;
  final GetPendingApprovalsUseCase _getApprovals;
  final GetServiceHealthUseCase _getHealth;
  final GetLinksUseCase _getLinks;
  final DecideApprovalUseCase _decide;
  final Clock _clock;

  Future<void> load() async {
    final run = startRun();
    emit(state.copyWith(status: RequestStatus.loading, failure: null));
    final (summary, approvals, health, links) = await (
      _getSummary(),
      _getApprovals(),
      _getHealth(),
      _getLinks(category: QuickLinkCategory.board),
    ).wait;
    // A newer load (language switch, pull to refresh, a decision) started
    // meanwhile: its answer wins.
    if (!isLatestRun(run)) return;
    var next = state;
    Failure? failure;
    summary.when((v) => next = next.copyWith(summary: v), (f) => failure ??= f);
    approvals.when(
      (v) => next = next.copyWith(approvals: v),
      (f) => failure ??= f,
    );
    health.when((v) => next = next.copyWith(health: v), (f) => failure ??= f);
    links.when((v) => next = next.copyWith(links: v), (f) => failure ??= f);
    emit(
      failure == null
          ? next.copyWith(
              status: RequestStatus.success,
              lastUpdated: _clock(),
              failure: null,
            )
          : next.copyWith(status: RequestStatus.failure, failure: failure),
    );
  }

  Future<void> decide(String id, {required bool approve}) async {
    final r = await _decide(id, approve: approve);
    await r.when((_) => load(), (f) async => emit(state.copyWith(failure: f)));
  }
}

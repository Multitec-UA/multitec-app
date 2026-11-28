import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/junta/domain/entities/junta_summary.dart';
import 'package:multitec_app/features/junta/domain/entities/pending_approval.dart';
import 'package:multitec_app/features/junta/domain/repositories/junta_repository.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/links/domain/repositories/links_repository.dart';

class JuntaState {
  const JuntaState({
    this.status = RequestStatus.initial,
    this.summary,
    this.approvals = const [],
    this.health = const [],
    this.links = const [],
    this.lastUpdated,
    this.failure,
  });

  final RequestStatus status;
  final JuntaSummary? summary;
  final List<PendingApproval> approvals;
  final List<ServiceHealth> health;
  final List<QuickLink> links;
  final DateTime? lastUpdated;
  final Failure? failure;

  bool get hasData => summary != null;
  bool get isError => !hasData && status.isFailure;

  JuntaState copyWith({
    RequestStatus? status,
    JuntaSummary? summary,
    List<PendingApproval>? approvals,
    List<ServiceHealth>? health,
    List<QuickLink>? links,
    DateTime? lastUpdated,
    Object? failure = _keep,
  }) => JuntaState(
    status: status ?? this.status,
    summary: summary ?? this.summary,
    approvals: approvals ?? this.approvals,
    health: health ?? this.health,
    links: links ?? this.links,
    lastUpdated: lastUpdated ?? this.lastUpdated,
    failure: identical(failure, _keep) ? this.failure : failure as Failure?,
  );
}

const Object _keep = Object();

class JuntaCubit extends SafeCubit<JuntaState> {
  JuntaCubit(this._repo, this._links, this._clock) : super(const JuntaState());

  final JuntaRepository _repo;
  final LinksRepository _links;
  final Clock _clock;

  Future<void> load() async {
    emit(state.copyWith(status: RequestStatus.loading, failure: null));
    final (summary, approvals, health, links) = await (
      _repo.getSummary(),
      _repo.getPendingApprovals(),
      _repo.getServiceHealth(),
      _links.getLinks(),
    ).wait;
    var next = state;
    Failure? failure;
    summary.when((v) => next = next.copyWith(summary: v), (f) => failure ??= f);
    approvals.when(
      (v) => next = next.copyWith(approvals: v),
      (f) => failure ??= f,
    );
    health.when((v) => next = next.copyWith(health: v), (f) => failure ??= f);
    links.when(
      (v) => next = next.copyWith(
        links: v.where((l) => l.category == QuickLinkCategory.board).toList(),
      ),
      (f) => failure ??= f,
    );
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
    final r = await _repo.decide(id, approve: approve);
    await r.when((_) => load(), (f) async => emit(state.copyWith(failure: f)));
  }
}

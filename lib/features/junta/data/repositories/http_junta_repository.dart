import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_json.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/junta/domain/entities/junta_summary.dart';
import 'package:multitec_app/features/junta/domain/entities/pending_approval.dart';
import 'package:multitec_app/features/junta/domain/repositories/junta_repository.dart';

/// `GET /v1/junta/*`: aggregates only; the server refuses anyone who is not
/// on the board.
class HttpJuntaRepository implements JuntaRepository {
  HttpJuntaRepository(this._api);

  final NetworkService _api;

  @override
  Future<Result<JuntaSummary, Failure>> getSummary() => guardAsync(() async {
    final j = await _api.getJson('/v1/junta/summary');
    return JuntaSummary(
      membersCount: asInt(j['members_count']),
      pendingApprovals: asInt(j['pending_approvals']),
      renewalsDue: asInt(j['renewals_due']),
      seatsUsed: asInt(j['seats_used']),
      seatsTotal: asInt(j['seats_total']),
    );
  }, hint: 'HttpJuntaRepository.getSummary');

  @override
  Future<Result<List<PendingApproval>, Failure>> getPendingApprovals() =>
      guardAsync(
        () async => [
          for (final a in await _api.getList(
            '/v1/junta/approvals',
            'approvals',
          ))
            PendingApproval(
              id: a['id'] as String? ?? '',
              firstName: a['first_name'] as String? ?? '',
              paidHoursAgo: asInt(a['paid_hours_ago']),
              hoursLeft: asInt(a['hours_left']),
            ),
        ],
        hint: 'HttpJuntaRepository.getPendingApprovals',
      );

  @override
  Future<Result<List<ServiceHealth>, Failure>> getServiceHealth() => guardAsync(
    () async => [
      for (final s in await _api.getList('/v1/junta/services', 'services'))
        ServiceHealth(
          name: s['name'] as String? ?? '',
          ok: s['ok'] as bool? ?? false,
        ),
    ],
    hint: 'HttpJuntaRepository.getServiceHealth',
  );

  @override
  Future<Result<Unit, Failure>> decide(
    String id, {
    required bool approve,
  }) async => const Error(AppFailure(code: 'not_available'));
}

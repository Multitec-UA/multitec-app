import 'package:multitec_app/core/network/api_refusal.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_json.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/junta/data/dtos/junta_dtos.dart';

/// `GET /v1/junta/*`: aggregates only; the server refuses anyone who is not
/// on the board.
class JuntaRemoteDataSource {
  JuntaRemoteDataSource(this._api);

  final NetworkService _api;

  Future<JuntaSummaryDto> getSummary() async =>
      JuntaSummaryDto.fromJson(await _api.getJson('/v1/junta/summary'));

  Future<List<PendingApprovalDto>> getPendingApprovals() async => [
    for (final a in await _api.getList('/v1/junta/approvals', 'approvals'))
      PendingApprovalDto.fromJson(a),
  ];

  Future<List<ServiceHealthDto>> getServiceHealth() async => [
    for (final s in await _api.getList('/v1/junta/services', 'services'))
      ServiceHealthDto.fromJson(s),
  ];

  /// Approving or rejecting happens on the web for now.
  Future<void> decide(String id, {required bool approve}) async =>
      throw const ApiRefusal('not_available');
}

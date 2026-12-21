import 'package:multitec_app/features/junta/data/datasources/junta_remote_datasource.dart';
import 'package:multitec_app/features/junta/data/dtos/junta_dtos.dart';

/// The demo build's board view. A decision removes the application for the
/// session.
class JuntaMockDataSource implements JuntaRemoteDataSource {
  JuntaMockDataSource();

  final List<PendingApprovalDto> _pending = [
    const PendingApprovalDto(
      id: 'ap-1',
      firstName: 'Marcos',
      paidHoursAgo: 6,
      hoursLeft: 42,
    ),
    const PendingApprovalDto(
      id: 'ap-2',
      firstName: 'Irene',
      paidHoursAgo: 20,
      hoursLeft: 28,
    ),
    const PendingApprovalDto(
      id: 'ap-3',
      firstName: 'Pablo',
      paidHoursAgo: 28,
      hoursLeft: 20,
    ),
  ];

  @override
  Future<JuntaSummaryDto> getSummary() async => JuntaSummaryDto(
    membersCount: 268,
    pendingApprovals: _pending.length,
    renewalsDue: 14,
    seatsUsed: 127,
    seatsTotal: 150,
  );

  @override
  Future<List<PendingApprovalDto>> getPendingApprovals() async =>
      List.unmodifiable(_pending);

  @override
  Future<List<ServiceHealthDto>> getServiceHealth() async => const [
    ServiceHealthDto(name: 'Minecraft', ok: true),
    ServiceHealthDto(name: 'Biblioteca', ok: true),
    ServiceHealthDto(name: 'Copias de seguridad', ok: true),
  ];

  @override
  Future<void> decide(String id, {required bool approve}) async =>
      _pending.removeWhere((p) => p.id == id);
}

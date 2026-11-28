import 'package:freezed_annotation/freezed_annotation.dart';

part 'service_status.freezed.dart';

@freezed
abstract class AllowedIp with _$AllowedIp {
  const factory AllowedIp({
    required String id,
    required String label,

    /// Partly hidden address, e.g. `88.22.•••.•••`.
    required String maskedIp,
    required DateTime addedAt,
  }) = _AllowedIp;
}

/// Minecraft server as a member sees it.
@freezed
abstract class ServiceStatus with _$ServiceStatus {
  const factory ServiceStatus({
    required bool online,
    required int playersOnline,
    required int playersMax,
    required String version,
    @Default(<AllowedIp>[]) List<AllowedIp> myAllowedIps,

    /// Until when my access lasts (365 days from the last allow).
    DateTime? accessUntil,
    @Default(true) bool currentIpAllowed,
    @Default(10) int maxIps,
  }) = _ServiceStatus;
}

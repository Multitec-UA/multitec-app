import 'package:freezed_annotation/freezed_annotation.dart';

part 'service_status.freezed.dart';

@freezed
abstract class AllowedIp with _$AllowedIp {
  const factory AllowedIp({required String id, required String label}) =
      _AllowedIp;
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
  }) = _ServiceStatus;
}

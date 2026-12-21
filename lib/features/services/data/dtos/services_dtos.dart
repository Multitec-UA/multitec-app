// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/network/json_readers.dart';
import 'package:multitec_app/features/services/domain/entities/cloud_app.dart';
import 'package:multitec_app/features/services/domain/entities/service_highlights.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';

part 'services_dtos.freezed.dart';
part 'services_dtos.g.dart';

/// `GET /v1/minecraft`: the server and the member's allowed addresses.
@Freezed(toJson: false)
abstract class MinecraftDto with _$MinecraftDto {
  const factory MinecraftDto({
    @Default(false) bool online,
    @JsonKey(name: 'players_online', fromJson: readIntOrZero)
    @Default(0)
    int playersOnline,
    @JsonKey(name: 'players_max', fromJson: readIntOrZero)
    @Default(0)
    int playersMax,
    @Default('') String version,
    @JsonKey(name: 'access_until', fromJson: readDate) DateTime? accessUntil,
    @JsonKey(name: 'max_ips', fromJson: _readMaxIps) @Default(10) int maxIps,
    @JsonKey(fromJson: _readAddresses)
    @Default(<AllowedIpDto>[])
    List<AllowedIpDto> addresses,

    /// Not sent by the server (the screen then assumes it is); only the demo
    /// knows.
    @JsonKey(includeFromJson: false) @Default(true) bool currentIpAllowed,
  }) = _MinecraftDto;

  const MinecraftDto._();

  factory MinecraftDto.fromJson(Map<String, dynamic> json) =>
      _$MinecraftDtoFromJson(json);

  ServiceStatus toDomain() => ServiceStatus(
    online: online,
    playersOnline: playersOnline,
    playersMax: playersMax,
    version: version,
    accessUntil: accessUntil,
    maxIps: maxIps,
    myAllowedIps: [for (final a in addresses) a.toDomain()],
    currentIpAllowed: currentIpAllowed,
  );
}

/// One allowed address; one without a date reads as 1970.
@Freezed(toJson: false)
abstract class AllowedIpDto with _$AllowedIpDto {
  const factory AllowedIpDto({
    @Default('') String id,
    @Default('') String label,
    @JsonKey(name: 'masked_ip') @Default('') String maskedIp,
    @JsonKey(name: 'added_at', fromJson: readDate) DateTime? addedAt,
  }) = _AllowedIpDto;

  const AllowedIpDto._();

  factory AllowedIpDto.fromJson(Map<String, dynamic> json) =>
      _$AllowedIpDtoFromJson(json);

  AllowedIp toDomain() => AllowedIp(
    id: id,
    label: label,
    maskedIp: maskedIp,
    addedAt: addedAt ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
  );
}

/// One entry of `GET /v1/services/apps`.
@Freezed(toJson: false)
abstract class CloudAppDto with _$CloudAppDto {
  const factory CloudAppDto({
    @Default('') String name,
    @Default('') String url,
    @JsonKey(fromJson: readString) String? status,
    @JsonKey(name: 'quota_used', fromJson: _readQuota)
    @Default(0)
    double quotaUsed,
  }) = _CloudAppDto;

  const CloudAppDto._();

  factory CloudAppDto.fromJson(Map<String, dynamic> json) =>
      _$CloudAppDtoFromJson(json);

  CloudApp toDomain() => CloudApp(
    name: name,
    url: Uri.parse(url),
    status:
        CloudAppStatus.values.where((s) => s.name == status).firstOrNull ??
        CloudAppStatus.stopped,
    quotaUsed: quotaUsed,
  );
}

/// `GET /v1/services/highlights`.
@Freezed(toJson: false)
abstract class ServiceHighlightsDto with _$ServiceHighlightsDto {
  const factory ServiceHighlightsDto({
    @JsonKey(name: 'library_books', fromJson: readIntOrZero)
    @Default(0)
    int libraryBooks,
    @JsonKey(name: 'discord_online', fromJson: readIntOrZero)
    @Default(0)
    int discordOnline,
    @JsonKey(name: 'drive_new_docs', fromJson: readIntOrZero)
    @Default(0)
    int driveNewDocs,
  }) = _ServiceHighlightsDto;

  const ServiceHighlightsDto._();

  factory ServiceHighlightsDto.fromJson(Map<String, dynamic> json) =>
      _$ServiceHighlightsDtoFromJson(json);

  ServiceHighlights toDomain() => ServiceHighlights(
    libraryBooks: libraryBooks,
    discordOnline: discordOnline,
    driveNewDocs: driveNewDocs,
  );
}

int _readMaxIps(Object? raw) => readInt(raw) ?? 10;

double _readQuota(Object? raw) => (raw as num?)?.toDouble() ?? 0;

List<AllowedIpDto> _readAddresses(Object? raw) => [
  for (final a
      in (raw as List<dynamic>? ?? const []).whereType<Map<String, dynamic>>())
    AllowedIpDto.fromJson(a),
];

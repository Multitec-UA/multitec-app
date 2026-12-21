// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'services_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MinecraftDto _$MinecraftDtoFromJson(Map<String, dynamic> json) =>
    _MinecraftDto(
      online: json['online'] as bool? ?? false,
      playersOnline: json['players_online'] == null
          ? 0
          : readIntOrZero(json['players_online']),
      playersMax: json['players_max'] == null
          ? 0
          : readIntOrZero(json['players_max']),
      version: json['version'] as String? ?? '',
      accessUntil: readDate(json['access_until']),
      maxIps: json['max_ips'] == null ? 10 : _readMaxIps(json['max_ips']),
      addresses: json['addresses'] == null
          ? const <AllowedIpDto>[]
          : _readAddresses(json['addresses']),
    );

_AllowedIpDto _$AllowedIpDtoFromJson(Map<String, dynamic> json) =>
    _AllowedIpDto(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      maskedIp: json['masked_ip'] as String? ?? '',
      addedAt: readDate(json['added_at']),
    );

_CloudAppDto _$CloudAppDtoFromJson(Map<String, dynamic> json) => _CloudAppDto(
  name: json['name'] as String? ?? '',
  url: json['url'] as String? ?? '',
  status: readString(json['status']),
  quotaUsed: json['quota_used'] == null ? 0 : _readQuota(json['quota_used']),
);

_ServiceHighlightsDto _$ServiceHighlightsDtoFromJson(
  Map<String, dynamic> json,
) => _ServiceHighlightsDto(
  libraryBooks: json['library_books'] == null
      ? 0
      : readIntOrZero(json['library_books']),
  discordOnline: json['discord_online'] == null
      ? 0
      : readIntOrZero(json['discord_online']),
  driveNewDocs: json['drive_new_docs'] == null
      ? 0
      : readIntOrZero(json['drive_new_docs']),
);

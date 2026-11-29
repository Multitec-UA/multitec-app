import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_json.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/services/domain/entities/cloud_app.dart';
import 'package:multitec_app/features/services/domain/entities/service_highlights.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';

/// `GET /v1/minecraft`, `/v1/services/apps`, `/v1/services/highlights`.
/// Allowing or removing an address happens on minecraft.multitecua.com.
class HttpServicesRepository implements ServicesRepository {
  HttpServicesRepository(this._api);

  final NetworkService _api;

  static ServiceStatus minecraftFromJson(Map<String, dynamic> j) =>
      ServiceStatus(
        online: j['online'] as bool? ?? false,
        playersOnline: asInt(j['players_online']),
        playersMax: asInt(j['players_max']),
        version: j['version'] as String? ?? '',
        accessUntil: parseDate(j['access_until']),
        maxIps: asInt(j['max_ips'], 10),
        myAllowedIps: [
          for (final a
              in (j['addresses'] as List<dynamic>? ?? const [])
                  .whereType<Map<String, dynamic>>())
            AllowedIp(
              id: a['id'] as String? ?? '',
              label: a['label'] as String? ?? '',
              maskedIp: a['masked_ip'] as String? ?? '',
              addedAt:
                  parseDate(a['added_at']) ??
                  DateTime.fromMillisecondsSinceEpoch(0),
            ),
        ],
      );

  @override
  Future<Result<ServiceStatus, Failure>> getMinecraftStatus() => guardAsync(
    () async => minecraftFromJson(await _api.getJson('/v1/minecraft')),
    hint: 'HttpServicesRepository.getMinecraftStatus',
  );

  @override
  Future<Result<List<CloudApp>, Failure>> getCloudApps() => guardAsync(
    () async => [
      for (final a in await _api.getList('/v1/services/apps', 'apps'))
        CloudApp(
          name: a['name'] as String? ?? '',
          url: Uri.parse(a['url'] as String? ?? ''),
          status:
              CloudAppStatus.values
                  .where((s) => s.name == a['status'])
                  .firstOrNull ??
              CloudAppStatus.stopped,
          quotaUsed: (a['quota_used'] as num?)?.toDouble() ?? 0,
        ),
    ],
    hint: 'HttpServicesRepository.getCloudApps',
  );

  @override
  Future<Result<ServiceHighlights, Failure>> getHighlights() =>
      guardAsync(() async {
        final j = await _api.getJson('/v1/services/highlights');
        return ServiceHighlights(
          libraryBooks: asInt(j['library_books']),
          discordOnline: asInt(j['discord_online']),
          driveNewDocs: asInt(j['drive_new_docs']),
        );
      }, hint: 'HttpServicesRepository.getHighlights');

  @override
  Future<Result<ServiceStatus, Failure>> allowMyIp({String? label}) async =>
      const Error(AppFailure(code: 'not_available'));

  @override
  Future<Result<ServiceStatus, Failure>> removeAllowedIp(String id) async =>
      const Error(AppFailure(code: 'not_available'));
}

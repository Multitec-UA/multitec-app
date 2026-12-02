import 'package:multitec_app/core/network/api_refusal.dart';
import 'package:multitec_app/core/network/apis/mt_api/mt_api_json.dart';
import 'package:multitec_app/core/network/network_service.dart';
import 'package:multitec_app/features/services/data/dtos/services_dtos.dart';

/// `GET /v1/minecraft`, `/v1/services/apps`, `/v1/services/highlights`.
/// Allowing or removing an address happens on minecraft.multitecua.com.
class ServicesRemoteDataSource {
  ServicesRemoteDataSource(this._api);

  final NetworkService _api;

  Future<MinecraftDto> getMinecraftStatus() async =>
      MinecraftDto.fromJson(await _api.getJson('/v1/minecraft'));

  Future<List<CloudAppDto>> getCloudApps() async => [
    for (final a in await _api.getList('/v1/services/apps', 'apps'))
      CloudAppDto.fromJson(a),
  ];

  Future<ServiceHighlightsDto> getHighlights() async =>
      ServiceHighlightsDto.fromJson(
        await _api.getJson('/v1/services/highlights'),
      );

  Future<MinecraftDto> allowMyIp({String? label}) async =>
      throw const ApiRefusal('not_available');

  Future<MinecraftDto> removeAllowedIp(String id) async =>
      throw const ApiRefusal('not_available');
}

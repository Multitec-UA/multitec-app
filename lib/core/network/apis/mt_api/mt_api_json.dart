import 'package:multitec_app/core/network/network_service.dart';

/// Small helpers shared by the Http repositories of the member API.
extension MtApiJson on NetworkService {
  Future<Map<String, dynamic>> getJson(String path) async {
    final r = await get<dynamic>(path);
    final data = r.data;
    if (data is Map<String, dynamic>) return data;
    throw const FormatException('Expected a JSON object');
  }

  Future<List<Map<String, dynamic>>> getList(String path, String key) async {
    final json = await getJson(path);
    return (json[key] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }
}

DateTime? parseDate(Object? raw) =>
    raw is String ? DateTime.tryParse(raw) : null;

Uri? parseUri(Object? raw) =>
    raw is String && raw.isNotEmpty ? Uri.tryParse(raw) : null;

int asInt(Object? raw, [int fallback = 0]) =>
    raw is num ? raw.toInt() : fallback;

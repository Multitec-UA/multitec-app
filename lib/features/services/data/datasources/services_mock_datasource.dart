import 'package:multitec_app/core/network/api_refusal.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/services/data/datasources/services_remote_datasource.dart';
import 'package:multitec_app/features/services/data/dtos/services_dtos.dart';

/// The demo build's services: a Minecraft server with two allowed addresses
/// (changes last for the session), two cloud apps and the highlights.
class ServicesMockDataSource implements ServicesRemoteDataSource {
  ServicesMockDataSource(this._clock) {
    final now = _clock();
    _ips = [
      AllowedIpDto(
        id: 'ip-1',
        label: 'Casa',
        maskedIp: '88.22.•••.•••',
        addedAt: now.subtract(const Duration(days: 87)),
      ),
      AllowedIpDto(
        id: 'ip-2',
        label: 'Móvil (datos)',
        maskedIp: '37.14.•••.•••',
        addedAt: now.subtract(const Duration(days: 45)),
      ),
    ];
  }

  final Clock _clock;
  late List<AllowedIpDto> _ips;
  var _currentAllowed = false;

  MinecraftDto _status() => MinecraftDto(
    online: true,
    playersOnline: 3,
    playersMax: 20,
    version: '26.3',
    addresses: List.unmodifiable(_ips),
    // A date, like the feed's (midnight): 312 calendar days from today.
    accessUntil: DateTime(_clock().year, _clock().month, _clock().day + 312),
    currentIpAllowed: _currentAllowed,
  );

  @override
  Future<MinecraftDto> getMinecraftStatus() async => _status();

  @override
  Future<MinecraftDto> allowMyIp({String? label}) async {
    if (_ips.length >= 10) throw const ApiRefusal('ip_limit');
    if (!_currentAllowed) {
      _ips = [
        ..._ips,
        AllowedIpDto(
          id: 'ip-${_ips.length + 1}-${_clock().millisecondsSinceEpoch}',
          label: label ?? 'Esta conexión',
          maskedIp: '81.33.•••.•••',
          addedAt: _clock(),
        ),
      ];
      _currentAllowed = true;
    }
    return _status();
  }

  @override
  Future<MinecraftDto> removeAllowedIp(String id) async {
    _ips = _ips.where((i) => i.id != id).toList();
    return _status();
  }

  @override
  Future<List<CloudAppDto>> getCloudApps() async => const [
    CloudAppDto(
      name: 'mi-portfolio',
      url: 'https://mi-portfolio.example.invalid',
      status: 'running',
      quotaUsed: 0.35,
    ),
    CloudAppDto(
      name: 'api-practicas',
      url: 'https://api-practicas.example.invalid',
      status: 'running',
      quotaUsed: 0.1,
    ),
  ];

  @override
  Future<ServiceHighlightsDto> getHighlights() async =>
      const ServiceHighlightsDto(
        libraryBooks: 1240,
        discordOnline: 42,
        driveNewDocs: 3,
      );
}

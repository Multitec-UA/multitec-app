import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/services/domain/entities/cloud_app.dart';
import 'package:multitec_app/features/services/domain/entities/service_highlights.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';

class DemoServicesRepository implements ServicesRepository {
  DemoServicesRepository(this._clock) {
    final now = _clock();
    _ips = [
      AllowedIp(
        id: 'ip-1',
        label: 'Casa',
        maskedIp: '88.22.•••.•••',
        addedAt: now.subtract(const Duration(days: 87)),
      ),
      AllowedIp(
        id: 'ip-2',
        label: 'Móvil (datos)',
        maskedIp: '37.14.•••.•••',
        addedAt: now.subtract(const Duration(days: 45)),
      ),
    ];
  }

  final Clock _clock;
  late List<AllowedIp> _ips;
  var _currentAllowed = false;

  ServiceStatus _status() => ServiceStatus(
    online: true,
    playersOnline: 3,
    playersMax: 20,
    version: '26.3',
    myAllowedIps: List.unmodifiable(_ips),
    // A date, like the feed's (midnight): 312 calendar days from today.
    accessUntil: DateTime(_clock().year, _clock().month, _clock().day + 312),
    currentIpAllowed: _currentAllowed,
  );

  @override
  Future<Result<ServiceStatus, Failure>> getMinecraftStatus() async =>
      Success(_status());

  @override
  Future<Result<ServiceStatus, Failure>> allowMyIp({String? label}) async {
    if (_ips.length >= 10) return const Error(AppFailure(code: 'ip_limit'));
    if (!_currentAllowed) {
      _ips = [
        ..._ips,
        AllowedIp(
          id: 'ip-${_ips.length + 1}-${_clock().millisecondsSinceEpoch}',
          label: label ?? 'Esta conexión',
          maskedIp: '81.33.•••.•••',
          addedAt: _clock(),
        ),
      ];
      _currentAllowed = true;
    }
    return Success(_status());
  }

  @override
  Future<Result<ServiceStatus, Failure>> removeAllowedIp(String id) async {
    _ips = _ips.where((i) => i.id != id).toList();
    return Success(_status());
  }

  @override
  Future<Result<List<CloudApp>, Failure>> getCloudApps() async => Success([
    CloudApp(
      name: 'mi-portfolio',
      url: Uri.parse('https://mi-portfolio.example.invalid'),
      status: CloudAppStatus.running,
      quotaUsed: 0.35,
    ),
    CloudApp(
      name: 'api-practicas',
      url: Uri.parse('https://api-practicas.example.invalid'),
      status: CloudAppStatus.running,
      quotaUsed: 0.1,
    ),
  ]);

  @override
  Future<Result<ServiceHighlights, Failure>> getHighlights() async =>
      const Success(
        ServiceHighlights(
          libraryBooks: 1240,
          discordOnline: 42,
          driveNewDocs: 3,
        ),
      );
}

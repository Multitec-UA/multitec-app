import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/services/domain/entities/cloud_app.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';

class DemoServicesRepository implements ServicesRepository {
  const DemoServicesRepository();

  @override
  Future<Result<ServiceStatus, Failure>> getMinecraftStatus() async =>
      const Success(
        ServiceStatus(
          online: true,
          playersOnline: 3,
          playersMax: 20,
          version: '1.21',
          myAllowedIps: [
            AllowedIp(id: 'ip-1', label: 'Casa'),
            AllowedIp(id: 'ip-2', label: 'Móvil'),
          ],
        ),
      );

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
      status: CloudAppStatus.stopped,
      quotaUsed: 0.1,
    ),
  ]);
}

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/services/domain/entities/cloud_app.dart';
import 'package:multitec_app/features/services/domain/entities/service_highlights.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';
import 'package:multitec_app/features/services/domain/usecases/allow_minecraft_ip_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/get_cloud_apps_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/get_minecraft_status_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/get_service_highlights_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/remove_minecraft_ip_usecase.dart';

class _Repo extends Mock implements ServicesRepository {}

void main() {
  late _Repo repo;
  const failure = NetworkFailure();
  const server = ServiceStatus(
    online: true,
    playersOnline: 3,
    playersMax: 20,
    version: '26.3',
  );

  setUp(() => repo = _Repo());

  group('GetMinecraftStatusUseCase', () {
    test('returns the server from the repository', () async {
      when(
        repo.getMinecraftStatus,
      ).thenAnswer((_) async => const Success(server));
      final r = await GetMinecraftStatusUseCase(repo)();
      expect(r.tryGetSuccess(), server);
      verify(repo.getMinecraftStatus).called(1);
    });

    test('passes a failure through', () async {
      when(
        repo.getMinecraftStatus,
      ).thenAnswer((_) async => const Error(failure));
      final r = await GetMinecraftStatusUseCase(repo)();
      expect(r.tryGetError(), failure);
    });
  });

  group('AllowMinecraftIpUseCase', () {
    test('allows the current address with its label', () async {
      when(
        () => repo.allowMyIp(label: any(named: 'label')),
      ).thenAnswer((_) async => const Success(server));
      final r = await AllowMinecraftIpUseCase(repo)(label: 'Casa');
      expect(r.tryGetSuccess(), server);
      verify(() => repo.allowMyIp(label: 'Casa')).called(1);
    });

    test('without a label asks with none', () async {
      when(
        () => repo.allowMyIp(label: any(named: 'label')),
      ).thenAnswer((_) async => const Error(failure));
      final r = await AllowMinecraftIpUseCase(repo)();
      expect(r.tryGetError(), failure);
      verify(() => repo.allowMyIp()).called(1);
    });
  });

  group('RemoveMinecraftIpUseCase', () {
    test('removes that address and returns the server', () async {
      when(
        () => repo.removeAllowedIp('ip1'),
      ).thenAnswer((_) async => const Success(server));
      final r = await RemoveMinecraftIpUseCase(repo)('ip1');
      expect(r.tryGetSuccess(), server);
      verify(() => repo.removeAllowedIp('ip1')).called(1);
    });

    test('passes a failure through', () async {
      when(
        () => repo.removeAllowedIp('ip1'),
      ).thenAnswer((_) async => const Error(failure));
      final r = await RemoveMinecraftIpUseCase(repo)('ip1');
      expect(r.tryGetError(), failure);
    });
  });

  group('GetCloudAppsUseCase', () {
    test('returns the apps from the repository', () async {
      final apps = [
        CloudApp(
          name: 'wiki',
          url: Uri.parse('https://wiki.example'),
          status: CloudAppStatus.running,
        ),
      ];
      when(repo.getCloudApps).thenAnswer((_) async => Success(apps));
      final r = await GetCloudAppsUseCase(repo)();
      expect(r.tryGetSuccess(), apps);
    });

    test('passes a failure through', () async {
      when(repo.getCloudApps).thenAnswer((_) async => const Error(failure));
      final r = await GetCloudAppsUseCase(repo)();
      expect(r.tryGetError(), failure);
    });
  });

  group('GetServiceHighlightsUseCase', () {
    test('returns the highlights from the repository', () async {
      const h = ServiceHighlights(
        libraryBooks: 240,
        discordOnline: 7,
        driveNewDocs: 2,
      );
      when(repo.getHighlights).thenAnswer((_) async => const Success(h));
      final r = await GetServiceHighlightsUseCase(repo)();
      expect(r.tryGetSuccess(), h);
    });

    test('passes a failure through', () async {
      when(repo.getHighlights).thenAnswer((_) async => const Error(failure));
      final r = await GetServiceHighlightsUseCase(repo)();
      expect(r.tryGetError(), failure);
    });
  });
}

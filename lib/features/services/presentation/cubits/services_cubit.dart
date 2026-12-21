import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/links/domain/usecases/get_links_usecase.dart';
import 'package:multitec_app/features/services/domain/entities/cloud_app.dart';
import 'package:multitec_app/features/services/domain/usecases/get_cloud_apps_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/get_minecraft_status_usecase.dart';
import 'package:multitec_app/features/services/domain/usecases/get_service_highlights_usecase.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_state.dart';

/// Servicios tab: native cards and the link directory with its search.
class ServicesCubit extends SafeCubit<ServicesState> {
  ServicesCubit({
    required GetMinecraftStatusUseCase getMinecraftStatus,
    required GetCloudAppsUseCase getCloudApps,
    required GetServiceHighlightsUseCase getHighlights,
    required GetLinksUseCase getLinks,
    required Clock clock,
    this.cloud = Environment.cloudEnabled,
  }) : _getMinecraftStatus = getMinecraftStatus,
       _getCloudApps = getCloudApps,
       _getHighlights = getHighlights,
       _getLinks = getLinks,
       _clock = clock,
       super(const ServicesState());

  final GetMinecraftStatusUseCase _getMinecraftStatus;
  final GetCloudAppsUseCase _getCloudApps;
  final GetServiceHighlightsUseCase _getHighlights;
  final GetLinksUseCase _getLinks;
  final Clock _clock;

  /// Cloud (Autodespliegue) is asked for only when it is switched on.
  final bool cloud;

  Future<void> load() async {
    final run = startRun();
    emit(state.copyWith(status: RequestStatus.loading, failure: null));
    final results = await (
      _getMinecraftStatus(),
      cloud
          ? _getCloudApps()
          : Future.value(const Success<List<CloudApp>, Failure>([])),
      _getHighlights(),
      _getLinks(),
    ).wait;
    // A newer load (language switch, pull to refresh) started meanwhile: its
    // answer wins.
    if (!isLatestRun(run)) return;
    final (mc, apps, highlights, links) = results;
    var next = state;
    Failure? failure;
    mc.when((v) => next = next.copyWith(minecraft: v), (f) => failure ??= f);
    apps.when((v) => next = next.copyWith(apps: v), (f) => failure ??= f);
    highlights.when(
      (v) => next = next.copyWith(highlights: v),
      (f) => failure ??= f,
    );
    links.when((v) => next = next.copyWith(links: v), (f) => failure ??= f);
    emit(
      failure == null
          ? next.copyWith(
              status: RequestStatus.success,
              lastUpdated: _clock(),
              failure: null,
            )
          : next.copyWith(status: RequestStatus.failure, failure: failure),
    );
  }

  void setQuery(String value) => emit(state.copyWith(query: value));
}

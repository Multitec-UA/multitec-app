import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/constants/environment.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/preferences/local_storage.dart';
import 'package:multitec_app/core/preferences/local_storage_keys.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/links/domain/repositories/links_repository.dart';
import 'package:multitec_app/features/services/domain/entities/cloud_app.dart';
import 'package:multitec_app/features/services/domain/entities/service_highlights.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';
import 'package:multitec_app/features/services/domain/repositories/services_repository.dart';

class ServicesState {
  const ServicesState({
    this.status = RequestStatus.initial,
    this.minecraft,
    this.apps = const [],
    this.highlights,
    this.links = const [],
    this.query = '',
    this.lastUpdated,
    this.failure,
  });

  final RequestStatus status;
  final ServiceStatus? minecraft;
  final List<CloudApp> apps;
  final ServiceHighlights? highlights;
  final List<QuickLink> links;
  final String query;
  final DateTime? lastUpdated;
  final Failure? failure;

  bool get hasData => lastUpdated != null;
  bool get isLoading => status.isLoading && !hasData;
  bool get isError => status.isFailure && !hasData;
  bool get isStale => status.isFailure && hasData;

  bool get searching => query.trim().isNotEmpty;

  List<QuickLink> get favourites => links.where((l) => l.favourite).toList();

  /// Links whose title or description contain the query (accents and case
  /// ignored).
  List<QuickLink> get matches {
    final q = _fold(query.trim());
    if (q.isEmpty) return links;
    return links
        .where(
          (l) =>
              _fold(l.title).contains(q) ||
              _fold(l.description ?? '').contains(q),
        )
        .toList();
  }

  ServicesState copyWith({
    RequestStatus? status,
    ServiceStatus? minecraft,
    List<CloudApp>? apps,
    ServiceHighlights? highlights,
    List<QuickLink>? links,
    String? query,
    DateTime? lastUpdated,
    Object? failure = _keep,
  }) => ServicesState(
    status: status ?? this.status,
    minecraft: minecraft ?? this.minecraft,
    apps: apps ?? this.apps,
    highlights: highlights ?? this.highlights,
    links: links ?? this.links,
    query: query ?? this.query,
    lastUpdated: lastUpdated ?? this.lastUpdated,
    failure: identical(failure, _keep) ? this.failure : failure as Failure?,
  );
}

const Object _keep = Object();

String _fold(String s) => s
    .toLowerCase()
    .replaceAll('á', 'a')
    .replaceAll('é', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ü', 'u')
    .replaceAll('ñ', 'n');

/// Servicios tab: native cards, link directory with search and favourites
/// kept on the device.
class ServicesCubit extends SafeCubit<ServicesState> {
  ServicesCubit({
    required ServicesRepository services,
    required LinksRepository links,
    required Clock clock,
    LocalStorageService? storage,
    this.cloud = Environment.cloudEnabled,
  }) : _services = services,
       _links = links,
       _clock = clock,
       _storage = storage,
       super(const ServicesState());

  final ServicesRepository _services;
  final LinksRepository _links;
  final Clock _clock;
  final LocalStorageService? _storage;

  /// Cloud (Autodespliegue) is asked for only when it is switched on.
  final bool cloud;
  Set<String>? _favourites;

  Future<Set<String>> _loadFavourites() async {
    final saved = await _storage?.getData(LocalStorageKeys.favouriteLinks);
    return _favourites ??= {...?saved?.split(',').where((e) => e.isNotEmpty)};
  }

  Future<void> load() async {
    emit(state.copyWith(status: RequestStatus.loading, failure: null));
    final results = await (
      _services.getMinecraftStatus(),
      cloud
          ? _services.getCloudApps()
          : Future.value(const Success<List<CloudApp>, Failure>([])),
      _services.getHighlights(),
      _links.getLinks(),
      _loadFavourites(),
    ).wait;
    final (mc, apps, highlights, links, favourites) = results;
    var next = state;
    Failure? failure;
    mc.when((v) => next = next.copyWith(minecraft: v), (f) => failure ??= f);
    apps.when((v) => next = next.copyWith(apps: v), (f) => failure ??= f);
    highlights.when(
      (v) => next = next.copyWith(highlights: v),
      (f) => failure ??= f,
    );
    links.when(
      (v) => next = next.copyWith(
        links: [
          for (final l in v) l.copyWith(favourite: favourites.contains(l.id)),
        ],
      ),
      (f) => failure ??= f,
    );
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

  Future<void> toggleFavourite(String id) async {
    final favourites = await _loadFavourites();
    favourites.contains(id) ? favourites.remove(id) : favourites.add(id);
    emit(
      state.copyWith(
        links: [
          for (final l in state.links)
            l.id == id ? l.copyWith(favourite: favourites.contains(id)) : l,
        ],
      ),
    );
    await _storage?.saveData(
      LocalStorageKeys.favouriteLinks,
      favourites.join(','),
    );
  }
}

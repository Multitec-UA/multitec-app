import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/features/links/domain/entities/quick_link.dart';
import 'package:multitec_app/features/services/domain/entities/cloud_app.dart';
import 'package:multitec_app/features/services/domain/entities/service_highlights.dart';
import 'package:multitec_app/features/services/domain/entities/service_status.dart';

part 'services_state.freezed.dart';

@freezed
abstract class ServicesState with _$ServicesState {
  const factory ServicesState({
    @Default(RequestStatus.initial) RequestStatus status,
    ServiceStatus? minecraft,
    @Default(<CloudApp>[]) List<CloudApp> apps,
    ServiceHighlights? highlights,
    @Default(<QuickLink>[]) List<QuickLink> links,

    /// What the member typed in the search field.
    @Default('') String query,
    DateTime? lastUpdated,
    Failure? failure,
  }) = _ServicesState;

  const ServicesState._();

  bool get hasData => lastUpdated != null;
  bool get isLoading => status.isLoading && !hasData;
  bool get isError => status.isFailure && !hasData;
  bool get isStale => status.isFailure && hasData;
}

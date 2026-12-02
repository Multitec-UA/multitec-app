import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/announcements/domain/usecases/get_announcements_usecase.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_state.dart';

/// Club notices. The last good list stays while a refresh runs or fails.
class AnnouncementsCubit extends SafeCubit<AnnouncementsState> {
  AnnouncementsCubit(this._getAnnouncements)
    : super(const AnnouncementsState());

  final GetAnnouncementsUseCase _getAnnouncements;

  Future<void> load() async {
    emit(state.copyWith(status: RequestStatus.loading, failure: null));
    final result = await _getAnnouncements();
    result.when(
      (list) =>
          emit(state.copyWith(status: RequestStatus.success, items: list)),
      (f) => emit(state.copyWith(status: RequestStatus.failure, failure: f)),
    );
  }
}

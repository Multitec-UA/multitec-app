import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_claude_seat_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_seat_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/request_claude_seat_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/resume_claude_seat_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_view_state.dart';

class ClaudeSeatCubit extends SafeCubit<ClaudeSeatViewState> {
  ClaudeSeatCubit({
    required GetClaudeSeatUseCase getSeat,
    required RequestClaudeSeatUseCase requestSeat,
    required CancelClaudeSeatUseCase cancelSeat,
    ResumeClaudeSeatUseCase? resumeSeat,
  }) : _getSeat = getSeat,
       _requestSeat = requestSeat,
       _cancelSeat = cancelSeat,
       _resumeSeat = resumeSeat,
       super(const ClaudeSeatViewState());

  final GetClaudeSeatUseCase _getSeat;
  final RequestClaudeSeatUseCase _requestSeat;
  final CancelClaudeSeatUseCase _cancelSeat;
  final ResumeClaudeSeatUseCase? _resumeSeat;

  Future<void> load() async {
    emit(state.copyWith(status: RequestStatus.loading, failure: null));
    final result = await _getSeat();
    result.when(
      (seat) => emit(
        state.copyWith(
          status: RequestStatus.success,
          seat: seat,
          selectedTier: seat.tier ?? state.selectedTier,
        ),
      ),
      (f) => emit(state.copyWith(status: RequestStatus.failure, failure: f)),
    );
  }

  void selectTier(ClaudeTier tier) => emit(state.copyWith(selectedTier: tier));

  /// Asks for the payment page of the selected tier.
  Future<void> request() async {
    final seat = state.seat;
    if (seat == null || !seat.state.canRequest) return;
    emit(
      state.copyWith(
        action: SeatAction.requesting,
        redirectUrl: null,
        failure: null,
      ),
    );
    final result = await _requestSeat(state.selectedTier);
    await result.when(
      (url) async =>
          emit(state.copyWith(action: SeatAction.idle, redirectUrl: url)),
      (f) async => emit(state.copyWith(action: SeatAction.idle, failure: f)),
    );
  }

  Future<void> cancel() async {
    final seat = state.seat;
    if (seat == null || !seat.state.hasSeat) return;
    emit(
      state.copyWith(
        action: SeatAction.cancelling,
        redirectUrl: null,
        failure: null,
      ),
    );
    final result = await _cancelSeat();
    Uri? portal;
    var failed = false;
    result.when((url) => portal = url, (f) {
      failed = true;
      emit(state.copyWith(action: SeatAction.idle, failure: f));
    });
    if (failed) return;
    if (portal != null) {
      emit(
        state.copyWith(
          action: SeatAction.idle,
          redirectUrl: portal,
          inStripe: SeatInStripe.cancel,
        ),
      );
    } else {
      emit(state.copyWith(action: SeatAction.idle));
      await load();
    }
  }

  /// "Mantener mi plaza": keeps a seat that was cancelling.
  Future<void> resume() async {
    final resume = _resumeSeat;
    final seat = state.seat;
    if (resume == null || seat == null) return;
    emit(
      state.copyWith(
        action: SeatAction.resuming,
        failure: null,
        redirectUrl: null,
      ),
    );
    final result = await resume();
    var failed = false;
    Uri? portal;
    result.when((url) => portal = url, (f) {
      failed = true;
      emit(state.copyWith(action: SeatAction.idle, failure: f));
    });
    if (failed) return;
    if (portal != null) {
      emit(
        state.copyWith(
          action: SeatAction.idle,
          redirectUrl: portal,
          inStripe: SeatInStripe.resume,
        ),
      );
      return;
    }
    emit(state.copyWith(action: SeatAction.idle, inStripe: SeatInStripe.none));
    await load();
  }
}

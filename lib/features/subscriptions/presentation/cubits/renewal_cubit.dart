import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/quote_renewal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/start_renewal_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/renewal_state.dart';

class RenewalCubit extends SafeCubit<RenewalState> {
  RenewalCubit(this._quoteRenewal, this._startRenewal)
    : super(const RenewalState());

  final QuoteRenewalUseCase _quoteRenewal;
  final StartRenewalUseCase _startRenewal;

  /// Shows what the renewal will do before anything is paid.
  Future<void> loadQuote() async {
    emit(state.copyWith(phase: RenewalPhase.loadingQuote, failure: null));
    final result = await _quoteRenewal();
    result.when(
      (quote) => emit(state.copyWith(phase: RenewalPhase.ready, quote: quote)),
      (f) => emit(state.copyWith(phase: RenewalPhase.failure, failure: f)),
    );
  }

  /// The member confirmed: ask for the payment page.
  Future<void> confirm() async {
    if (state.phase != RenewalPhase.ready) return;
    emit(state.copyWith(phase: RenewalPhase.starting, failure: null));
    final result = await _startRenewal();
    result.when(
      (url) =>
          emit(state.copyWith(phase: RenewalPhase.redirect, checkoutUrl: url)),
      (f) => emit(state.copyWith(phase: RenewalPhase.failure, failure: f)),
    );
  }
}

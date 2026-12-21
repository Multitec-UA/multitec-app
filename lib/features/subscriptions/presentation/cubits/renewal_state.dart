import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/renewal_quote.dart';

part 'renewal_state.freezed.dart';

enum RenewalPhase { initial, loadingQuote, ready, starting, redirect, failure }

@freezed
abstract class RenewalState with _$RenewalState {
  const factory RenewalState({
    @Default(RenewalPhase.initial) RenewalPhase phase,
    RenewalQuote? quote,

    /// Payment page to open once [phase] is `redirect`.
    Uri? checkoutUrl,
    Failure? failure,
  }) = _RenewalState;
}

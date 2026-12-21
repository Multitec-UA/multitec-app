import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_join_url_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/open_billing_portal_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/membership_actions_state.dart';

/// The fee's Stripe pages: the billing portal and a visitor's checkout.
class MembershipActionsCubit extends SafeCubit<MembershipActionsState> {
  MembershipActionsCubit({
    required OpenBillingPortalUseCase billingPortal,
    required GetJoinUrlUseCase joinUrl,
  }) : _billingPortal = billingPortal,
       _joinUrl = joinUrl,
       super(const MembershipActionsState());

  final OpenBillingPortalUseCase _billingPortal;
  final GetJoinUrlUseCase _joinUrl;

  /// Card and invoices of the fee.
  Future<void> openBillingPortal() =>
      _run(MembershipAction.billingPortal, _billingPortal.call);

  /// The checkout page of a visitor.
  Future<void> join() => _run(MembershipAction.join, _joinUrl.call);

  Future<void> _run(
    MembershipAction action,
    Future<Result<Uri, Failure>> Function() call,
  ) async {
    // One slot of state: an action started meanwhile would get this result.
    if (state.status.isLoading) return;
    emit(MembershipActionsState(status: RequestStatus.loading, action: action));
    final result = await call();
    result.when(
      (url) =>
          emit(state.copyWith(status: RequestStatus.success, redirect: url)),
      (f) => emit(state.copyWith(status: RequestStatus.failure, failure: f)),
    );
  }
}

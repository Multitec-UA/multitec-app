import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/add_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/join_claude_waitlist_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/open_claude_account_portal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/resume_claude_account_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_accounts_state.dart';

/// The actions on the Claude accounts (S-6). Each one goes loading first, so
/// two equal results in a row still reach the listeners as two effects. One
/// action runs at a time: the state has one slot, so a second action started
/// meanwhile would be credited with the first one's result.
class ClaudeAccountsCubit extends SafeCubit<ClaudeAccountsState> {
  ClaudeAccountsCubit({
    required AddClaudeAccountUseCase add,
    required CancelClaudeAccountUseCase cancel,
    required ResumeClaudeAccountUseCase resume,
    required OpenClaudeAccountPortalUseCase portal,
    required JoinClaudeWaitlistUseCase waitlist,
  }) : _add = add,
       _cancel = cancel,
       _resume = resume,
       _portal = portal,
       _waitlist = waitlist,
       super(const ClaudeAccountsState());

  final AddClaudeAccountUseCase _add;
  final CancelClaudeAccountUseCase _cancel;
  final ResumeClaudeAccountUseCase _resume;
  final OpenClaudeAccountPortalUseCase _portal;
  final JoinClaudeWaitlistUseCase _waitlist;

  /// The checkout of a new account of [tier].
  Future<void> add(ClaudeTier tier) =>
      _run(ClaudeAccountAction.add, null, () => _add(tier));

  Future<void> cancel(String id) =>
      _run(ClaudeAccountAction.cancel, id, () => _cancel(id));

  Future<void> resume(String id) =>
      _run(ClaudeAccountAction.resume, id, () => _resume(id));

  /// Card and receipts of the account [id].
  Future<void> openPortal(String id) =>
      _run(ClaudeAccountAction.portal, id, () => _portal(id));

  /// "Avisarme cuando haya plaza".
  Future<void> joinWaitlist() =>
      _run(ClaudeAccountAction.waitlist, null, _waitlist.call);

  Future<void> _run<T>(
    ClaudeAccountAction action,
    String? id,
    Future<Result<T, Failure>> Function() call,
  ) async {
    if (state.status.isLoading) return;
    emit(
      ClaudeAccountsState(
        status: RequestStatus.loading,
        action: action,
        accountId: id,
      ),
    );
    final result = await call();
    result.when(
      (value) => emit(
        state.copyWith(
          status: RequestStatus.success,
          redirect: value is Uri ? value : null,
        ),
      ),
      (f) => emit(state.copyWith(status: RequestStatus.failure, failure: f)),
    );
  }
}

import 'package:multitec_app/core/ui/cubit/request_status.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_seat_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_state.dart';

class SubscriptionsCubit extends SafeCubit<SubscriptionsState> {
  SubscriptionsCubit({
    required GetProfileUseCase getProfile,
    required GetMembershipUseCase getMembership,
    required GetClaudeSeatUseCase getClaudeSeat,
    required Clock clock,
  }) : _getProfile = getProfile,
       _getMembership = getMembership,
       _getClaudeSeat = getClaudeSeat,
       _clock = clock,
       super(const SubscriptionsState());

  final GetProfileUseCase _getProfile;
  final GetMembershipUseCase _getMembership;
  final GetClaudeSeatUseCase _getClaudeSeat;
  final Clock _clock;

  /// Loads the three parts in parallel. Old data stays on screen while it
  /// runs and when it fails.
  Future<void> load() async {
    emit(state.copyWith(status: RequestStatus.loading, failure: null));

    final results = await (
      _getProfile(),
      _getMembership(),
      _getClaudeSeat(),
    ).wait;
    final (profile, membership, seat) = results;

    var next = state;
    var allOk = true;
    profile.when((v) => next = next.copyWith(profile: v), (f) {
      allOk = false;
      next = next.copyWith(failure: f);
    });
    membership.when((v) => next = next.copyWith(membership: v), (f) {
      allOk = false;
      next = next.copyWith(failure: next.failure ?? f);
    });
    seat.when((v) => next = next.copyWith(seat: v), (f) {
      allOk = false;
      next = next.copyWith(failure: next.failure ?? f);
    });

    emit(
      next.copyWith(
        status: allOk ? RequestStatus.success : RequestStatus.failure,
        lastUpdated: allOk ? _clock() : next.lastUpdated,
        failure: allOk ? null : next.failure,
      ),
    );
  }

  Future<void> refresh() => load();
}

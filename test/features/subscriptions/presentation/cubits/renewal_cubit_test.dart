import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/quote_renewal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/start_renewal_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/renewal_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/renewal_state.dart';

import '../../../../helpers/demo_subscriptions.dart';
import '../../../../helpers/failing_repository.dart';

void main() {
  final now = DateTime(2026, 11, 28, 10);
  late DemoScenarioStore store;
  late DemoSubscriptionsRepo repo;

  setUp(() {
    store = DemoScenarioStore();
    repo = DemoSubscriptionsRepo(store, () => now);
  });

  tearDown(() => repo.dispose());

  group('RenewalCubit', () {
    RenewalCubit build() =>
        RenewalCubit(QuoteRenewalUseCase(repo), StartRenewalUseCase(repo));

    blocTest<RenewalCubit, RenewalState>(
      'quote then confirm ends in a redirect with the payment page',
      build: build,
      act: (c) async {
        await c.loadQuote();
        await c.confirm();
      },
      expect: () => [
        isA<RenewalState>().having(
          (s) => s.phase,
          'p',
          RenewalPhase.loadingQuote,
        ),
        isA<RenewalState>()
            .having((s) => s.phase, 'p', RenewalPhase.ready)
            .having((s) => s.quote?.daysKept, 'kept', 165),
        isA<RenewalState>().having((s) => s.phase, 'p', RenewalPhase.starting),
        isA<RenewalState>()
            .having((s) => s.phase, 'p', RenewalPhase.redirect)
            .having((s) => s.checkoutUrl, 'url', isNotNull),
      ],
    );

    blocTest<RenewalCubit, RenewalState>(
      'confirm before the quote is ready does nothing',
      build: build,
      act: (c) => c.confirm(),
      expect: () => <RenewalState>[],
    );

    blocTest<RenewalCubit, RenewalState>(
      'a failing quote ends in failure',
      build: () => RenewalCubit(
        QuoteRenewalUseCase(FailingRepository()),
        StartRenewalUseCase(FailingRepository()),
      ),
      act: (c) => c.loadQuote(),
      expect: () => [
        isA<RenewalState>().having(
          (s) => s.phase,
          'p',
          RenewalPhase.loadingQuote,
        ),
        isA<RenewalState>()
            .having((s) => s.phase, 'p', RenewalPhase.failure)
            .having((s) => s.failure, 'f', isA<NetworkFailure>()),
      ],
    );
  });
}

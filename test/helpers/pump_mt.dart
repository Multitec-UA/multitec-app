import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/l10n/gen/app_localizations.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_scenario.dart';
import 'package:multitec_app/features/subscriptions/data/demo/demo_subscriptions_repository.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_claude_seat_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/cancel_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_claude_seat_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_membership_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/get_profile_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/preview_cancellation_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/quote_renewal_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/request_claude_seat_usecase.dart';
import 'package:multitec_app/features/subscriptions/domain/usecases/start_renewal_usecase.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/cancellation_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/claude_seat_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/renewal_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';

/// "Today" of every widget test: 28 Nov 2026.
final DateTime testNow = DateTime(2026, 11, 28, 10);
DateTime testClock() => testNow;

/// Everything the subscription screens need, built on the demo repository.
class TestKit {
  TestKit(DemoScenario scenario) {
    store = DemoScenarioStore(initial: scenario);
    repo = DemoSubscriptionsRepository(store, testClock);
    subscriptions = SubscriptionsCubit(
      getProfile: GetProfileUseCase(repo),
      getMembership: GetMembershipUseCase(repo),
      getClaudeSeat: GetClaudeSeatUseCase(repo),
      clock: testClock,
    );
  }

  late final DemoScenarioStore store;
  late final DemoSubscriptionsRepository repo;
  late final SubscriptionsCubit subscriptions;

  RenewalCubit renewal() =>
      RenewalCubit(QuoteRenewalUseCase(repo), StartRenewalUseCase(repo));

  CancellationCubit cancellation() => CancellationCubit(
    PreviewCancellationUseCase(repo),
    CancelMembershipUseCase(repo),
  );

  ClaudeSeatCubit seat() => ClaudeSeatCubit(
    getSeat: GetClaudeSeatUseCase(repo),
    requestSeat: RequestClaudeSeatUseCase(repo),
    cancelSeat: CancelClaudeSeatUseCase(repo),
  );

  Future<void> dispose() async {
    await subscriptions.close();
    repo.dispose();
  }
}

extension PumpMt on WidgetTester {
  /// Phone-sized surface (390x844) so layouts match the mockups.
  void usePhoneSurface() {
    view.physicalSize = const Size(390 * 3, 844 * 3);
    view.devicePixelRatio = 3;
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  }

  /// Theme, l10n (Spanish by default) and the given providers around [child].
  Future<void> pumpMt(
    Widget child, {
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('es'),
    List<BlocProvider<dynamic>> providers = const [],
  }) async {
    usePhoneSurface();
    final home = providers.isEmpty
        ? child
        : MultiBlocProvider(providers: providers, child: child);
    await pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: themeLight,
        darkTheme: themeDark,
        themeMode: brightness == Brightness.light
            ? ThemeMode.light
            : ThemeMode.dark,
        home: home,
      ),
    );
    await pump();
  }
}

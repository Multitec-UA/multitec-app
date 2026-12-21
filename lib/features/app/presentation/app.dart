import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/config/demo_options.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt_wide_frame.dart';
import 'package:multitec_app/core/ui/design/theme/app_theme.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_cubit.dart';
import 'package:multitec_app/features/events/presentation/cubits/agenda_cubit.dart';
import 'package:multitec_app/features/junta/presentation/cubits/junta_cubit.dart';
import 'package:multitec_app/features/me/presentation/cubits/notification_prefs_cubit.dart';
import 'package:multitec_app/features/notifications/presentation/cubits/notifications_cubit.dart';
import 'package:multitec_app/features/services/presentation/cubits/services_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';
import 'package:multitec_app/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:multitec_app/features/subscriptions/domain/repositories/demo_scenario_repository.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/subscriptions_cubit.dart';

class App extends StatelessWidget {
  const App({
    required this.router,
    this.demo = DemoOptions.off,
    this.demoScenarios,
    super.key,
  });

  /// Built in `bootstrap` with its dependencies (`createAppRouter`).
  final GoRouter router;

  /// The demo build's address options, read in `bootstrap`.
  final DemoOptions demo;

  /// Demo data only: the scenario switch and `?offline=1`. Null in a build
  /// with the real API.
  final DemoScenarioRepository? demoScenarios;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => locator<SubscriptionsCubit>()),
        BlocProvider(create: (_) => locator<AgendaCubit>()),
        BlocProvider(create: (_) => locator<AnnouncementsCubit>()),
        BlocProvider(create: (_) => locator<ServicesCubit>()),
        BlocProvider(create: (_) => locator<JuntaCubit>()),
        BlocProvider(create: (_) => locator<NotificationsCubit>()),
        BlocProvider(create: (_) => locator<NotificationPrefsCubit>()..init()),
        // App-wide singletons: provided, never closed with this widget.
        BlocProvider.value(value: locator<ThemeCubit>()),
        BlocProvider.value(value: locator<LocaleCubit>()),
        RepositoryProvider<ServerFeatures>(
          create: (_) => locator<ServerFeatures>(),
        ),
        // Demo data only: the hidden scenario switch and `?offline=1`.
        // `create`, not `.value`: the store behind it is a Listenable.
        if (demoScenarios case final scenarios?)
          RepositoryProvider<DemoScenarioRepository>(create: (_) => scenarios),
      ],
      // The server's own texts follow the app language (the API client reads
      // it from the settings on each request): ask again when the member
      // switches it.
      child: BlocListener<LocaleCubit, Locale?>(
        listenWhen: (a, b) => a?.languageCode != b?.languageCode,
        listener: (context, locale) {
          final services = context.read<ServicesCubit>();
          if (!services.state.status.isInitial) services.load();
          final junta = context.read<JuntaCubit>();
          if (!junta.state.status.isInitial) junta.load();
          final notices = context.read<NotificationsCubit>();
          if (!notices.state.status.isInitial) notices.load();
        },
        child: Builder(
          builder: (context) {
            final themeMode = context.select((ThemeCubit c) => c.state);
            final locale = context.select((LocaleCubit c) => c.state);

            // What the server can do today, read by every screen through
            // `context.serverAllows`.
            return ServerFeaturesScope(
              features: context.read<ServerFeatures>(),
              child: MaterialApp.router(
                debugShowCheckedModeBanner: false,
                routerConfig: router,
                // A laptop browser shows one centred column, not a stretched
                // phone.
                builder: (context, child) =>
                    MtWideFrame(child: child ?? const SizedBox.shrink()),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                // Spanish first; English when the member chose it in Settings.
                locale: locale ?? const Locale('es'),
                theme: themeLight,
                darkTheme: themeDark,
                // Demo only: `?theme=dark` in the address, for screenshots.
                themeMode: demo.darkTheme ? ThemeMode.dark : themeMode,
              ),
            );
          },
        ),
      ),
    );
  }
}

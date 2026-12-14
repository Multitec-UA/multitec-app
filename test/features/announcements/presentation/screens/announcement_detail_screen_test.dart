import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_cubit.dart';
import 'package:multitec_app/features/announcements/presentation/screens/announcement_detail_screen.dart';

import '../../../../helpers/pump_mt.dart';

void main() {
  group('announcement detail', () {
    testWidgets('shows the notice the cubit already holds', (tester) async {
      final cubit = demoAnnouncementsCubit();
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpMt(
        const AnnouncementDetailScreen(announcementId: 'an-2'),
        providers: [BlocProvider<AnnouncementsCubit>.value(value: cubit)],
      );
      expect(find.text('NUEVO HORARIO DE LA SALA DE ESTUDIO'), findsOneWidget);
      expect(find.text('De lunes a viernes, de 9:00 a 21:00.'), findsOneWidget);
      expect(find.byType(MtEmptyState), findsNothing);
    });

    testWidgets('deep link: loads the notices first, then shows it', (
      tester,
    ) async {
      final cubit = demoAnnouncementsCubit();
      addTearDown(cubit.close);
      expect(cubit.state.status.isInitial, isTrue);
      await tester.pumpMt(
        const AnnouncementDetailScreen(announcementId: 'an-1'),
        providers: [BlocProvider<AnnouncementsCubit>.value(value: cubit)],
      );
      // The load started from the screen; no "not found" while it runs.
      expect(cubit.state.status.isInitial, isFalse);
      expect(find.byType(MtEmptyState), findsNothing);
      await tester.pumpAndSettle();
      expect(cubit.state.status.isSuccess, isTrue);
      // The page title shows in capitals.
      expect(find.text('ABIERTA LA INSCRIPCIÓN A LA GAME JAM'), findsOneWidget);
      expect(find.text('Abrir documento'), findsOneWidget);
    });

    testWidgets('an unknown id shows the empty state', (tester) async {
      final cubit = demoAnnouncementsCubit();
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpMt(
        const AnnouncementDetailScreen(announcementId: 'missing'),
        providers: [BlocProvider<AnnouncementsCubit>.value(value: cubit)],
      );
      await tester.pumpAndSettle();
      expect(find.byType(MtEmptyState), findsOneWidget);
      expect(find.text('Página no encontrada'), findsOneWidget);
    });
  });
}

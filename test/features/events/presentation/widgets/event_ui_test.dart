import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';
import 'package:multitec_app/features/events/presentation/widgets/event_ui.dart';

import '../../../../helpers/fixed_events.dart';
import '../../../../helpers/pump_context.dart';
import '../../../../helpers/pump_mt.dart';

void main() {
  group('association photos', () {
    test('every category maps to a bundled photo', () {
      for (final c in EventCategory.values) {
        expect(eventPhotoAsset(c), startsWith('assets/images/events/'));
      }
      expect(eventPhotoAsset(EventCategory.talk), endsWith('charla.webp'));
    });

    testWidgets('the card uses the asset image', (tester) async {
      await tester.pumpMt(
        Scaffold(
          body: EventPhoto(
            event: MtEvent(
              id: 'x',
              title: 'Charla',
              startsAt: testNow,
              category: EventCategory.talk,
            ),
          ),
        ),
      );
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<AssetImage>());
    });
  });
  group('events', () {
    test('calendar link of an all-day event uses dates, end exclusive', () {
      final e = testEvent(
        'h',
        DateTime(2026, 11, 26),
        end: DateTime(2026, 12, 3),
        allDay: true,
      );
      expect(
        googleCalendarUrl(e).queryParameters['dates'],
        '20261126/20261204',
      );
    });
  });

  // R2-4: a multi-day event says its range once.
  testWidgets('Próximo evento: a range is not repeated after the day', (
    tester,
  ) async {
    final range = MtEvent(
      id: 'h',
      title: 'Hackathon',
      startsAt: DateTime(2026, 11, 26),
      endsAt: DateTime(2026, 12, 3),
      allDay: true,
      category: EventCategory.gamejam,
    );
    final timed = MtEvent(
      id: 't',
      title: 'Charla',
      startsAt: DateTime(2026, 11, 26, 18, 30),
      category: EventCategory.talk,
    );
    late String a;
    late String b;
    await withContext(tester, (context) {
      a = eventCompactWhen(context, range);
      b = eventCompactWhen(context, timed);
    });
    expect(a, '26 nov – 3 dic');
    expect(b, 'jue 26 nov · 18:30');
  });

  // R2-functional 5: provisional and month-only events.
  group('events with a date to confirm', () {
    testWidgets('labelled "Fecha por confirmar", no time', (tester) async {
      final tentative = MtEvent(
        id: 'g',
        title: 'Gamejam',
        startsAt: DateTime(2027, 1, 29),
        endsAt: DateTime(2027, 1, 31),
        allDay: true,
        tentative: true,
        category: EventCategory.gamejam,
      );
      final month = MtEvent(
        id: 'e',
        title: 'Explorer',
        startsAt: DateTime(2027),
        allDay: true,
        monthOnly: true,
        category: EventCategory.talk,
      );
      late String a;
      late String b;
      late String c;
      await withContext(tester, (context) {
        a = eventCardWhen(context, tentative)!;
        b = eventCardWhen(context, month)!;
        c = eventWhen(context, month);
      });
      expect(a, '29 ene – 31 ene · Fecha por confirmar');
      expect(b, 'ene 2027 · Fecha por confirmar');
      expect(c, 'ene 2027 · Fecha por confirmar');
    });
  });
  // R3-functional 1: the calendar gets the Madrid wall clock with its zone,
  // so a device on another zone does not move the event.
  group('Añadir al calendario', () {
    test('a timed event: wall clock and ctz, no UTC instant', () {
      final e = MtEvent(
        id: 'entrena',
        title: 'Entrena tu negocio',
        startsAt: DateTime(2026, 11, 30, 12),
        endsAt: DateTime(2026, 11, 30, 13),
        category: EventCategory.talk,
      );
      final q = googleCalendarUrl(e).queryParameters;
      expect(q['dates'], '20261130T120000/20261130T130000');
      expect(q['ctz'], 'Europe/Madrid');
    });

    test('no end: two hours, same zone', () {
      final e = MtEvent(
        id: 'x',
        title: 'X',
        startsAt: DateTime(2026, 12, 5, 18, 30),
        category: EventCategory.talk,
      );
      expect(
        googleCalendarUrl(e).queryParameters['dates'],
        '20261205T183000/20261205T203000',
      );
    });

    test('an all-day event keeps dates only, end exclusive, no zone', () {
      final e = MtEvent(
        id: 'hack',
        title: 'Hackathon',
        startsAt: DateTime(2026, 11, 26),
        endsAt: DateTime(2026, 12, 3),
        allDay: true,
        category: EventCategory.gamejam,
      );
      final q = googleCalendarUrl(e).queryParameters;
      expect(q['dates'], '20261126/20261204');
      expect(q.containsKey('ctz'), isFalse);
    });
  });

  // R3-functional 2, app side: the months of a programme are shown.
  testWidgets('a month-only programme shows its months', (tester) async {
    final programme = MtEvent(
      id: 'explorer',
      title: 'Explorer',
      startsAt: DateTime(2027),
      endsAt: DateTime(2027, 4, 30, 23, 59),
      allDay: true,
      monthOnly: true,
      category: EventCategory.talk,
    );
    final oneMonth = MtEvent(
      id: 'm',
      title: 'M',
      startsAt: DateTime(2027),
      endsAt: DateTime(2027, 1, 31, 23, 59),
      allDay: true,
      monthOnly: true,
      category: EventCategory.talk,
    );
    late String detail;
    late String card;
    late String single;
    await tester.pumpMt(
      Builder(
        builder: (context) {
          detail = eventWhen(context, programme);
          card = eventCardWhen(context, programme)!;
          single = eventWhen(context, oneMonth);
          return const SizedBox.shrink();
        },
      ),
    );
    expect(detail, 'ene 2027 – abr 2027 · Fecha por confirmar');
    expect(card, 'ene 2027 – abr 2027 · Fecha por confirmar');
    expect(single, 'ene 2027 · Fecha por confirmar');
    // Still listed in February: the app reads the server's end.
    expect(programme.isPast(DateTime(2027, 2, 1, 9)), isFalse);
  });
}

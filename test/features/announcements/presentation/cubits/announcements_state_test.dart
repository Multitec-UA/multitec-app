import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/features/announcements/domain/entities/announcement.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_state.dart';

void main() {
  final a1 = Announcement(
    id: 'a1',
    title: 'Asamblea',
    summary: 'Asamblea general',
    publishedAt: DateTime(2026, 11, 20),
  );
  final a2 = Announcement(
    id: 'a2',
    title: 'Acta',
    summary: 'Acta de la junta',
    publishedAt: DateTime(2026, 11, 10),
    boardOnly: true,
  );

  group('AnnouncementsState.byId', () {
    test('finds the notice with that id, board-only included', () {
      final state = AnnouncementsState(items: [a1, a2]);
      expect(state.byId('a1'), a1);
      expect(state.byId('a2'), a2);
    });

    test('is null for an unknown id or an empty list', () {
      expect(AnnouncementsState(items: [a1]).byId('nope'), isNull);
      expect(const AnnouncementsState().byId('a1'), isNull);
    });
  });
}

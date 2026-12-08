import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/data/datasources/announcements_remote_datasource.dart';
import 'package:multitec_app/features/events/data/datasources/events_remote_datasource.dart';
import 'package:multitec_app/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:multitec_app/features/notifications/data/dtos/notification_dto.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';

const _months = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

/// Invented notices built from the same fixtures the other tabs show (the
/// events, the board notices, the seat charge and the fee invoices), so every
/// date and name appears once across the app. Built once per session.
class NotificationsMockDataSource implements NotificationsRemoteDataSource {
  NotificationsMockDataSource(this._clock, this._events, this._announcements);

  final Clock _clock;
  final EventsRemoteDataSource _events;
  final AnnouncementsRemoteDataSource _announcements;
  List<NotificationDto>? _items;

  Future<List<NotificationDto>> _build() async {
    final now = _clock();
    final out = <NotificationDto>[];

    final charge = ClaudeSeat.nextCharge(now);
    final left = DateTime(
      charge.year,
      charge.month,
      charge.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;
    out.add(
      NotificationDto(
        id: 'n-charge',
        kind: NotificationKind.charge.name,
        title: left == 0
            ? 'Hoy se cobra tu plaza de Claude'
            : 'Cobro de Claude en $left ${left == 1 ? 'día' : 'días'}',
        detail: '45,00 € el día ${charge.day} a tu tarjeta',
        at: now.subtract(const Duration(hours: 2)),
        unread: true,
      ),
    );

    final events = [for (final e in await _events.getEvents()) e.toDomain()];
    for (final e in events.where(
      (e) => e.attending && e.startsAt.isAfter(now),
    )) {
      final hh = e.startsAt.hour.toString().padLeft(2, '0');
      final mm = e.startsAt.minute.toString().padLeft(2, '0');
      out.add(
        NotificationDto(
          id: 'n-${e.id}',
          kind: NotificationKind.event.name,
          title:
              '${e.title}, ${e.startsAt.day} ${_months[e.startsAt.month - 1]} a las $hh:$mm',
          detail: '${e.location ?? ''}. Estás apuntado.',
          at: now.subtract(const Duration(hours: 5)),
          unread: true,
        ),
      );
    }

    final notes = await _announcements.getAnnouncements();
    for (final a in notes.where((a) => !a.boardOnly).take(1)) {
      out.add(
        NotificationDto(
          id: 'n-${a.id}',
          kind: NotificationKind.board.name,
          title: a.title,
          detail: 'Aviso de la junta. ${a.summary}',
          at: a.publishedAt,
        ),
      );
    }

    // The same invoice and approval dates Mi cuota and Yo show.
    out
      ..add(
        NotificationDto(
          id: 'n-payment',
          kind: NotificationKind.payment.name,
          title: 'Pago recibido: cuota anual',
          detail: '12,00 € · recibo disponible en Stripe',
          at: now.subtract(const Duration(days: 200)),
        ),
      )
      ..add(
        NotificationDto(
          id: 'n-application',
          kind: NotificationKind.application.name,
          title: 'Tu solicitud fue aprobada',
          detail: 'Ya eres socio de Multitec',
          at: now.subtract(const Duration(days: 565)),
        ),
      );
    out.sort((a, b) => b.at.compareTo(a.at));
    return out;
  }

  @override
  Future<List<NotificationDto>> getNotifications() async =>
      List.unmodifiable(_items ??= await _build());
}

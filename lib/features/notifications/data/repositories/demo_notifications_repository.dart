import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:multitec_app/features/events/domain/repositories/events_repository.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';
import 'package:multitec_app/features/notifications/domain/repositories/notifications_repository.dart';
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
/// date and name appears once across the app.
class DemoNotificationsRepository implements NotificationsRepository {
  DemoNotificationsRepository(this._clock, this._events, this._announcements);

  final Clock _clock;
  final EventsRepository _events;
  final AnnouncementsRepository _announcements;
  List<AppNotification>? _items;

  Future<List<AppNotification>> _build() async {
    final now = _clock();
    final out = <AppNotification>[];

    final charge = ClaudeSeat.nextCharge(now);
    final left = DateTime(
      charge.year,
      charge.month,
      charge.day,
    ).difference(DateTime(now.year, now.month, now.day)).inDays;
    out.add(
      AppNotification(
        id: 'n-charge',
        kind: NotificationKind.charge,
        title: left == 0
            ? 'Hoy se cobra tu plaza de Claude'
            : 'Cobro de Claude en $left ${left == 1 ? 'día' : 'días'}',
        detail: '45,00 € el día ${charge.day} a tu tarjeta',
        at: now.subtract(const Duration(hours: 2)),
        unread: true,
      ),
    );

    final events = (await _events.getEvents()).tryGetSuccess() ?? const [];
    for (final e in events.where(
      (e) => e.attending && e.startsAt.isAfter(now),
    )) {
      final hh = e.startsAt.hour.toString().padLeft(2, '0');
      final mm = e.startsAt.minute.toString().padLeft(2, '0');
      out.add(
        AppNotification(
          id: 'n-${e.id}',
          kind: NotificationKind.event,
          title:
              '${e.title}, ${e.startsAt.day} ${_months[e.startsAt.month - 1]} a las $hh:$mm',
          detail: '${e.location ?? ''}. Estás apuntado.'.replaceFirst(
            '. ',
            '. ',
          ),
          at: now.subtract(const Duration(hours: 5)),
          unread: true,
        ),
      );
    }

    final notes =
        (await _announcements.getAnnouncements()).tryGetSuccess() ?? const [];
    for (final a in notes.where((a) => !a.boardOnly).take(1)) {
      out.add(
        AppNotification(
          id: 'n-${a.id}',
          kind: NotificationKind.board,
          title: a.title,
          detail: 'Aviso de la junta. ${a.summary}',
          at: a.publishedAt,
        ),
      );
    }

    // The same invoice and approval dates Mi cuota and Yo show.
    out
      ..add(
        AppNotification(
          id: 'n-payment',
          kind: NotificationKind.payment,
          title: 'Pago recibido: cuota anual',
          detail: '12,00 € · recibo disponible en Stripe',
          at: now.subtract(const Duration(days: 200)),
        ),
      )
      ..add(
        AppNotification(
          id: 'n-application',
          kind: NotificationKind.application,
          title: 'Tu solicitud fue aprobada',
          detail: 'Ya eres socio de Multitec',
          at: now.subtract(const Duration(days: 565)),
        ),
      );
    out.sort((a, b) => b.at.compareTo(a.at));
    return out;
  }

  @override
  Future<Result<List<AppNotification>, Failure>> getNotifications() async =>
      Success(List.unmodifiable(_items ??= await _build()));

  @override
  Future<Result<Unit, Failure>> markAllRead() async {
    _items = [for (final n in _items ??= await _build()) n.read()];
    return const Success(unit);
  }
}

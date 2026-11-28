import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/features/notifications/domain/entities/app_notification.dart';
import 'package:multitec_app/features/notifications/domain/repositories/notifications_repository.dart';

/// Invented notices relative to the injected clock.
class DemoNotificationsRepository implements NotificationsRepository {
  DemoNotificationsRepository(this._clock);

  final Clock _clock;
  List<AppNotification>? _items;

  List<AppNotification> _build() {
    final now = _clock();
    return [
      AppNotification(
        id: 'n-1',
        kind: NotificationKind.charge,
        title: 'Cobro de Claude próximamente',
        detail: '45,00 € el día 28 a tu tarjeta',
        at: now.subtract(const Duration(hours: 2)),
        unread: true,
      ),
      AppNotification(
        id: 'n-2',
        kind: NotificationKind.event,
        title: 'Charla de Flutter pasado mañana a las 18:00',
        detail: 'EPS, aula 0.12. Estás apuntado.',
        at: now.subtract(const Duration(hours: 5)),
        unread: true,
      ),
      AppNotification(
        id: 'n-3',
        kind: NotificationKind.board,
        title: 'Asamblea ordinaria el 12 de diciembre',
        detail: 'Aviso de la junta. Orden del día en el Info hub.',
        at: now.subtract(const Duration(days: 2)),
      ),
      AppNotification(
        id: 'n-4',
        kind: NotificationKind.payment,
        title: 'Pago recibido: cuota anual',
        detail: '12,00 € · recibo disponible en Stripe',
        at: now.subtract(const Duration(days: 150)),
      ),
      AppNotification(
        id: 'n-5',
        kind: NotificationKind.application,
        title: 'Tu solicitud fue aprobada',
        detail: 'Bienvenida a Multitec',
        at: now.subtract(const Duration(days: 270)),
      ),
    ];
  }

  @override
  Future<Result<List<AppNotification>, Failure>> getNotifications() async =>
      Success(List.unmodifiable(_items ??= _build()));

  @override
  Future<Result<Unit, Failure>> markAllRead() async {
    _items = [for (final n in _items ??= _build()) n.read()];
    return const Success(unit);
  }
}

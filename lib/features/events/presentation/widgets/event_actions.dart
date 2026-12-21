import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/features/events/domain/entities/mt_event.dart';

/// The one action of an event: sign up in the app ("Apuntarme" / "Apuntado,
/// quitar") or go to the external sign-up page.
class EventRsvpButton extends StatelessWidget {
  const EventRsvpButton({
    required this.event,
    required this.onToggle,
    required this.onExternal,
    this.busy = false,
    this.compact = false,
    super.key,
  });

  final MtEvent event;
  final VoidCallback onToggle;
  final void Function(Uri url) onExternal;
  final bool busy;

  /// On a list card the label is short ("Apuntado"); the full
  /// "Apuntado, quitar" lives in the event detail.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (context.isDesktop) return _desktop(context);
    final l10n = context.l10n;
    final url = event.signupUrl;
    const style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, 48)),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
    );
    if (url != null) {
      return OutlinedButton.icon(
        style: style,
        onPressed: () => onExternal(url),
        icon: const Icon(Icons.open_in_new_rounded, size: 18),
        label: Text(
          url.toString().contains('eventbrite')
              ? l10n.eventSignupEventbrite
              : l10n.eventMoreInfo,
          textAlign: TextAlign.center,
          maxLines: 2,
        ),
      );
    }
    // No sign-up page and no sign-up in the app yet: no button.
    if (!context.serverAllows(ServerFeature.rsvp)) {
      return const SizedBox.shrink();
    }
    if (event.attending) {
      return OutlinedButton.icon(
        style: style,
        onPressed: busy ? null : onToggle,
        icon: const Icon(Icons.check_rounded, size: 18),
        label: Text(
          compact ? l10n.eventGoingShort : l10n.eventGoingRemove,
          textAlign: TextAlign.center,
          maxLines: 2,
        ),
      );
    }
    return OutlinedButton(
      style: style,
      onPressed: busy ? null : onToggle,
      child: Text(l10n.eventGoing),
    );
  }

  /// Desktop: one button system, 44 tall, next to "Añadir al calendario"
  /// (R4-desktop 5). The way to sign up is the filled primary; "Apuntado,
  /// quitar" undoes, so it is a line button.
  Widget _desktop(BuildContext context) {
    final l10n = context.l10n;
    final url = event.signupUrl;
    if (url != null) {
      return MtBtn(
        label: url.toString().contains('eventbrite')
            ? l10n.eventSignupEventbrite
            : l10n.eventMoreInfo,
        trailingIcon: Icons.open_in_new,
        onPressed: () => onExternal(url),
      );
    }
    if (!context.serverAllows(ServerFeature.rsvp)) {
      return const SizedBox.shrink();
    }
    if (event.attending) {
      return MtBtn(
        label: compact ? l10n.eventGoingShort : l10n.eventGoingRemove,
        kind: MtBtnKind.line,
        icon: Icons.check_rounded,
        onPressed: busy ? null : onToggle,
      );
    }
    return MtBtn(label: l10n.eventGoing, onPressed: busy ? null : onToggle);
  }
}

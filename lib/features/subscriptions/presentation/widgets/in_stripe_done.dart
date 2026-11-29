import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';

/// Result of a cancel or resume that the member finishes in Stripe: the
/// server could not make the change itself and answered with a Stripe page.
/// The page opens on its own; this screen says so, says what is still true
/// until it is confirmed there, and opens it again (a browser may block a
/// page opened without a tap).
class InStripeDone extends StatelessWidget {
  const InStripeDone({
    required this.title,
    required this.body,
    required this.url,
    required this.onDone,
    super.key,
  });

  /// The screen's app bar title.
  final String title;

  /// What happens, and what stays as it is until Stripe confirms it.
  final String body;
  final Uri url;

  /// Back to Planes.
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    return MtScreen(
      title: title,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => openExternal(context, url),
              icon: const Icon(Icons.open_in_new_rounded, size: 20),
              label: Text(l10n.inStripeOpen),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onDone,
              child: Text(l10n.cancelBackToPlans),
            ),
          ),
        ],
      ),
      children: [
        const SizedBox(height: 48),
        Center(
          child: MtHexDot(
            color: c.stateOff,
            size: 96,
            child: Icon(Icons.open_in_new_rounded, size: 44, color: c.onAccent),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          l10n.inStripeTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: MtFontSize.lg,
            fontWeight: FontWeight.w700,
            color: c.text,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          body,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: MtFontSize.md,
            height: 1.4,
            color: c.textDim,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.inStripeNotOpened,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: MtFontSize.base,
            height: 1.4,
            color: c.textDim,
          ),
        ),
      ],
    );
  }
}

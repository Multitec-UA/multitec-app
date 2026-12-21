import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Payment failed and the like: border 2 `warnText` all round (never a left
/// edge only), radius 8, a lead word with an alert icon, body 13, one button.
class MtAlarm extends StatelessWidget {
  const MtAlarm({
    required this.lead,
    required this.body,
    this.action,
    super.key,
  });

  final String lead;
  final Widget body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: c.inkRaised,
        borderRadius: context.mtShape.radiusLg,
        border: Border.all(color: c.warnText, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_rounded, size: 20, color: c.warnText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  lead,
                  style: TextStyle(
                    fontSize: MtFontSize.base,
                    fontWeight: FontWeight.w700,
                    color: c.warnText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          DefaultTextStyle.merge(
            style: TextStyle(fontSize: MtFontSize.sm, color: c.text),
            child: body,
          ),
          if (action != null) ...[const SizedBox(height: 12), action!],
        ],
      ),
    );
  }
}

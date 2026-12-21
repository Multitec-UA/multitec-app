import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

class MtEmptyState extends StatelessWidget {
  const MtEmptyState({
    required this.title,
    this.body,
    this.icon = Icons.hexagon_outlined,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String? body;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 88,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                shape: MtHexagon(side: BorderSide(color: c.line, width: 3)),
              ),
              child: Icon(icon, size: 36, color: c.stateOff),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: MtFontSize.md,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
            if (body != null) ...[
              const SizedBox(height: 8),
              Text(
                body!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: MtFontSize.base,
                  height: 1.45,
                  color: c.textDim,
                ),
              ),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 24),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

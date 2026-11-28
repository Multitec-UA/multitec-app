import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Native service card: red hexagon icon, title, one line, optional status.
class ServiceCard extends StatelessWidget {
  const ServiceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.status,
    this.statusTone = MtTone.neutral,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? status;
  final MtTone statusTone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: context.mtShape.radiusXl,
        child: Container(
          constraints: const BoxConstraints(minHeight: 148),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.inkRaised,
            borderRadius: context.mtShape.radiusXl,
            border: Border.all(color: c.line, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 44,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  shape: const MtHexagon(),
                  color: c.accent,
                ),
                child: Icon(icon, size: 24, color: c.onAccent),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: MtFontSize.md,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: MtFontSize.base,
                  height: 1.3,
                  color: c.textDim,
                ),
              ),
              if (status != null) ...[
                const SizedBox(height: 8),
                MtStatusPill(label: status!, tone: statusTone),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Meaning of a status. Healthy states are neutral (grey); only states that
/// need action or are an alarm are red.
enum MtTone {
  neutral,
  alarm;

  Color dot(BuildContext context) => this == MtTone.alarm
      ? context.mtColors.accent
      : context.mtColors.stateOff;
}

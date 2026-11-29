import 'package:flutter/material.dart';
import 'package:multitec_app/core/ui/components/mt/mt_switch.dart';

/// Old name of the switch; it draws the v2 [MtSwitch] (S-4).
class MtToggle extends StatelessWidget {
  const MtToggle({
    required this.value,
    required this.onChanged,
    required this.label,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) =>
      MtSwitch(value: value, onChanged: onChanged, label: label);
}

import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/ui/components/mt/mt_box.dart';
import 'package:multitec_app/core/ui/components/mt/mt_section_title.dart';

/// A titled group of rows: an [MtSectionTitle] with a count on the right,
/// then an [MtBox] with padding 0 16 holding the rows.
class MtGroup extends StatelessWidget {
  const MtGroup({
    required this.title,
    required this.children,
    this.count,
    this.top = 24,
    super.key,
  });

  final String title;
  final int? count;
  final List<Widget> children;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MtSectionTitle(title, top: top, count: count?.toString()),
        MtBox(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: children),
        ),
      ],
    );
  }
}

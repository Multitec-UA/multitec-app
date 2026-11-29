import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';

/// Scaffold of every detail screen: back arrow, uppercase title, scrolling
/// content and an optional pinned action bar.
class MtScreen extends StatelessWidget {
  const MtScreen({
    required this.title,
    required this.children,
    this.bottom,
    this.onRefresh,
    this.actions,
    super.key,
  });

  final String title;
  final List<Widget> children;

  /// Pinned under the content, above the safe area.
  final Widget? bottom;
  final Future<void> Function()? onRefresh;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    Widget list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: children,
    );
    if (onRefresh != null) {
      list = RefreshIndicator(onRefresh: onRefresh!, child: list);
    }
    // Desktop: a readable column, not a 1280 px wide form.
    if (MediaQuery.sizeOf(context).width >= 1024) {
      list = Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: list,
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: MtFontSize.base,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
            color: c.text,
          ),
        ),
        actions: actions,
      ),
      body: SafeArea(top: false, child: list),
      bottomNavigationBar: bottom == null
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                color: c.ink,
                border: Border(top: BorderSide(color: c.line)),
              ),
              child: SafeArea(
                top: false,
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: bottom,
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// Big uppercase page title, optionally with a red kicker above.
class MtPageTitle extends StatelessWidget {
  const MtPageTitle(this.title, {this.kicker, this.subtitle, super.key});

  final String title;
  final String? kicker;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (kicker != null)
            Text(
              kicker!.toUpperCase(),
              style: TextStyle(
                fontSize: MtFontSize.sm,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.4,
                color: c.accent,
              ),
            ),
          Semantics(
            header: true,
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: MtFontSize.lg,
                height: 1.15,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: c.text,
              ),
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 12),
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: MtFontSize.md,
                height: 1.4,
                color: c.textDim,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

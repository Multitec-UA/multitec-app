import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/router/desktop_detail_frame.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_breakpoints.dart';
import 'package:multitec_app/core/ui/layout/mt_desktop_buttons.dart';
import 'package:multitec_app/core/ui/layout/mt_desktop_page.dart';
import 'package:multitec_app/core/ui/layout/mt_page_head.dart';

/// Scaffold of every detail screen: back arrow, uppercase title, scrolling
/// content and an optional pinned action bar.
///
/// Desktop (>= 1024 px, DESKTOP.md §3 and §7): no app bar; a page head with
/// a breadcrumb, the reading column (744) centred right of the rail like the
/// tabs, and the actions at the end of the content, right-aligned, instead
/// of a bar pinned to the bottom of the window (DK1-3, DK1-7).
class MtScreen extends StatelessWidget {
  const MtScreen({
    required this.title,
    required this.children,
    this.bottom,
    this.onRefresh,
    this.actions,
    this.width = MtPageWidth.reading,
    this.kicker,
    this.lede,
    this.barTitle,
    super.key,
  });

  final String title;
  final List<Widget> children;

  /// Pinned under the content, above the safe area.
  final Widget? bottom;
  final Future<void> Function()? onRefresh;
  final List<Widget>? actions;

  /// Desktop column: reading (744) or the full 1128 (Claude choose).
  final MtPageWidth width;

  /// Desktop head only: a red kicker over the title and a lede under it.
  final String? kicker;
  final String? lede;

  /// The phone bar's title when the page opens with a heading of its own
  /// that says [title]: the bar then names the area ("Claude"), so the
  /// same words are not read twice.
  final String? barTitle;

  @override
  Widget build(BuildContext context) {
    if (context.isDesktop) return _desktop(context);
    final c = context.mtColors;
    Widget list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: children,
    );
    if (onRefresh != null) {
      list = RefreshIndicator(onRefresh: onRefresh!, child: list);
    }
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          (barTitle ?? title).toUpperCase(),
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

  Widget _desktop(BuildContext context) {
    final place = MtDetailPlace.maybeOf(context);
    final b = bottom;
    return Scaffold(
      body: MtDesktopPage(
        width: width,
        head: MtPageHead(
          title: title,
          kicker: kicker,
          lede: lede,
          crumbs: place?.crumbs(context, title),
          onBack: () => place == null
              ? Navigator.of(context).maybePop()
              : place.back(context),
          actions: actions == null || actions!.isEmpty
              ? null
              : Row(mainAxisSize: MainAxisSize.min, children: actions!),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...children,
            if (b != null)
              b is MtBottomButtons
                  ? b
                  // One button the phone draws full width: here at its own
                  // width (160 to 360), not stretched to 360 (R4-desktop 9).
                  : MtActionRow(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: MtLayout.buttonMin,
                          maxWidth: MtLayout.buttonMax,
                        ),
                        child: IntrinsicWidth(child: b),
                      ),
                    ),
          ],
        ),
      ),
    );
  }
}

/// The buttons under a form. Phone: stacked, full width, primary first, the
/// note under them (as the pinned bar always was). Desktop: an action row at
/// the end of the content, the note on the left and the buttons on the
/// right with the primary last, each at its own width (DESKTOP.md §6).
class MtBottomButtons extends StatelessWidget {
  const MtBottomButtons({required this.buttons, this.note, super.key});

  /// Primary first.
  final List<Widget> buttons;
  final Widget? note;

  @override
  Widget build(BuildContext context) {
    if (!context.isDesktop) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < buttons.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            SizedBox(width: double.infinity, child: buttons[i]),
          ],
          if (note != null) ...[const SizedBox(height: 8), note!],
        ],
      );
    }
    return MtActionRow(
      note: note,
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final b in buttons.reversed)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: MtLayout.buttonMax),
              child: b,
            ),
        ],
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
    if (context.isDesktop) return _desktop(context);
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

  /// Desktop: the page head already holds the 34 px uppercase title, so a
  /// second one under it reads as two titles (R4-desktop 10). Here it is a
  /// section heading: 20 / 700 in sentence case, the subtitle as a lede.
  Widget _desktop(BuildContext context) {
    final c = context.mtColors;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (kicker != null) ...[
            Text(
              kicker!.toUpperCase(),
              style: TextStyle(
                fontSize: MtFontSize.sm,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.82,
                color: c.accent,
              ),
            ),
            const SizedBox(height: 4),
          ],
          Semantics(
            header: true,
            child: Text(
              title,
              style: TextStyle(
                fontSize: MtFontSize.md,
                height: 1.3,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: MtLayout.paragraph),
              child: Text(
                subtitle!,
                style: TextStyle(
                  fontSize: MtFontSize.base,
                  height: 1.45,
                  color: c.textDim,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

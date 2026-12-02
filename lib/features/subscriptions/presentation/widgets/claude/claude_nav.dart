import 'package:flutter/widgets.dart';

/// Where the Claude band's buttons lead. The router supplies it.
class ClaudeNav {
  const ClaudeNav({
    required this.manage,
    required this.choose,
    required this.add,
    required this.portal,
    this.waitlist,
    this.join,
  });

  factory ClaudeNav.none() {
    void nop() {}
    return ClaudeNav(manage: nop, choose: nop, add: nop, portal: (_) {});
  }

  /// The manage screen (mockup 07).
  final VoidCallback manage;

  /// First account: Estándar or Premium (mockup 08).
  final VoidCallback choose;

  /// Another account (mockup 09).
  final VoidCallback add;

  /// Card and receipts of one account (Stripe portal).
  final void Function(String accountId) portal;

  /// "Avisarme" when the programme is full; null hides it.
  final VoidCallback? waitlist;

  /// "Únete a Multitec" for a visitor (R3-2); null where the screen already
  /// offers it (Planes, under the fee card).
  final VoidCallback? join;
}

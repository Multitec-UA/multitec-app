import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';

/// Where each card button leads. The router supplies it; tests pass spies.
class PlanesNavigation {
  const PlanesNavigation({
    required this.manageFee,
    required this.payments,
    required this.renew,
    required this.join,
    required this.application,
  });

  /// Everything does nothing: for tests that only look.
  factory PlanesNavigation.none() {
    void nop() {}
    return PlanesNavigation(
      manageFee: nop,
      payments: nop,
      renew: nop,
      join: nop,
      application: nop,
    );
  }

  final VoidCallback manageFee;
  final VoidCallback payments;
  final VoidCallback renew;
  final VoidCallback join;
  final VoidCallback application;
}

class FeeSubscriptionCard extends StatelessWidget {
  const FeeSubscriptionCard({
    required this.membership,
    required this.now,
    required this.nav,
    this.manage = false,
    this.offline = false,
    this.v2 = false,
    super.key,
  });

  final bool offline;

  /// Planes v2: one line button "Gestionar cuota" while all is well; the
  /// filled button is the Claude band's (one filled button per region).
  final bool v2;
  final MembershipSubscription membership;
  final DateTime now;
  final PlanesNavigation nav;

  /// Inside the manage screen: year strip instead of buttons.
  final bool manage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final m = membership;
    final days = m.daysLeft(now) ?? 0;
    final until = m.paidUntil;
    final date = until == null ? '' : MtFormat.date(context, until);
    final amount = MtFormat.money(context, m.amountCents, m.currency);

    final ring = MtFeeRing(
      value: '$days',
      unit: l10n.feeUnitDays,
      fraction: m.fractionLeft(now),
    );

    var statusLabel = l10n.feeStatusPaid;
    var tone = MtTone.neutral;
    Widget meter = ring;
    var headline = '';
    String? detail;
    MtCardAction? primary;
    MtCardAction? secondary;

    // An action the server cannot do yet has no button at all.
    MtCardAction? act(String label, VoidCallback f, [ServerFeature? needs]) =>
        needs != null && !context.serverAllows(needs)
        ? null
        : MtCardAction(label: label, onPressed: offline ? null : f);

    switch (m.state) {
      case MembershipState.active:
        headline = l10n.feeSentActive(date);
        detail = l10n.feeSentActiveSub(amount);
        primary = act(l10n.feeActManage, nav.manageFee);
        secondary = v2
            ? null
            : act(l10n.feeActPayments, nav.payments, ServerFeature.portal);
      case MembershipState.expiring:
        statusLabel = l10n.feeStatusExpiring(days);
        tone = MtTone.alarm;
        headline = l10n.feeSentExpiring(date);
        detail = l10n.feeSentExpiringSub;
        primary = act(l10n.feeActRenew, nav.renew, ServerFeature.renew);
        secondary = act(l10n.feeActManage, nav.manageFee);
      case MembershipState.expired:
        statusLabel = l10n.feeStatusExpired;
        tone = MtTone.alarm;
        headline = l10n.feeSentExpired(date);
        detail = l10n.feeSentExpiredSub;
        primary = act(l10n.feeActRejoin, nav.renew, ServerFeature.renew);
      case MembershipState.paymentFailed:
        statusLabel = l10n.feeStatusFailed;
        tone = MtTone.alarm;
        meter = MtFeeRing(
          value: '$days',
          unit: l10n.feeUnitPaidDays,
          fraction: m.fractionLeft(now),
        );
        headline = l10n.feeSentFailed;
        detail = m.graceUntil == null
            ? l10n.feeFailedHint
            : l10n.feeFailedUntil(MtFormat.date(context, m.graceUntil!));
        primary = act(
          l10n.feeActUpdateCard,
          nav.payments,
          ServerFeature.portal,
        );
        secondary = act(l10n.feeActManage, nav.manageFee);
      case MembershipState.pendingApproval:
        statusLabel = l10n.feeStatusPending;
        meter = MtFeeRing(value: l10n.feeRingBoard, unit: '', dashed: true);
        headline = l10n.feeSentPending;
        primary = act(l10n.feeActViewRequest, nav.application);
      case MembershipState.noAutoRenew:
        headline = l10n.feeSentNoAuto(date);
        detail = l10n.feeSentNoAutoSub;
        primary = act(l10n.feeActReactivate, nav.renew, ServerFeature.renew);
        secondary = act(l10n.feeActManage, nav.manageFee);
      case MembershipState.notMember:
        statusLabel = l10n.feeStatusNone;
        meter = MtFeeRing(
          value: MtFormat.moneyShort(context, m.amountCents, m.currency),
          unit: l10n.feeUnitYear,
          dashed: true,
        );
        headline = l10n.feeSentNone;
        primary = act(l10n.feeActJoin, nav.join, ServerFeature.join);
    }

    Widget? footer;
    // The strip draws the last paid year. A member paid more than a year
    // ahead is not inside it yet, so it would say "hoy" a year too late
    // (R2-functional 8): no strip then.
    final todayIndex = until == null ? -1 : MtYearHexStrip.indexFor(now, until);
    if (manage && until != null && todayIndex >= 0) {
      final start = DateTime(until.year - 1, until.month, until.day);
      footer = MtYearHexStrip(
        todayIndex: todayIndex,
        startLabel: MtFormat.monthYear(context, start),
        endLabel: MtFormat.monthYear(context, until),
        todayLabel: l10n.feeYearToday,
      );
    }

    return MtSubscriptionCard(
      key: ValueKey('fee-card-${m.state.name}'),
      kicker: l10n.feeKicker,
      statusLabel: statusLabel,
      tone: tone,
      meter: meter,
      headline: headline,
      detail: manage
          ? (m.autoRenew ? l10n.feeAutoOn(amount) : l10n.feeAutoOff)
          : detail,
      footer: footer,
      primary: manage ? null : primary,
      secondary: manage ? null : secondary,
      primaryIsOutlined: v2 && m.state == MembershipState.active,
    );
  }
}

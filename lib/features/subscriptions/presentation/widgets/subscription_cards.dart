import 'package:flutter/material.dart';
import 'package:multitec_app/core/config/server_features.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/clock.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_seat_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/claude_tier.dart';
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
    required this.manageSeat,
    required this.requestSeat,
    required this.waitlist,
    this.seatPayments,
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
      manageSeat: nop,
      requestSeat: nop,
      waitlist: nop,
    );
  }

  final VoidCallback manageFee;
  final VoidCallback payments;
  final VoidCallback renew;
  final VoidCallback join;
  final VoidCallback application;
  final VoidCallback manageSeat;
  final VoidCallback requestSeat;

  /// "Avisarme cuando haya plaza" on a full programme.
  final VoidCallback waitlist;

  /// The Claude seat's own card and receipts (its Stripe portal). Null: the
  /// seat has no payments button.
  final VoidCallback? seatPayments;
}

/// The two subscriptions with the same treatment. One widget, so another home
/// layout (variants B and C of the mockups) is a swap of this widget only.
class SubscriptionsOverview extends StatelessWidget {
  const SubscriptionsOverview({
    required this.membership,
    required this.seat,
    required this.now,
    required this.nav,
    this.isMember = true,
    this.offline = false,
    this.onRetrySeat,
    super.key,
  });

  /// Old data on screen: the buttons are off until the connection is back.
  final bool offline;
  final MembershipSubscription membership;

  /// Null when the seat could not be read: its card says so, the fee card
  /// stays.
  final ClaudeSeat? seat;
  final VoidCallback? onRetrySeat;
  final DateTime now;
  final PlanesNavigation nav;

  /// Visitors cannot ask for a seat: they are sent to join first.
  final bool isMember;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FeeSubscriptionCard(
          membership: membership,
          now: now,
          nav: nav,
          offline: offline,
        ),
        const SizedBox(height: 12),
        if (seat case final seat?)
          SeatSubscriptionCard(
            seat: seat,
            now: now,
            nav: nav,
            isMember: isMember,
            offline: offline,
          )
        else
          SeatErrorCard(onRetry: onRetrySeat),
      ],
    );
  }
}

/// The Claude card when the seat could not be read (Stripe down): it says so
/// and offers to try again, instead of guessing "Sin plaza".
class SeatErrorCard extends StatelessWidget {
  const SeatErrorCard({this.onRetry, super.key});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MtSubscriptionCard(
      key: const ValueKey('seat-card-error'),
      kicker: l10n.seatKicker,
      statusLabel: l10n.seatStatusUnknown,
      tone: MtTone.neutral,
      headline: l10n.errorCardTitle,
      detail: l10n.errorCardBody,
      primary: onRetry == null
          ? null
          : MtCardAction(label: l10n.retry, onPressed: onRetry),
      primaryIsOutlined: true,
    );
  }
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
        needs != null && !serverAllows(needs)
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
    if (manage && until != null) {
      final start = DateTime(until.year - 1, until.month, until.day);
      footer = MtYearHexStrip(
        todayIndex: MtYearHexStrip.indexFor(now, until),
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

class SeatSubscriptionCard extends StatelessWidget {
  const SeatSubscriptionCard({
    required this.seat,
    required this.now,
    required this.nav,
    this.manage = false,
    this.isMember = true,
    this.offline = false,
    super.key,
  });

  final bool offline;
  final bool isMember;
  final ClaudeSeat seat;
  final DateTime now;
  final PlanesNavigation nav;
  final bool manage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tierName = switch (seat.tier) {
      ClaudeTier.premium => l10n.seatTierPremium,
      ClaudeTier.standard => l10n.seatTierStandard,
      null => null,
    };
    final cap = seat.capacity;
    final capacityText = l10n.seatCapacityLeft(cap.free, cap.total);
    // The tier lives in the second line, so the kicker never wraps.
    String? withTier(String? rest) {
      if (tierName == null) return rest;
      final line = l10n.seatTierLine(tierName);
      return rest == null ? line : '$line · $rest';
    }

    var statusLabel = l10n.seatStatusNone;
    var tone = MtTone.neutral;
    Widget? meter;
    var headline = '';
    String? detail;
    MtCardAction? primary;
    MtCardAction? secondary;

    MtCardAction? act(String label, VoidCallback? f, [ServerFeature? needs]) =>
        needs != null && !serverAllows(needs)
        ? null
        : MtCardAction(label: label, onPressed: offline ? null : f);

    switch (seat.state) {
      case ClaudeSeatState.none:
      case ClaudeSeatState.cancelled:
        final cancelled = seat.state == ClaudeSeatState.cancelled;
        if (cap.isFull) {
          statusLabel = l10n.seatStatusFull;
          headline = l10n.seatSentFull;
          primary = act(
            l10n.seatActNotify,
            nav.waitlist,
            ServerFeature.waitlist,
          );
        } else {
          statusLabel = cancelled
              ? l10n.seatStatusCancelled
              : l10n.seatStatusNone;
          headline = cancelled ? l10n.seatSentCancelled : l10n.seatSentNone;
          detail = capacityText;
          primary = isMember
              ? act(
                  l10n.seatActRequest,
                  nav.requestSeat,
                  ServerFeature.seatRequest,
                )
              : act(l10n.seatActJoinFirst, nav.join, ServerFeature.join);
          if (!isMember) headline = l10n.seatSentVisitor;
        }
      case ClaudeSeatState.paymentFailed:
        statusLabel = l10n.seatStatusFailed;
        tone = MtTone.alarm;
        headline = l10n.seatSentFailed;
        detail = seat.graceUntil == null
            ? l10n.seatFailedHint
            : l10n.seatFailedUntil(MtFormat.date(context, seat.graceUntil!));
        primary = nav.seatPayments == null
            ? act(l10n.seatActManage, nav.manageSeat)
            : act(
                l10n.feeActUpdateCard,
                nav.seatPayments!,
                ServerFeature.seatPortal,
              );
        if (nav.seatPayments != null) {
          secondary = act(l10n.seatActManage, nav.manageSeat);
        }
      case ClaudeSeatState.requested:
        statusLabel = l10n.seatStatusRequested;
        headline = l10n.seatSentRequested;
      case ClaudeSeatState.active:
        statusLabel = l10n.seatStatusActive;
        final charge = seat.nextChargeAt ?? ClaudeSeat.nextCharge(now);
        final left = charge.daysSince(now).clamp(0, 31);
        final price = MtFormat.money(
          context,
          seat.monthlyPriceCents ?? 0,
          seat.currency,
        );
        meter = _Countdown(
          days: left,
          unit: left == 0 ? l10n.seatUnitToday : l10n.seatUnitDaysN(left),
          lead: left == 0 ? l10n.seatToday : '$left',
          price: price,
        );
        headline = left == 0
            ? l10n.seatSentActiveToday(price)
            : l10n.seatSentActive(price, MtFormat.dayMonth(context, charge));
        detail = withTier(capacityText);
        primary = act(l10n.seatActManage, nav.manageSeat);
        if (nav.seatPayments != null) {
          secondary = act(
            l10n.seatActPayments,
            nav.seatPayments!,
            ServerFeature.seatPortal,
          );
        }
      case ClaudeSeatState.cancelling:
        statusLabel = l10n.seatStatusCancelling;
        final until =
            seat.accessUntil ??
            ClaudeSeat.endIfCancelled(now, seat.nextChargeAt);
        headline = l10n.seatSentCancelling(MtFormat.dayMonth(context, until));
        detail = withTier(null);
        primary = act(l10n.seatActManage, nav.manageSeat);
    }

    return MtSubscriptionCard(
      key: ValueKey('seat-card-${seat.state.name}'),
      kicker: l10n.seatKicker,
      statusLabel: statusLabel,
      tone: tone,
      meter: meter,
      meterBeside: false,
      headline: headline,
      detail: detail,
      primary: manage ? null : primary,
      secondary: manage ? null : secondary,
    );
  }
}

/// "8 días al cobro" with the tick strip under it.
class _Countdown extends StatelessWidget {
  const _Countdown({
    required this.days,
    required this.unit,
    required this.lead,
    required this.price,
  });

  final String lead;
  final int days;
  final String unit;
  final String price;

  @override
  Widget build(BuildContext context) {
    final c = context.mtColors;
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              lead,
              style: TextStyle(
                fontSize: MtFontSize.xxl,
                height: 1,
                fontWeight: FontWeight.w700,
                color: c.text,
                fontFeatures: MtTypography.tabularFigures,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                unit,
                style: TextStyle(
                  fontSize: MtFontSize.md,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
            ),
            Text(
              price,
              style: TextStyle(
                fontSize: MtFontSize.md,
                fontWeight: FontWeight.w700,
                color: c.text,
                fontFamily: MtTypography.mono,
                fontFeatures: MtTypography.tabularFigures,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        MtTickStrip(
          total: 30,
          // On the charge day the whole strip is full.
          remaining: days == 0 ? 30 : days,
          semanticLabel: '$lead $unit',
        ),
      ],
    );
  }
}

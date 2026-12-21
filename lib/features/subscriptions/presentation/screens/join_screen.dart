import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/ui/layout/mt_layout.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/subscriptions/presentation/cubits/membership_actions_cubit.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/subscriptions_scaffold.dart';

/// Mockup 07: a visitor joins. Price, three steps, refund box, perks.
class JoinScreen extends StatelessWidget {
  const JoinScreen({this.onPay, super.key});

  final Future<void> Function(BuildContext)? onPay;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    final perks = [
      l10n.joinPerk1,
      l10n.joinPerk2,
      l10n.joinPerk3,
      l10n.joinPerk4,
      l10n.joinPerk5,
    ];
    return SubscriptionsScaffold(
      // Phone: the bar names the area and the heading says "Únete a
      // Multitec" once. Desktop: the page head keeps the short title.
      title: context.isDesktop ? l10n.joinTitle : l10n.feeKicker,
      showUpdated: false,
      children: (context, state) {
        final m = state.membership!;
        final price = MtFormat.moneyShort(context, m.amountCents, m.currency);
        return [
          MtPageTitle(
            l10n.joinHeading,
            kicker: context.isDesktop ? l10n.feeKicker : null,
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: c.inkRaised,
              borderRadius: context.mtShape.radiusXl,
              border: Border.all(color: c.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: price,
                        style: TextStyle(
                          fontSize: MtFontSize.hero,
                          fontWeight: FontWeight.w700,
                          color: c.accent,
                        ),
                      ),
                      TextSpan(
                        text: ' ${l10n.joinPriceUnit}',
                        style: TextStyle(
                          fontSize: MtFontSize.md,
                          color: c.textDim,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.joinPriceLine,
                  style: TextStyle(
                    fontSize: MtFontSize.base,
                    height: 1.45,
                    color: c.textDim,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          MtHexTimeline(
            current: 0,
            steps: [
              MtStep(title: l10n.joinStep1, subtitle: l10n.joinStep1Sub),
              MtStep(title: l10n.joinStep2, subtitle: l10n.joinStep2Sub),
              MtStep(title: l10n.joinStep3, subtitle: l10n.joinStep3Sub),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.inkRaised,
              borderRadius: context.mtShape.radiusXl,
              border: Border.all(color: c.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.joinRefundTitle.toUpperCase(),
                  style: TextStyle(
                    fontSize: MtFontSize.sm,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.3,
                    color: c.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.joinRefundBody,
                  style: TextStyle(height: 1.4, color: c.textDim),
                ),
              ],
            ),
          ),
          MtSectionTitle(l10n.joinIncludes, top: 24),
          MtBox(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                for (var i = 0; i < perks.length; i++)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: i == perks.length - 1
                          ? null
                          : Border(bottom: BorderSide(color: c.line)),
                    ),
                    child: Row(
                      children: [
                        MtHexDot(
                          color: c.accent,
                          size: 24,
                          child: Icon(
                            Icons.check_rounded,
                            size: 15,
                            color: c.onAccent,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            perks[i],
                            style: TextStyle(color: c.text),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ];
      },
      bottom: (context, state) {
        final m = state.membership!;
        // Phone: the same stack as before. Desktop: an action row
        // (R4-desktop 9).
        return MtBottomButtons(
          buttons: [
            FilledButton(
              onPressed: () => (onPay ?? _startJoin)(context),
              child: Text(
                l10n.joinPay(
                  MtFormat.moneyShort(context, m.amountCents, m.currency),
                ),
              ),
            ),
          ],
          note: Text(
            l10n.joinSecure,
            style: context.isDesktop
                ? null
                : TextStyle(fontSize: MtFontSize.base, color: c.textDim),
          ),
        );
      },
    );
  }
}

/// Asks for the checkout page of a visitor; the route opens it.
Future<void> _startJoin(BuildContext context) =>
    context.read<MembershipActionsCubit>().join();

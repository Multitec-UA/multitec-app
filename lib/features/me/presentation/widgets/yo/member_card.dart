import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/me/presentation/widgets/photo_sheet.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/member_profile.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_state.dart';
import 'package:multitec_app/features/subscriptions/domain/entities/membership_subscription.dart';

/// The member card (`MtMemberCard`): light Gris 5, dark Rojo 5 with a Rojo 1
/// edge; the Google photo (or the silhouette) with "Cambiar foto", then the
/// member number and date in Martian Mono and the QR on white.
class MemberCard extends StatelessWidget {
  const MemberCard({
    required this.profile,
    required this.membership,
    super.key,
  });

  final MemberProfile profile;
  final MembershipSubscription membership;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isMember = profile.role.isMember;
    final until = membership.paidUntil;
    final dark = Theme.of(context).brightness == Brightness.dark;
    const dim = MtPalette.gris;
    final mono = mtMono(MtPalette.gris1, MtFontSize.base);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? MtPalette.rojo5 : MtPalette.gris5,
        borderRadius: context.mtShape.radiusXl,
        border: Border.all(color: dark ? MtPalette.rojo1 : MtPalette.gris4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              MtAvatar(
                url: profile.photoUrl,
                size: MtAvatarSize.large,
                onBand: true,
                semanticLabel: l10n.avatarLabel(profile.displayName),
                onTap: () => showPhotoSheet(context, profile),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => showPhotoSheet(context, profile),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (isMember ? l10n.yoMemberKicker : l10n.yoCardVisitor)
                            .toUpperCase(),
                        style: const TextStyle(
                          fontSize: MtFontSize.sm,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.8,
                          color: MtPalette.rojo1,
                        ),
                      ),
                      // A visitor's /me has no name (R3-3): never a blank line.
                      Text(
                        profile.displayName.trim().isEmpty
                            ? l10n.yoCardNoName
                            : profile.displayName,
                        style: const TextStyle(
                          fontSize: MtFontSize.md,
                          fontWeight: FontWeight.w700,
                          color: MtPalette.gris1,
                        ),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 28),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.photo_camera,
                              size: 16,
                              color: MtPalette.rojo1,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.yoChangePhoto,
                              style: const TextStyle(
                                fontSize: MtFontSize.sm,
                                fontWeight: FontWeight.w700,
                                color: MtPalette.rojo1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: dark ? MtPalette.rojo4 : MtPalette.gris4),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (profile.memberNumber != null)
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: '${l10n.yoNumberLabel} '),
                            TextSpan(
                              text: profile.memberNumber.toString().padLeft(
                                4,
                                '0',
                              ),
                              style: mono,
                            ),
                          ],
                        ),
                        style: const TextStyle(
                          fontSize: MtFontSize.sm,
                          color: dim,
                        ),
                      ),
                    if (until != null) ...[
                      const SizedBox(height: 8),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: '${l10n.yoCardValidUntil} '),
                            TextSpan(
                              text: MtFormat.date(context, until),
                              style: mono,
                            ),
                          ],
                        ),
                        style: const TextStyle(
                          fontSize: MtFontSize.sm,
                          color: dim,
                        ),
                      ),
                    ],
                    // Only a year that ran out is "Caducada"; a visitor
                    // never had one (R2-functional 4).
                    if (membership.state == MembershipState.expired) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.feeStatusExpired.toUpperCase(),
                        style: const TextStyle(
                          fontSize: MtFontSize.sm,
                          fontWeight: FontWeight.w700,
                          color: MtPalette.rojo1,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (isMember)
                MtQrMark(
                  size: 84,
                  data:
                      'https://multitecua.com/socio/verificar?n=${profile.memberNumber ?? 0}',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

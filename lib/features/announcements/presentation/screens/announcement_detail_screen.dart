import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/actions/external_launcher.dart';
import 'package:multitec_app/core/ui/components/mt/mt.dart';
import 'package:multitec_app/core/ui/design/tokens/tokens.dart';
import 'package:multitec_app/core/utils/mt_format.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_cubit.dart';
import 'package:multitec_app/features/announcements/presentation/cubits/announcements_state.dart';

/// A notice from the board: title, date, summary and the link when there is
/// one. Found by id in the app-wide notices, so a reload or a direct link
/// opens it too.
class AnnouncementDetailScreen extends StatefulWidget {
  const AnnouncementDetailScreen({required this.announcementId, super.key});

  final String announcementId;

  @override
  State<AnnouncementDetailScreen> createState() =>
      _AnnouncementDetailScreenState();
}

class _AnnouncementDetailScreenState extends State<AnnouncementDetailScreen> {
  @override
  void initState() {
    super.initState();
    // A deep link can open this screen before the home ever loaded notices.
    final cubit = context.read<AnnouncementsCubit>();
    if (cubit.state.status.isInitial) cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.mtColors;
    return BlocBuilder<AnnouncementsCubit, AnnouncementsState>(
      builder: (context, state) {
        final announcement = state.byId(widget.announcementId);
        if (announcement == null) {
          return MtScreen(
            title: l10n.noticeTitle,
            children: [
              if (state.status.isInitial || state.status.isLoading)
                const MtSkeleton(height: 120, radius: 8)
              // A failed load is not a missing notice.
              else if (state.status.isFailure)
                MtEmptyState(
                  title: l10n.errorCardTitle,
                  body: l10n.errorCardBody,
                  icon: Icons.cloud_off_rounded,
                  actionLabel: l10n.retry,
                  onAction: context.read<AnnouncementsCubit>().load,
                )
              else
                MtEmptyState(
                  title: l10n.notFoundTitle,
                  body: l10n.notFoundBody,
                ),
            ],
          );
        }
        final url = announcement.url;
        return MtScreen(
          title: l10n.noticeTitle,
          bottom: url == null
              ? null
              : SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => openExternal(context, url),
                    icon: const Icon(Icons.open_in_new_rounded, size: 20),
                    label: Text(l10n.noticeOpen),
                  ),
                ),
          children: [
            MtPageTitle(
              announcement.title,
              kicker: MtFormat.date(context, announcement.publishedAt),
            ),
            Text(
              announcement.summary,
              style: TextStyle(
                fontSize: MtFontSize.md,
                height: 1.45,
                color: c.text,
              ),
            ),
          ],
        );
      },
    );
  }
}

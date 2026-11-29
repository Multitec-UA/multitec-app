import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:multitec_app/core/l10n/l10n.dart';
import 'package:multitec_app/core/ui/design/theme/theme.dart';
import 'package:multitec_app/features/subscriptions/presentation/widgets/external_launcher.dart';

/// Multitec's privacy page. None is published yet (M-11: not on
/// multitecua.com, info.multitecua.com, claude.multitecua.com or
/// socios.multitecua.com), so by default there is no link at all instead of
/// one to an unrelated site. Build with `--dart-define=MT_PRIVACY_URL=<url>`
/// once the board publishes it.
const String privacyPolicyUrl = String.fromEnvironment('MT_PRIVACY_URL');

class PrivacyPolicyText extends StatelessWidget {
  const PrivacyPolicyText({this.url = privacyPolicyUrl, super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') return const SizedBox.shrink();
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: context.l10n.privacyPolicyPrefix,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          TextSpan(
            text: context.l10n.privacyPolicyLinkText,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colors.primaryBase,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () => openExternal(context, uri),
          ),
          TextSpan(
            text: context.l10n.privacyPolicySuffix,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

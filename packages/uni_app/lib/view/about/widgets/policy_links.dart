import 'package:flutter/material.dart';
import 'package:uni/controller/privacy/policy_configuration.dart';
import 'package:uni/generated/l10n.dart';
import 'package:uni/view/widgets/toast_message.dart';
import 'package:url_launcher/url_launcher.dart';

class PolicyLinks extends StatelessWidget {
  const PolicyLinks({
    super.key,
    this.showTerms = true,
    this.showFallback = false,
  });

  final bool showTerms;
  final bool showFallback;

  Future<void> _open(BuildContext context, String url) async {
    try {
      if (await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } catch (_) {
      // Opening a policy is safe to retry once a browser is available.
    }
    if (context.mounted) {
      await ToastMessage.error(context, S.of(context).policy_open_error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final pending = (showTerms && uniTermsUrl.isEmpty) || uniPrivacyUrl.isEmpty;
    final theme = Theme.of(context);
    final style = TextButton.styleFrom(
      foregroundColor: theme.colorScheme.onSecondary,
      textStyle: theme.textTheme.bodyLarge?.copyWith(
        decoration: TextDecoration.underline,
      ),
      padding: EdgeInsets.zero,
      minimumSize: const Size(0, 40),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return Wrap(
      spacing: 16,
      children: [
        if (showTerms && uniTermsUrl.isNotEmpty)
          TextButton(
            style: style,
            onPressed: () => _open(context, uniTermsUrl),
            child: Text(l10n.terms),
          ),
        if (uniPrivacyUrl.isNotEmpty)
          TextButton(
            style: style,
            onPressed: () => _open(context, uniPrivacyUrl),
            child: Text(l10n.privacy_policy),
          ),
        if (pending && showFallback)
          TextButton(
            style: style,
            onPressed: () => _open(context, uniProjectUrl),
            child: Text(l10n.policy_pending),
          ),
        if (!showTerms && uniPrivacyContact.isNotEmpty)
          TextButton(
            style: style,
            onPressed: () => _open(context, 'mailto:$uniPrivacyContact'),
            child: Text(l10n.privacy_contact),
          ),
      ],
    );
  }
}

class TelemetryDisclosure extends StatelessWidget {
  const TelemetryDisclosure({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(S.of(context).telemetry_disclosure),
        if (uniPrivacyUrl.isNotEmpty) const PolicyLinks(showTerms: false),
      ],
    );
  }
}

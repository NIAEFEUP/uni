import 'package:flutter/material.dart';
import 'package:uni/generated/l10n.dart';
import 'package:uni/view/about/widgets/terms_and_conditions.dart';
import 'package:uni/view/profile/widgets/privacy_data_settings.dart';
import 'package:uni/view/widgets/uni_action_dialog.dart';

class TermsAndConditionsButton extends StatelessWidget {
  const TermsAndConditionsButton({super.key});

  Future<void> _open(BuildContext context, String title, Widget content) =>
      showDialog<void>(
        context: context,
        builder: (context) => UniActionDialog(
          title: title,
          content: content,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(MaterialLocalizations.of(context).closeButtonLabel),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = S.of(context);
    final style = TextButton.styleFrom(
      foregroundColor: theme.colorScheme.onSurfaceVariant,
      textStyle: theme.textTheme.bodyLarge,
    );
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        TextButton(
          style: style,
          onPressed: () =>
              _open(context, l10n.terms, const TermsAndConditions()),
          child: Text(l10n.terms),
        ),
        TextButton(
          style: style,
          onPressed: () => _open(
            context,
            l10n.privacy_settings,
            const PrivacyDataSettings(),
          ),
          child: Text(l10n.privacy_settings),
        ),
      ],
    );
  }
}

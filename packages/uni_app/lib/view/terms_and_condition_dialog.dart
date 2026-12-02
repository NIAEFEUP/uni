import 'package:flutter/material.dart';
import 'package:uni/controller/fetchers/core/terms_and_conditions_fetcher.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/generated/l10n.dart';
import 'package:uni/view/about/widgets/terms_and_conditions.dart';
import 'package:uni_ui/modal/modal.dart';

enum TermsAndConditionsState { accepted, rejected }

class TermsAndConditionDialog {
  TermsAndConditionDialog._();

  static Future<TermsAndConditionsState> buildIfTermsChanged(
    BuildContext context,
  ) async {
    final termsAreAccepted =
        await updateTermsAndConditionsAcceptancePreference();

    if (termsAreAccepted) {
      return TermsAndConditionsState.accepted;
    }
    if (!context.mounted) {
      return TermsAndConditionsState.rejected;
    }
    final decision = await showDialog<TermsAndConditionsState>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return ModalDialog(
          children: [
            Text(
              S.of(context).terms_change,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 16),
            const Expanded(
              child: SingleChildScrollView(child: TermsAndConditions()),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(context, TermsAndConditionsState.rejected),
                  child: Text(
                    S.of(context).reject,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.pop(context, TermsAndConditionsState.accepted),
                  style: TextButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.onSecondary,
                  ),
                  child: Text(
                    S.of(context).accept,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
    if (decision == TermsAndConditionsState.accepted) {
      await acceptTermsAndConditions();
      return TermsAndConditionsState.accepted;
    }
    await PreferencesController.setTermsAndConditionsAcceptance(
      areAccepted: false,
    );
    return TermsAndConditionsState.rejected;
  }
}

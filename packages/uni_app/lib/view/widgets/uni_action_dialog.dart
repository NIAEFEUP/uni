import 'package:flutter/material.dart';
import 'package:uni_ui/modal/modal.dart';

class UniActionDialog extends StatelessWidget {
  const UniActionDialog({
    required this.title,
    required this.content,
    required this.actions,
    super.key,
  });

  final String title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ModalDialog(
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(title, style: theme.textTheme.headlineLarge),
        ),
        const SizedBox(height: 12),
        Flexible(
          child: SingleChildScrollView(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: DefaultTextStyle(
                style: theme.textTheme.titleMedium!.copyWith(
                  color: colors.onSecondary,
                ),
                child: content,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextButtonTheme(
          data: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: colors.onSecondary,
              textStyle: theme.textTheme.bodyLarge,
            ),
          ),
          child: FilledButtonTheme(
            data: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: colors.onSecondary,
                foregroundColor: colors.secondary,
                textStyle: theme.textTheme.bodyLarge,
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              child: OverflowBar(
                alignment: MainAxisAlignment.end,
                spacing: 8,
                overflowSpacing: 4,
                children: actions,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

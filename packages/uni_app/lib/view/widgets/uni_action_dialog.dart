import 'package:flutter/material.dart';
import 'package:uni_ui/modal/modal.dart';
import 'package:uni_ui/modal/widgets/header_info.dart';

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
        ModalHeader(name: title),
        Flexible(
          child: SingleChildScrollView(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: DefaultTextStyle(
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: colors.onSecondary,
                ),
                child: content,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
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

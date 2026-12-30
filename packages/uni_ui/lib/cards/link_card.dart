import 'package:flutter/material.dart';
import 'package:uni_ui/cards/generic_card.dart';
import 'package:uni_ui/icons.dart';

class LinkCard extends StatelessWidget {
  const LinkCard({
    super.key,
    required this.icon,
    required this.title,
    required this.tooltip,
    required this.onTap,
  });

  final UniIconData icon;
  final String title;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GenericCard(
      tooltip: tooltip,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            spacing: 16,
            children: [
              UniIcon(icon, size: 30, color: theme.colorScheme.onSecondary),
              Expanded(child: Text(title, style: theme.textTheme.bodyLarge)),
              Icon(
                Icons.open_in_new,
                size: 25,
                color: theme.colorScheme.onSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

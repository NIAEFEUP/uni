import 'package:material_ui/material_ui.dart';
import 'package:uni_ui/icons.dart';

class TabIcon extends StatelessWidget {
  const TabIcon({super.key, required this.icon, required this.text});

  final UniIconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          UniIcon(icon, color: Theme.of(context).colorScheme.onSecondary),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

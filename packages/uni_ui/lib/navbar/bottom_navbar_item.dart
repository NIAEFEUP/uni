import 'package:material_ui/material_ui.dart';
import 'package:uni_ui/icons.dart';

class BottomNavbarItem {
  BottomNavbarItem({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final UniIconData icon;
  final bool Function() isSelected;
  final void Function() onTap;

  BottomNavigationBarItem toBottomNavigationBarItem(BuildContext context) {
    return BottomNavigationBarItem(
      icon: Container(
        padding: EdgeInsets.all(6),
        decoration: isSelected()
            ? BoxDecoration(
                color: Theme.of(context).colorScheme.onTertiary,
                borderRadius: BorderRadius.circular(10),
              )
            : null,
        child: UniIcon(
          icon,
          size: 32,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      label: '',
    );
  }
}

import 'package:material_ui/material_ui.dart';

class DayOfWeekTab extends StatelessWidget {
  const DayOfWeekTab({
    super.key,
    required this.isSelected,
    required this.weekDay,
    required this.day,
    required this.isToday,
  });

  final bool isSelected;
  final String weekDay;
  final String day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5),
      width: 45,
      height: 50,
      decoration: BoxDecoration(
        color: isSelected
            ? Theme.of(context).colorScheme.secondary
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            weekDay,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: isToday ? FontWeight.w700 : null,
            ),
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            maxLines: 1,
          ),
          Text(
            day,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: isToday ? FontWeight.w700 : null,
            ),
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}

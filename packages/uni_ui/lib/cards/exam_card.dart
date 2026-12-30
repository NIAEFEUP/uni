import 'package:flutter/material.dart';
import 'package:uni_ui/cards/generic_card.dart';
import 'package:uni_ui/theme.dart';
import 'package:uni_ui/icons.dart';

class ExamCard extends StatelessWidget {
  const ExamCard({
    super.key,
    required this.name,
    required this.acronym,
    required this.rooms,
    required this.type,
    this.startTime,
    this.isInvisible = false,
    this.showIcon = true,
    this.iconAction,
    this.examDay,
    this.examMonth,
    this.onClick,
  });

  final String name;
  final String acronym;
  final List<String> rooms;
  final String type;
  final String? startTime;
  final bool isInvisible;
  final bool showIcon;
  final Function()? iconAction;
  final String? examDay;
  final String? examMonth;
  final VoidCallback? onClick;

  static const Map<String, Color> examTypeColors = {
    'MT': BadgeColors.mt,
    'EN': BadgeColors.en,
    'ER': BadgeColors.er,
    'EE': BadgeColors.ee,
  };

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isInvisible ? 0.6 : 1.0,
      child: GenericCard(
        shadowColor: Theme.of(context).colorScheme.shadow.withAlpha(0x25),
        blurRadius: 2,
        key: key,
        tooltip: name,
        onClick: onClick,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          acronym,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.fade,
                          style: Theme.of(context).textTheme.titleLarge!,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Badge(
                        label: Text(type),
                        backgroundColor: examTypeColors[type],
                        textColor: Theme.of(context).colorScheme.surface,
                      ),
                    ],
                  ),
                  Text(
                    name,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium!,
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      UniIcon(
                        UniIcons.clock,
                        color: Theme.of(context).colorScheme.onSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        startTime ?? "--:--",
                        style: Theme.of(context).textTheme.labelMedium!,
                      ),
                      if (examDay != null && examMonth != null) ...[
                        const SizedBox(width: 8),
                        UniIcon(
                          UniIcons.calendarBlank,
                          color: Theme.of(context).colorScheme.onSecondary,
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$examDay $examMonth',
                          style: Theme.of(context).textTheme.labelMedium!,
                        ),
                      ],
                      const SizedBox(width: 8),
                      if (rooms.isNotEmpty)
                        UniIcon(
                          UniIcons.mapPin,
                          color: Theme.of(context).colorScheme.onSecondary,
                          size: 20,
                        ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: ShaderMask(
                          shaderCallback: (Rect bounds) {
                            return const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: <Color>[Colors.black, Colors.transparent],
                              stops: [0.8, 1.0],
                            ).createShader(bounds);
                          },
                          blendMode: BlendMode.dstIn,
                          child: SingleChildScrollView(
                            physics: const NeverScrollableScrollPhysics(),
                            scrollDirection: Axis.horizontal,
                            child: Text(
                              rooms.join(" "),
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (showIcon)
              IconButton(
                onPressed: iconAction ?? () {},
                icon: UniIcon(
                  isInvisible ? UniIcons.eyeVisible : UniIcons.eyeHidden,
                  color: Theme.of(context).colorScheme.onSecondary,
                  size: 35,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

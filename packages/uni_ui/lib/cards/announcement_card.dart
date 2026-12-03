import 'package:flutter/material.dart';
import 'package:uni_ui/cards/generic_card.dart';

const double announcementCardAspectRatio =
    426 / 80; // Aspect ratio of a banner (426 px : 80 px)

class AnnouncementCard extends StatelessWidget {
  const AnnouncementCard({
    super.key,
    required this.title,
    required this.image,
    required this.openLink,
  });

  final String title;
  final Widget image;
  final void Function()? openLink;

  @override
  Widget build(BuildContext context) {
    return GenericCard(
      onClick: openLink,
      shadowColor: Theme.of(context).colorScheme.shadow.withAlpha(0x25),
      blurRadius: 2,
      tooltip: title,
      padding: EdgeInsets.zero,
      child: Container(
        decoration: BoxDecoration(color: CardTheme.of(context).color),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(aspectRatio: announcementCardAspectRatio, child: image),
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 12.0,
                horizontal: 20.0,
              ),
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleLarge,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

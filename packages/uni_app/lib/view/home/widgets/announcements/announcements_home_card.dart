import 'package:cached_network_image/cached_network_image.dart';
import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:flutter/material.dart';
import 'package:uni/generated/l10n.dart';
import 'package:uni/model/entities/announcement.dart';
import 'package:uni/model/providers/riverpod/announcements_provider.dart';
import 'package:uni/model/providers/riverpod/default_consumer.dart';
import 'package:uni/view/home/widgets/announcements/announcements_card_shimmer.dart';
import 'package:uni/view/home/widgets/generic_home_card.dart';
import 'package:uni/view/widgets/icon_label.dart';
import 'package:uni_ui/cards/announcement_card.dart';
import 'package:uni_ui/icons.dart';
import 'package:url_launcher/url_launcher.dart';

class AnnouncementsHomeCard extends GenericHomecard {
  const AnnouncementsHomeCard({super.key})
    : super(titlePadding: const EdgeInsets.symmetric(horizontal: 20));

  @override
  String getTitle(BuildContext context) {
    return S.of(context).announcements;
  }

  @override
  Widget buildCardContent(BuildContext context) {
    return DefaultConsumer<List<Announcement>>(
      provider: announcementsProvider,
      loadingWidget: const Center(child: AnnouncementsCardShimmer()),
      nullContentWidget: Center(
        child: IconLabel(
          icon: UniIcon(
            size: 45,
            UniIcons.announcement,
            color: Theme.of(context).colorScheme.onSecondary,
          ),
          label: S.of(context).no_announcements,
          labelTextStyle: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
      hasContent: (announcementsList) => announcementsList.isNotEmpty,
      builder: (context, ref, announcementsList) {
        return ExpandablePageView.builder(
          controller: PageController(viewportFraction: 0.9),
          itemCount: announcementsList.length,
          itemBuilder: (context, index) {
            final announcement = announcementsList[index];
            final fallback = ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            );
            return AnnouncementCard(
              title: announcement.title,
              image: announcement.image.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: announcement.image,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => const SizedBox.expand(),
                    )
                  : fallback,
              openLink: () {
                final uri = Uri.tryParse(announcement.link);
                if (uri != null) {
                  launchUrl(uri);
                }
              },
            );
          },
        );
      },
    );
  }

  @override
  void onCardClick(BuildContext context) {
    // no action
  }
}

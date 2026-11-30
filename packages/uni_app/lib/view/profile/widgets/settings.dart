import 'package:flutter/material.dart';
import 'package:uni/controller/networking/network_router.dart';
import 'package:uni/controller/networking/url_launcher.dart';
import 'package:uni/generated/l10n.dart';
import 'package:uni/utils/navigation_items.dart';
import 'package:uni/view/profile/widgets/app_version_text.dart';
import 'package:uni/view/profile/widgets/locale_switch_button.dart';
import 'package:uni/view/profile/widgets/notifications_dialog.dart';
import 'package:uni/view/profile/widgets/privacy_data_settings.dart';
import 'package:uni/view/profile/widgets/theme_switch_button.dart';
import 'package:uni/view/profile/widgets/usage_stats_switch.dart';
import 'package:uni_ui/cards/generic_card.dart';
import 'package:uni_ui/cards/profile_list_tile.dart';
import 'package:uni_ui/icons.dart';

class Settings extends StatelessWidget {
  const Settings({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.of(context).settings,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          GenericCard(
            tooltip: S.of(context).settings,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                ProfileListTile(
                  icon: UniIcons.pallete,
                  title: S.of(context).theme,
                  trailing: const ThemeSwitchButton(),
                ),
                ProfileListTile(
                  icon: UniIcons.globeHemisphereWest,
                  title: S.of(context).language,
                  trailing: const LocaleSwitchButton(),
                ),
                ProfileListTile(
                  icon: UniIcons.chartBar,
                  title: S.of(context).collect_usage_stats,
                  subtitle: S.of(context).telemetry_disclosure,
                  trailing: const UsageStatsSwitch(),
                ),
                ProfileListTile(
                  icon: UniIcons.notification,
                  title: S.of(context).notifications,
                  onTap: () {
                    showDialog<NotificationsDialog>(
                      context: context,
                      builder: (context) => const NotificationsDialog(),
                    );
                  },
                ),
              ],
            ),
          ),
          GenericCard(
            tooltip: S.of(context).privacy_settings,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    S.of(context).privacy_settings,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const PrivacyDataSettings(),
                ],
              ),
            ),
          ),
          GenericCard(
            tooltip: S.of(context).leave_feedback,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ProfileListTile(
              icon: UniIcons.thumbsUp,
              title: S.of(context).leave_feedback,
              subtitle: S.of(context).feedback_description,
              trailing: UniIcon(
                UniIcons.caretRight,
                color: Theme.of(context).colorScheme.onSecondary,
              ),
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/${NavigationItem.navBugreport.route}',
                );
              },
            ),
          ),
          GenericCard(
            tooltip: S.of(context).terms,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ProfileListTile(
              icon: UniIcons.gavel,
              title: S.of(context).terms,
              trailing: UniIcon(
                UniIcons.caretRight,
                color: Theme.of(context).colorScheme.onSecondary,
              ),
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/${NavigationItem.navAboutus.route}',
                );
              },
            ),
          ),

          GenericCard(
            tooltip: S.of(context).change_password,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ProfileListTile(
              icon: UniIcons.password,
              title: S.of(context).change_password,
              trailing: UniIcon(
                UniIcons.caretRight,
                color: Theme.of(context).colorScheme.onSecondary,
              ),
              onTap: () =>
                  launchUrlWithToast(context, 'https://self-id.up.pt/password'),
            ),
          ),

          GenericCard(
            tooltip: S.of(context).logout,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ProfileListTile(
              icon: UniIcons.signOut,
              title: S.of(context).logout,
              trailing: UniIcon(
                UniIcons.caretRight,
                color: Theme.of(context).colorScheme.onSecondary,
              ),
              onTap: NetworkRouter.authenticationController?.close,
            ),
          ),
          const AppVersionText(),
        ],
      ),
    );
  }
}

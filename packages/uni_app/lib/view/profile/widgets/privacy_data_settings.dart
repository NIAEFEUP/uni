import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uni/controller/cleanup.dart';
import 'package:uni/controller/local_storage/data_export.dart';
import 'package:uni/generated/l10n.dart';
import 'package:uni/utils/navigation_items.dart';
import 'package:uni/view/about/widgets/policy_links.dart';
import 'package:uni/view/widgets/toast_message.dart';
import 'package:uni/view/widgets/uni_action_dialog.dart';
import 'package:uni_ui/cards/profile_list_tile.dart';
import 'package:uni_ui/icons.dart';

class PrivacyDataSettings extends StatefulWidget {
  const PrivacyDataSettings({super.key});

  @override
  State<PrivacyDataSettings> createState() => _PrivacyDataSettingsState();
}

class _PrivacyDataSettingsState extends State<PrivacyDataSettings> {
  bool _busy = false;

  Future<void> _export() => _run(() async {
    final container = ProviderScope.containerOf(context);
    await DataExport.save(container);
  });

  Future<void> _confirmPurge() => _run(() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => UniActionDialog(
        title: S.of(context).privacy_purge,
        content: Text(S.of(context).privacy_purge_details),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(S.of(context).privacy_clear_action),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    await cleanupStoredData(context);
    if (mounted) {
      await Navigator.of(context).pushNamedAndRemoveUntil(
        '/${NavigationItem.navLogin.route}',
        (_) => false,
      );
    }
  });

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        await ToastMessage.error(context, S.of(context).privacy_action_error);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ProfileListTile(
          icon: UniIcons.file,
          title: l10n.privacy_export,
          subtitle: l10n.privacy_export_details,
          onTap: _busy ? null : _export,
        ),
        ProfileListTile(
          icon: UniIcons.trash,
          title: l10n.privacy_purge,
          onTap: _busy ? null : _confirmPurge,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.privacy_boundary, style: theme.textTheme.bodyMedium),
              const PolicyLinks(showTerms: false),
            ],
          ),
        ),
      ],
    );
  }
}

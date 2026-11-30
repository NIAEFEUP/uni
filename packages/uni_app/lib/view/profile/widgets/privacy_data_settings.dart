import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uni/controller/cleanup.dart';
import 'package:uni/controller/local_storage/data_export.dart';
import 'package:uni/generated/l10n.dart';
import 'package:uni/utils/navigation_items.dart';
import 'package:uni/view/about/widgets/policy_links.dart';
import 'package:uni/view/widgets/toast_message.dart';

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
      builder: (context) => AlertDialog(
        title: Text(S.of(context).privacy_purge),
        content: Text(S.of(context).privacy_purge_details),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(S.of(context).privacy_purge),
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
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(S.of(context).privacy_boundary),
      TextButton.icon(
        onPressed: _busy ? null : _export,
        icon: const Icon(Icons.download_outlined),
        label: Text(S.of(context).privacy_export),
      ),
      TextButton.icon(
        onPressed: _busy ? null : _confirmPurge,
        icon: const Icon(Icons.delete_outline),
        label: Text(S.of(context).privacy_purge),
      ),
      const PolicyLinks(showTerms: false),
    ],
  );
}

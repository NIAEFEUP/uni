import 'package:flutter/material.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/generated/l10n.dart';
import 'package:uni/observability/telemetry.dart';
import 'package:uni/view/widgets/toast_message.dart';

class UsageStatsSwitch extends StatefulWidget {
  const UsageStatsSwitch({super.key});

  @override
  State<StatefulWidget> createState() => _UsageStatsSwitchState();
}

class _UsageStatsSwitchState extends State<UsageStatsSwitch> {
  bool usageStatsToggle = PreferencesController.getUsageStatsToggle();

  Future<void> saveUsageStatsToggle({required bool value}) async {
    try {
      if (!value) {
        await Telemetry.setEnabled(false);
      }
      await PreferencesController.setUsageStatsToggle(value: value);
      if (mounted) {
        setState(() => usageStatsToggle = value);
      }
    } catch (_) {
      if (mounted) {
        await ToastMessage.error(context, S.of(context).privacy_action_error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Switch.adaptive(
      value: usageStatsToggle,
      onChanged: (value) => saveUsageStatsToggle(value: value),
      activeTrackColor: Theme.of(context).colorScheme.onSecondary,
      activeThumbColor: Theme.of(context).colorScheme.secondary,
      inactiveTrackColor: Theme.of(context).colorScheme.onSecondaryFixed,
      inactiveThumbColor: Theme.of(context).colorScheme.onSecondary,
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    );
  }
}

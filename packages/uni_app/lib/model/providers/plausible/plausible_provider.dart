import 'dart:async';
import 'dart:convert';

import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/utils/navigation_items.dart';

final plausibleProvider = Provider<PlausibleUsage?>(
  (ref) => throw UnimplementedError(),
);

class PlausibleProvider extends ConsumerStatefulWidget {
  const PlausibleProvider({
    required this.plausible,
    required this.child,
    super.key,
  });

  final PlausibleUsage? plausible;
  final Widget child;

  @override
  ConsumerState<PlausibleProvider> createState() => _PlausibleProviderState();
}

class _PlausibleProviderState extends ConsumerState<PlausibleProvider> {
  var _batteryLevel = 0;
  var _isInBatterySaveMode = true;
  ConnectivityResult _connectivityResult = ConnectivityResult.none;
  var _isUsageStatsEnabled = false;
  StreamSubscription<List<ConnectivityResult>>? _connectivity;
  StreamSubscription<bool>? _consent;

  var _canUpdateBatteryState = true;

  @override
  void initState() {
    super.initState();

    final plausible = widget.plausible;
    if (plausible != null) {
      plausible.enabled = false;

      _consent = PreferencesController.onStatsToggle.listen(_configure);
      _configure(PreferencesController.getUsageStatsToggle());
    }
  }

  void _configure(bool enabled) {
    _isUsageStatsEnabled = enabled;
    _updateAnalyticsState();
    if (!enabled) {
      unawaited(_connectivity?.cancel());
      _connectivity = null;
      return;
    }
    _connectivity ??= Connectivity().onConnectivityChanged.listen(
      _recordConnectivity,
    );
    unawaited(
      Future.wait([
        _updateBatteryState(),
        _updateConnectivityState(),
      ]).onError((error, stackTrace) => <void>[]),
    );
  }

  @override
  void dispose() {
    unawaited(_connectivity?.cancel());
    unawaited(_consent?.cancel());
    widget.plausible?.enabled = false;
    super.dispose();
  }

  void _updateAnalyticsState() {
    final plausible = widget.plausible;
    if (plausible != null) {
      plausible.enabled =
          _isUsageStatsEnabled &&
          !_isInBatterySaveMode &&
          _batteryLevel > 20 &&
          _connectivityResult == ConnectivityResult.wifi;

      Logger().d('Plausible enabled: ${plausible.enabled}');
    }
  }

  Future<void> _updateBatteryState() async {
    if (!_isUsageStatsEnabled || !_canUpdateBatteryState) {
      return;
    }

    _canUpdateBatteryState = false;
    Timer(const Duration(minutes: 1), () => _canUpdateBatteryState = true);

    final battery = Battery();
    _batteryLevel = await battery.batteryLevel;

    try {
      _isInBatterySaveMode = await battery.isInBatterySaveMode;
    } on PlatformException catch (_) {
      _isInBatterySaveMode = false;
    }

    _updateAnalyticsState();
  }

  Future<void> _updateConnectivityState() async {
    final connectivity = Connectivity();
    final connected = await connectivity.checkConnectivity();
    _recordConnectivity(connected);
  }

  void _recordConnectivity(List<ConnectivityResult> connectivity) {
    _connectivityResult = connectivity.contains(ConnectivityResult.wifi)
        ? ConnectivityResult.wifi
        : ConnectivityResult.none;
    _updateAnalyticsState();
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [plausibleProvider.overrideWithValue(widget.plausible)],
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (event) {
          final plausible = widget.plausible;
          if (plausible != null) {
            _updateBatteryState();
          }
        },
        child: widget.child,
      ),
    );
  }
}

class UniPlausibleObserver extends NavigatorObserver {
  UniPlausibleObserver(this.plausible);

  final PlausibleUsage plausible;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final path = route.settings.name;
    if (PreferencesController.getUsageStatsToggle() &&
        NavigationItem.values.any((item) => path == '/${item.route}')) {
      unawaited(plausible.event(page: path!));
    }
  }
}

class PlausibleUsage {
  PlausibleUsage(String url, this.domain)
    : endpoint = Uri.parse('${url.replaceFirst(RegExp(r'/$'), '')}/api/event');

  final Uri endpoint;
  final String domain;
  http.Client? _client;

  bool get enabled => _client != null;

  set enabled(bool value) {
    if (value) {
      _client ??= http.Client();
    } else {
      _client?.close();
      _client = null;
    }
  }

  Future<void> event({required String page}) async {
    final client = _client;
    if (client == null || !PreferencesController.getUsageStatsToggle()) {
      return;
    }
    try {
      await client.post(
        endpoint,
        headers: const {
          'Content-Type': 'application/json',
          'User-Agent': 'Uni mobile app',
          'X-Forwarded-For': '127.0.0.1',
        },
        body: jsonEncode({
          'name': 'pageview',
          'domain': domain,
          'url': 'app://localhost$page',
        }),
      );
    } on Exception catch (_) {
      // Optional analytics never needs to be retried.
    }
  }
}

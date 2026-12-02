import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:openid_client/openid_client.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:synchronized/synchronized.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/observability/sentry_delivery.dart';
import 'package:uni/session/exception.dart';

enum Operation {
  startup('Start Uni'),
  signIn('Sign in'),
  sigarraLogin('Sign in to SIGARRA'),
  federatedLogin('Sign in via U.Porto'),
  oidcDiscovery('Discover U.Porto login service'),
  oidcCallback('Complete U.Porto sign-in'),
  oidcExchange('Exchange U.Porto credentials with SIGARRA'),
  sessionRefresh('Refresh session'),
  academicRefresh('Refresh academic data'),
  scheduleRefresh('Refresh schedule'),
  cacheRead('Read the local cache'),
  scheduleWrite('Save schedule'),
  downloadWrite('Save offline download'),
  notifications('Refresh notifications'),
  pageLoad('Load page'),
  flutterError('Unhandled app error');

  const Operation(this.title);
  final String title;
}

enum Outcome {
  success,
  rejected,
  cancelled,
  offline,
  upstream,
  defect,
  cached,
  unavailable,
}

/// The sole automatic reporting entry point. Callers provide bounded labels,
/// and exception strings and university responses stay local.
abstract final class Telemetry {
  @visibleForTesting
  static double? testTraceSampleRate;
  static final _lock = Lock();
  static final _diagnostics = <String>[];
  static String get diagnostics => _diagnostics.join('\n');
  static void clearDiagnostics() => _diagnostics.clear();

  static void _remember(Operation operation, Outcome outcome) {
    if (_diagnostics.length == 15) {
      _diagnostics.removeAt(0);
    }
    _diagnostics.add('${operation.title}: ${outcome.name}');
  }

  static SentryDelivery? _delivery;
  static String? _release;
  static bool _enabled = false;
  static bool _wanted = false;
  static AppLifecycleListener? _lifecycle;
  static _ReleaseSession? _session;
  static void Function(FlutterErrorDetails)? _previousFlutterError;
  static bool Function(Object, StackTrace)? _previousPlatformError;

  static Future<void> setEnabled(bool value, {bool background = false}) {
    _wanted = value;
    if (!value) {
      _enabled = false;
      _delivery?.close();
      _lifecycle?.dispose();
      _lifecycle = null;
      _session = null;
    }
    return _lock.synchronized(() async {
      if (!value) {
        if (_delivery != null) {
          _delivery!.close();
          _delivery = null;
          FlutterError.onError = _previousFlutterError;
          PlatformDispatcher.instance.onError = _previousPlatformError;
          await Sentry.close();
        }
        return;
      }
      final dsn = uniSentryDsn;
      if (_enabled || !_wanted || dsn.isEmpty) {
        return;
      }
      final grant = PreferencesController.telemetryGrant;
      final info = await PackageInfo.fromPlatform();
      _release =
          '${info.packageName}.${Platform.operatingSystem}@'
          '${info.version}+${info.buildNumber}';
      _previousFlutterError = FlutterError.onError;
      _previousPlatformError = PlatformDispatcher.instance.onError;
      await Sentry.init((options) {
        options.dsn = dsn;
        _delivery = SentryDelivery(
          options,
          maySend: () async =>
              _enabled &&
              await PreferencesController.reloadTelemetryConsent() &&
              PreferencesController.telemetryGrant == grant,
        );
        options
          ..environment = sentryEnvironment
          ..release = _release
          ..sendDefaultPii = false
          ..sendClientReports = false
          ..enableDartSymbolication = false
          ..debug = false
          ..transport = _delivery!
          ..beforeSend = _prepareEvent
          ..beforeSendFeedback = ((_, _) => null)
          ..beforeBreadcrumb = ((_, _) => null)
          ..beforeSendLog = ((_, _) => null)
          ..beforeSendTransaction = ((_, _) => null)
          ..beforeSendMetric = _prepareMetric
          ..beforeSendSpan = _prepareSpan
          ..traceLifecycle = SentryTraceLifecycle.stream
          ..tracesSampleRate = testTraceSampleRate ?? 0.02;
        options.tracePropagationTargets.clear();
      });
      if (!_wanted) {
        return;
      }
      _enabled = true;
      FlutterError.onError = (details) {
        _previousFlutterError?.call(details);
        report(Operation.flutterError, details.exception, details.stack);
        _updateSession();
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        final handled = _previousPlatformError?.call(error, stack) ?? false;
        report(Operation.flutterError, error, stack);
        _updateSession(terminal: !handled);
        return handled;
      };
      if (!background) {
        _lifecycle = AppLifecycleListener(
          onResume: _startSession,
          onPause: _endSession,
          onDetach: _endSession,
        );
        _startSession();
      }
    });
  }

  static Future<void> finishBackground() async {
    if (_delivery == null) {
      return;
    }
    await Sentry.close();
    await setEnabled(false);
  }

  static void _startSession() {
    final release = _release;
    if (!_enabled || _session != null || release == null) {
      return;
    }
    final session = _session = _ReleaseSession(release);
    unawaited(_delivery?.sendSession(session.payload(init: true)));
  }

  static void _endSession() {
    final session = _session;
    _session = null;
    if (session != null) {
      unawaited(_delivery?.sendSession(session.payload(status: 'exited')));
    }
  }

  static void _updateSession({bool terminal = false}) {
    final session = _session;
    if (session == null) {
      return;
    }
    session.errors++;
    if (terminal) {
      _session = null;
    }
    unawaited(
      _delivery?.sendSession(
        session.payload(status: terminal ? 'crashed' : 'ok'),
      ),
    );
  }

  static Outcome classify(Object error) {
    return switch (error) {
      AuthenticationException(
        type: AuthenticationExceptionType.internetError,
      ) =>
        Outcome.offline,
      AuthenticationException(
        type: AuthenticationExceptionType.wrongCredentials ||
            AuthenticationExceptionType.expiredCredentials,
      ) =>
        Outcome.rejected,
      SignInCancelled() ||
      OpenIdException(code: 'access_denied') ||
      http.RequestAbortedException() => Outcome.cancelled,
      OpenIdException(code: 'invalid_grant' || 'login_required') =>
        Outcome.rejected,
      AuthenticationException(:final cause?) => classify(cause),
      AuthenticationException(type: AuthenticationExceptionType.upstream) ||
      SigarraExchangeFailure() => Outcome.upstream,
      HttpRequestException(:final statusCode) when statusCode >= 500 =>
        Outcome.upstream,
      SocketException() || TimeoutException() => Outcome.offline,
      _ => Outcome.defect,
    };
  }

  static void report(
    Operation operation,
    Object error,
    StackTrace? stackTrace, {
    Outcome? outcome,
  }) {
    final result = outcome ?? classify(error);
    _remember(operation, result);
    if (!_enabled || result != Outcome.defect && result != Outcome.upstream) {
      return;
    }
    unawaited(
      Sentry.captureEvent(
        SentryEvent(
          message: SentryMessage(operation.title),
          level: SentryLevel.error,
          tags: {'operation': operation.name, 'outcome': result.name},
          exceptions: [
            SentryException(
              type: operation.name,
              value: result.name,
              stackTrace: _safeFrames(stackTrace),
            ),
          ],
        ),
      ),
    );
  }

  static Future<T> measure<T>(
    Operation operation,
    Future<T> Function() action, {
    Outcome Function(T result)? classifyResult,
  }) {
    final delivery = _delivery;
    if (!_enabled) {
      return action();
    }
    final stopwatch = Stopwatch()..start();
    return Sentry.startSpan(operation.name, (span) async {
      var outcome = Outcome.success;
      try {
        final result = await action();
        outcome = classifyResult?.call(result) ?? Outcome.success;
        return result;
      } catch (error, stack) {
        outcome = classify(error);
        if (identical(delivery, _delivery)) {
          report(operation, error, stack, outcome: outcome);
        }
        rethrow;
      } finally {
        if (_enabled && identical(delivery, _delivery)) {
          if (outcome == Outcome.success) {
            _remember(operation, outcome);
          }
          final attributes = _attributes(operation, outcome);
          span.setAttributes(attributes);
          Sentry.metrics.count(
            'uni.operation.attempt',
            1,
            attributes: attributes,
          );
          Sentry.metrics.distribution(
            'uni.operation.duration',
            stopwatch.elapsedMilliseconds.toDouble(),
            unit: SentryMetricUnit.millisecond,
            attributes: attributes,
          );
        }
      }
    });
  }

  static Map<String, SentryAttribute> _attributes(
    Operation operation,
    Outcome outcome,
  ) => {
    'operation': SentryAttribute.string(operation.name),
    'outcome': SentryAttribute.string(outcome.name),
    'platform': SentryAttribute.string(Platform.operatingSystem),
    if (_release != null) 'release': SentryAttribute.string(_release!),
  };

  static SentryMetric? _prepareMetric(SentryMetric metric, Hint hint) {
    if (!_enabled ||
        !const {
          'uni.operation.attempt',
          'uni.operation.duration',
        }.contains(metric.name)) {
      return null;
    }
    final dimensions = _dimensions(metric.attributes);
    if (dimensions == null) {
      return null;
    }
    metric.attributes = dimensions;
    return metric;
  }

  static void _prepareSpan(SentrySpanV2 span, Hint hint) {
    final dimensions = _dimensions(span.attributes);
    final spanAttributes = {
      for (final key in const ['sentry.segment.name', 'sentry.transaction'])
        if (Operation.values.any(
          (item) => item.name == span.attributes[key]?.value,
        ))
          key: span.attributes[key]!,
      if (RegExp(
        r'^[a-f0-9]{16}$',
      ).hasMatch(span.attributes['sentry.segment.id']?.value.toString() ?? ''))
        'sentry.segment.id': span.attributes['sentry.segment.id']!,
      if (span.attributes['sentry.trace.lifecycle']?.value == 'stream')
        'sentry.trace.lifecycle': SentryAttribute.string('stream'),
      if (span.attributes['sentry.segment.name.source']?.value == 'custom')
        'sentry.segment.name.source': SentryAttribute.string('custom'),
    };
    if (!Operation.values.any((item) => item.name == span.name)) {
      span.name = 'unknown';
    }
    span.attributes.keys.toList().forEach(span.removeAttribute);
    span.setAttributes({...spanAttributes, ...?dimensions});
  }

  static Map<String, SentryAttribute>? _dimensions(
    Map<String, SentryAttribute> attributes,
  ) {
    final operation = attributes['operation']?.value;
    final outcome = attributes['outcome']?.value;
    final matches = Operation.values.where((item) => item.name == operation);
    final outcomes = Outcome.values.where((item) => item.name == outcome);
    if (matches.isEmpty || outcomes.isEmpty) {
      return null;
    }
    return _attributes(matches.single, outcomes.single);
  }

  @visibleForTesting
  static SentryEvent? sanitizeEvent(SentryEvent event, {String? release}) {
    final operation = Operation.values
        .where((item) => item.name == event.tags?['operation'])
        .firstOrNull;
    final outcome = Outcome.values
        .where((item) => item.name == event.tags?['outcome'])
        .firstOrNull;
    if (operation == null || outcome == null) {
      return null;
    }
    final stack = event.exceptions?.firstOrNull?.stackTrace?.frames
        .where((frame) => _safeSource.hasMatch(frame.fileName ?? ''))
        .map(
          (frame) => SentryStackFrame(
            fileName: frame.fileName,
            lineNo: frame.lineNo,
            colNo: frame.colNo,
            inApp: true,
          ),
        )
        .toList();
    final trace = event.contexts.trace;
    final contexts = Contexts();
    if (trace != null &&
        RegExp(r'^[a-f0-9]{32}$').hasMatch(trace.traceId.toString()) &&
        RegExp(r'^[a-f0-9]{16}$').hasMatch(trace.spanId.toString())) {
      contexts.trace = SentryTraceContext(
        traceId: trace.traceId,
        spanId: trace.spanId,
        operation: operation.name,
      );
    }
    return SentryEvent(
      contexts: contexts,
      eventId: event.eventId,
      timestamp: event.timestamp,
      platform: 'dart',
      release: release,
      environment: sentryEnvironment,
      message: SentryMessage(operation.title),
      level: SentryLevel.error,
      tags: {
        'operation': operation.name,
        'outcome': outcome.name,
        'platform': Platform.operatingSystem,
      },
      fingerprint: [
        operation.name,
        outcome.name,
        if (stack?.isNotEmpty ?? false)
          '${stack!.last.fileName}:${stack.last.lineNo}',
      ],
      exceptions: [
        SentryException(
          type: operation.name,
          value: outcome.name,
          stackTrace: stack == null ? null : SentryStackTrace(frames: stack),
        ),
      ],
    );
  }

  static SentryStackTrace? _safeFrames(StackTrace? stack) {
    if (stack == null) {
      return null;
    }
    final frames = _dartFrame
        .allMatches(stack.toString())
        .map(
          (match) => SentryStackFrame(
            fileName: match.group(1),
            lineNo: int.parse(match.group(2)!),
            colNo: int.parse(match.group(3)!),
            inApp: true,
          ),
        );
    return SentryStackTrace(frames: frames.take(40).toList().reversed.toList());
  }

  static final _dartFrame = RegExp(
    r'\((package:uni/[a-z_/]+\.dart):([0-9]+):([0-9]+)\)',
  );
  static final _safeSource = RegExp(r'^package:uni/[a-z_/]+\.dart$');

  static SentryEvent? _prepareEvent(SentryEvent event, Hint hint) =>
      _enabled ? sanitizeEvent(event, release: _release) : null;
}

class _ReleaseSession {
  _ReleaseSession(this.release);

  final String release;
  final DateTime started = DateTime.now().toUtc();
  final String id = SentryId.newId().toString().replaceFirstMapped(
    RegExp(r'^(.{8})(.{4})(.{4})(.{4})(.{12})$'),
    (match) => match.groups([1, 2, 3, 4, 5]).join('-'),
  );
  int errors = 0;

  Map<String, Object> payload({bool init = false, String status = 'ok'}) {
    final now = DateTime.now().toUtc();
    return {
      'sid': id,
      'init': init,
      'started': started.toIso8601String(),
      'timestamp': now.toIso8601String(),
      'status': status,
      'errors': errors,
      if (status != 'ok')
        'duration': now.difference(started).inMilliseconds / 1000,
      'attrs': {'release': release, 'environment': sentryEnvironment},
    };
  }
}

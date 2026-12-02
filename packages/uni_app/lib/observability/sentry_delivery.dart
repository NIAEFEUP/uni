import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:sentry_flutter/sentry_flutter.dart';

const sentryEnvironment = String.fromEnvironment(
  'SENTRY_ENVIRONMENT',
  defaultValue: bool.fromEnvironment('dart.vm.product')
      ? 'production'
      : 'development',
);

@visibleForTesting
String? testSentryDsn;

String get uniSentryDsn {
  final testDsn = testSentryDsn;
  if (testDsn != null) {
    return testDsn;
  }
  const override = String.fromEnvironment('SENTRY_DSN');
  const isRelease = bool.fromEnvironment('dart.vm.product');
  return override.isNotEmpty
      ? override
      : isRelease
      ? 'https://a2661645df1c4992b24161010c5e0ecb@o553498.ingest.sentry.io/5680848'
      : '';
}

/// An in-memory transport. Withdrawing consent closes its HTTP client before
/// the SDK can flush remaining events. Feedback uses a separate instance.
class SentryDelivery implements Transport {
  SentryDelivery(this.options, {http.Client? client, this.maySend})
    : _client = client ?? http.Client() {
    final dsn = Uri.parse(options.dsn!);
    final segments = dsn.pathSegments
        .where((segment) => segment.isNotEmpty)
        .toList();
    if (dsn.scheme != 'https' ||
        dsn.host.isEmpty ||
        dsn.userInfo.isEmpty ||
        segments.isEmpty ||
        dsn.hasQuery ||
        dsn.hasFragment) {
      throw const FormatException('Invalid Sentry DSN');
    }
    _endpoint = dsn.replace(
      userInfo: '',
      pathSegments: [
        ...segments.take(segments.length - 1),
        'api',
        segments.last,
        'envelope',
        '',
      ],
    );
    _auth = 'Sentry sentry_version=7, sentry_key=${dsn.userInfo}';
  }

  final SentryOptions options;
  final Future<bool> Function()? maySend;
  final http.Client _client;
  late final Uri _endpoint;
  late final String _auth;
  bool _closed = false;

  @override
  Future<SentryId?> send(SentryEnvelope envelope) async {
    if (maySend != null &&
        envelope.items.any(
          (item) => !const {
            'event',
            'trace_metric',
            'span',
          }.contains(item.header.type),
        )) {
      return const SentryId.empty();
    }
    final body = await envelope
        .envelopeStream(options)
        .expand((e) => e)
        .toList();
    return await _post(body) ? envelope.header.eventId : const SentryId.empty();
  }

  Future<void> sendSession(Map<String, Object> payload) async {
    final data = utf8.encode(jsonEncode(payload));
    final headers = jsonEncode({'type': 'session', 'length': data.length});
    await _post([...utf8.encode('{}\n$headers\n'), ...data]);
  }

  Future<bool> _post(List<int> body) async {
    try {
      if (_closed || !(await maySend?.call() ?? true) || _closed) {
        return false;
      }
      final request = http.Request('POST', _endpoint)
        ..followRedirects = false
        ..headers.addAll({
          'Content-Type': 'application/x-sentry-envelope',
          'X-Sentry-Auth': _auth,
        })
        ..bodyBytes = body;
      final response = await _client
          .send(request)
          .timeout(const Duration(seconds: 15));
      await response.stream.drain<void>().timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } on Exception catch (_) {
      return false;
    }
  }

  void close() {
    _closed = true;
    _client.close();
  }
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as image;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uni/controller/local_storage/data_export.dart';
import 'package:uni/controller/local_storage/database/cache_codec.dart';
import 'package:uni/controller/local_storage/local_data_lifetime.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/model/entities/profile.dart';
import 'package:uni/model/providers/riverpod/profile_provider.dart';
import 'package:uni/observability/feedback.dart';
import 'package:uni/observability/sentry_delivery.dart';
import 'package:uni/observability/telemetry.dart';
import 'package:uni/session/exception.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a previous analytics opt-in does not authorize telemetry', () async {
    SharedPreferences.setMockInitialValues({'usage_stats_toogle': true});
    PreferencesController.prefs = await SharedPreferences.getInstance();

    expect(PreferencesController.getUsageStatsToggle(), isFalse);
    await PreferencesController.setUsageStatsToggle(value: true);
    expect(await PreferencesController.reloadTelemetryConsent(), isTrue);
    await PreferencesController.setUsageStatsToggle(value: false);
    expect(await PreferencesController.reloadTelemetryConsent(), isFalse);
  });

  test('automatic reports keep fixed labels and rebuild suspect fields', () {
    const number = 'up209999999';
    const email = 'synthetic@example.test';
    final event = SentryEvent(
      message: SentryMessage('University returned $number and $email'),
      user: SentryUser(id: number, email: email),
      request: SentryRequest(
        url: 'https://university.example.test/$number',
        data: '<html>secret test value</html>',
      ),
      tags: {
        'operation': Operation.sigarraLogin.name,
        'outcome': Outcome.defect.name,
        'extra': number,
      },
      exceptions: [
        SentryException(
          type: email,
          value: number,
          stackTrace: SentryStackTrace(
            frames: [
              SentryStackFrame(
                fileName: 'package:uni/main.dart',
                lineNo: 7,
                function: email,
              ),
              SentryStackFrame(fileName: 'https://example.test/$number'),
            ],
          ),
        ),
      ],
    );

    final payload = jsonEncode(Telemetry.sanitizeEvent(event)!.toJson());
    expect(payload, contains('Sign in to SIGARRA'));
    expect(payload, contains('package:uni/main.dart'));
    for (final secret in [number, email, 'secret test value', 'extra']) {
      expect(payload, isNot(contains(secret)));
    }
    expect(
      Telemetry.sanitizeEvent(SentryEvent(message: SentryMessage(email))),
      isNull,
    );
    expect(
      Telemetry.classify(const SocketException('offline')),
      Outcome.offline,
    );
    expect(
      Telemetry.classify(
        const AuthenticationException(
          'bad password',
          AuthenticationExceptionType.wrongCredentials,
        ),
      ),
      Outcome.rejected,
    );
  });

  test(
    'withdrawal closes a transport while its consent check is pending',
    () async {
      final checked = Completer<void>();
      final result = Completer<bool>();
      final options = SentryOptions(
        dsn: 'https://public@ingest.example.test/2',
      );
      var requests = 0;
      final delivery = SentryDelivery(
        options,
        client: MockClient((_) async {
          requests++;
          return http.Response('{}', 200);
        }),
        maySend: () {
          checked.complete();
          return result.future;
        },
      );
      final event = SentryEvent(message: SentryMessage('Synthetic error'));
      final sending = delivery.send(
        SentryEnvelope.fromEvent(event, options.sdk),
      );

      await checked.future;
      delivery.close();
      result.complete(true);
      expect(await sending, const SentryId.empty());
      expect(requests, 0);
    },
  );

  test(
    'manual feedback requires an HTTP acceptance and uses one envelope',
    () async {
      final options = SentryOptions(
        dsn: 'https://public@ingest.example.test/2',
      );
      final event = SentryEvent(
        type: 'feedback',
        contexts: Contexts(
          feedback: SentryFeedback(message: 'Synthetic report'),
        ),
      );
      final envelope = SentryEnvelope.fromEvent(
        event,
        options.sdk,
        attachments: [
          SentryAttachment.fromUint8List(
            utf8.encode('Synthetic diagnostic'),
            'diagnostics.txt',
          ),
        ],
      );
      for (final status in [200, 429]) {
        final delivery = SentryDelivery(
          options,
          client: MockClient((request) async {
            expect(
              request.url,
              Uri.parse('https://ingest.example.test/api/2/envelope/'),
            );
            expect(request.body, contains('Synthetic diagnostic'));
            expect(request.body, contains('Synthetic report'));
            return http.Response('{}', status);
          }),
        );
        expect(
          await delivery.send(envelope),
          status == 200 ? event.eventId : const SentryId.empty(),
        );
        delivery.close();
      }
    },
  );

  test(
    'a fetch from before reset loses permission to persist its results',
    () async {
      final completeFetch = Completer<void>();
      final fetch = LocalDataLifetime.track(() async {
        expect(LocalDataLifetime.acceptsWrites, isTrue);
        await completeFetch.future;
        expect(LocalDataLifetime.acceptsWrites, isFalse);
      });
      await LocalDataLifetime.erase(() async {
        expect(LocalDataLifetime.acceptsWrites, isFalse);
      });
      completeFetch.complete();
      await fetch;
      expect(LocalDataLifetime.acceptsWrites, isTrue);
    },
  );

  test(
    'export excludes secret settings and does not load missing providers',
    () async {
      SharedPreferences.setMockInitialValues({
        'user_session': 'synthetic session secret',
        'old_api_token': 'synthetic API secret',
        'app_locale': 'pt',
      });
      PreferencesController.prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final export = DataExport.snapshot(container, []);
      expect(container.exists(profileProvider), isFalse);
      final json = jsonEncode(export);
      expect(json, isNot(contains('secret')));
      expect(json, contains('"app_locale":"pt"'));
      expect(json, contains('"profile":null'));
    },
  );

  test(
    'automatic SDK envelopes carry bounded outcomes, timings, spans and sessions',
    () async {
      SharedPreferences.setMockInitialValues({});
      PreferencesController.prefs = await SharedPreferences.getInstance();
      await PreferencesController.setUsageStatsToggle(value: true);
      PackageInfo.setMockInitialValues(
        appName: 'Uni',
        packageName: 'uni.test',
        version: '1',
        buildNumber: '2',
        buildSignature: '',
      );
      testSentryDsn = 'https://public@ingest.example.test/1';
      Telemetry.testTraceSampleRate = 1;
      addTearDown(() async {
        await Telemetry.setEnabled(false);
        Telemetry.testTraceSampleRate = null;
        testSentryDsn = null;
      });
      final bodies = <String>[];
      await http.runWithClient(
        () async {
          await Telemetry.setEnabled(true);
          await expectLater(
            Telemetry.measure(
              Operation.signIn,
              () => Telemetry.measure<void>(
                Operation.oidcExchange,
                () => Future<void>.error(
                  StateError('synthetic-private-university-reply'),
                ),
              ),
            ),
            throwsStateError,
          );
          await Future<void>.delayed(const Duration(milliseconds: 100));
          await Telemetry.finishBackground();
        },
        () => MockClient((request) async {
          bodies.add(utf8.decode(request.bodyBytes));
          return http.Response('{}', 200);
        }),
      );
      final received = bodies.join('\n');
      for (final item in ['event', 'span', 'trace_metric', 'session']) {
        expect(received, contains('"type":"$item"'));
      }
      for (final value in [
        'uni.operation.attempt',
        'uni.operation.duration',
        'signIn',
        'oidcExchange',
        'defect',
        'parent_span_id',
      ]) {
        expect(received, contains(value));
      }
      final items = <Map<String, dynamic>>[];
      final spans = <Map<String, dynamic>>[];
      for (final body in bodies) {
        final lines = body.split('\n');
        final header = jsonDecode(lines[1]) as Map<String, dynamic>;
        if (header['type'] == 'span' || header['type'] == 'trace_metric') {
          final batch = jsonDecode(lines[2]) as Map<String, dynamic>;
          (header['type'] == 'span' ? spans : items).addAll(
            (batch['items'] as List<dynamic>).cast<Map<String, dynamic>>(),
          );
        }
      }
      final root = spans.singleWhere((span) => span['name'] == 'signIn');
      expect(
        spans.singleWhere(
          (span) => span['name'] == 'oidcExchange',
        )['parent_span_id'],
        root['span_id'],
      );
      final attempts = items.where(
        (item) => item['name'] == 'uni.operation.attempt',
      );
      expect(attempts.length, 2);
      for (final item in attempts) {
        final fields = item['attributes'] as Map<String, dynamic>;
        expect(
          fields.keys,
          unorderedEquals(['operation', 'outcome', 'release', 'platform']),
        );
        expect(item['trace_id'], root['trace_id']);
      }
      expect(received, isNot(contains('synthetic-private-university-reply')));
    },
  );

  test(
    'feedback sends an image without hidden metadata or a contact email while sharing is off',
    () async {
      SharedPreferences.setMockInitialValues({});
      PreferencesController.prefs = await SharedPreferences.getInstance();
      expect(PreferencesController.getUsageStatsToggle(), isFalse);
      testSentryDsn = 'https://public@ingest.example.test/1';
      addTearDown(() => testSentryDsn = null);
      final raw = image.encodePng(
        image.Image(
          width: 8,
          height: 8,
          textData: {'Comment': 'synthetic-private-metadata'},
        ),
      );
      expect(latin1.decode(raw), contains('synthetic-private-metadata'));
      final clean = FeedbackSubmission.sanitizeImage(raw);
      final reference = SentryId.newId();
      var requests = 0;
      await http.runWithClient(
        () => FeedbackSubmission.send(
          reference: reference,
          message: 'Synthetic report',
          category: 'Other',
          images: [clean],
        ),
        () => MockClient((request) async {
          requests++;
          final payload = latin1.decode(request.bodyBytes);
          expect(payload, contains(reference.toString()));
          expect(payload, contains('image-1.jpg'));
          for (final field in [
            'synthetic-private-metadata',
            'contact_email',
            'diagnostics.txt',
          ]) {
            expect(payload, isNot(contains(field)));
          }
          return http.Response('{}', 200);
        }),
      );
      expect(requests, 1);
    },
  );

  test('the profile codec preserves the legacy stored fields', () {
    final original = Profile(
      name: 'Synthetic Student',
      email: 'synthetic@example.test',
      feesBalance: '20.00',
      printBalance: '4.00',
      feesLimit: DateTime.utc(2027),
      answeredPedagogicalSurveys: true,
    );
    final restored = decodeProfile(encodeProfile(original));
    expect(encodeProfile(restored), encodeProfile(original));
  });
}

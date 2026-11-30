import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uni/controller/local_storage/data_export.dart';
import 'package:uni/controller/local_storage/database/cache_codec.dart';
import 'package:uni/controller/local_storage/local_data_lifetime.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/model/entities/profile.dart';
import 'package:uni/model/providers/riverpod/profile_provider.dart';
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

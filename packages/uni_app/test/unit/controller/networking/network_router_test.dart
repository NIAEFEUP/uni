import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/controller/networking/network_router.dart';
import 'package:uni/session/flows/credentials/session.dart';

CredentialsSession _sessionWith(List<String> faculties) => CredentialsSession(
  username: 'up202000000',
  password: 'password',
  cookies: [],
  faculties: faculties,
);

void main() {
  group('NetworkRouter.getBaseUrlFromFaculty', () {
    group('single-faculty student', () {
      final session = _sessionWith(['feup']);

      test('returns the URL of the requested faculty', () {
        expect(
          NetworkRouter.getBaseUrlFromFaculty(session, 'feup'),
          'https://sigarra.up.pt/feup/pt/',
        );
      });
    });

    group('multi-faculty student', () {
      final session = _sessionWith(['feup', 'flup']);

      test('returns the first faculty when it is requested', () {
        expect(
          NetworkRouter.getBaseUrlFromFaculty(session, 'feup'),
          'https://sigarra.up.pt/feup/pt/',
        );
      });

      test('returns a faculty other than the first when it is requested', () {
        expect(
          NetworkRouter.getBaseUrlFromFaculty(session, 'flup'),
          'https://sigarra.up.pt/flup/pt/',
        );
      });
    });

    group('faculty not in the session', () {
      final session = _sessionWith(['feup']);

      test('trusts a known UP faculty (e.g. a free elective)', () {
        expect(
          NetworkRouter.getBaseUrlFromFaculty(session, 'fcup'),
          'https://sigarra.up.pt/fcup/pt/',
        );
      });
    });

    group('unknown faculty falls back to the main faculty', () {
      final session = _sessionWith(['flup', 'feup']);

      test('when the faculty is null', () {
        expect(
          NetworkRouter.getBaseUrlFromFaculty(session, null),
          'https://sigarra.up.pt/flup/pt/',
        );
      });

      test('when the faculty is the string "null"', () {
        expect(
          NetworkRouter.getBaseUrlFromFaculty(session, 'null'),
          'https://sigarra.up.pt/flup/pt/',
        );
      });

      test('when the faculty is not a UP faculty', () {
        expect(
          NetworkRouter.getBaseUrlFromFaculty(session, 'xpto'),
          'https://sigarra.up.pt/flup/pt/',
        );
      });

      test('when the faculty is an empty string', () {
        expect(
          NetworkRouter.getBaseUrlFromFaculty(session, ''),
          'https://sigarra.up.pt/flup/pt/',
        );
      });
    });

    group('languageSensitive', () {
      final session = _sessionWith(['feup', 'flup']);

      Future<void> setAppLocale(String locale) async {
        SharedPreferences.setMockInitialValues({'app_locale': locale});
        PreferencesController.prefs = await SharedPreferences.getInstance();
      }

      test('uses the app locale when true', () async {
        await setAppLocale('en');

        expect(
          NetworkRouter.getBaseUrlFromFaculty(
            session,
            'flup',
            languageSensitive: true,
          ),
          'https://sigarra.up.pt/flup/en/',
        );
      });

      test('uses the app locale in the fallback too', () async {
        await setAppLocale('en');

        expect(
          NetworkRouter.getBaseUrlFromFaculty(
            session,
            null,
            languageSensitive: true,
          ),
          'https://sigarra.up.pt/feup/en/',
        );
      });

      test('always uses "pt" when false', () async {
        await setAppLocale('en');

        expect(
          NetworkRouter.getBaseUrlFromFaculty(session, 'flup'),
          'https://sigarra.up.pt/flup/pt/',
        );
      });
    });
  });
}

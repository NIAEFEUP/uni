import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/controller/networking/network_router.dart';
import 'package:uni/session/flows/credentials/session.dart';
import 'package:uni/utils/constants.dart';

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
          NetworkRouter.getBaseUrlFromFaculty(session, Faculty.feup),
          'https://sigarra.up.pt/feup/pt/',
        );
      });
    });

    group('multi-faculty student', () {
      final session = _sessionWith(['feup', 'flup']);

      test('returns the first faculty when it is requested', () {
        expect(
          NetworkRouter.getBaseUrlFromFaculty(session, Faculty.feup),
          'https://sigarra.up.pt/feup/pt/',
        );
      });

      test('returns a faculty other than the first when it is requested', () {
        expect(
          NetworkRouter.getBaseUrlFromFaculty(session, Faculty.flup),
          'https://sigarra.up.pt/flup/pt/',
        );
      });
    });

    group('faculty not in the session', () {
      final session = _sessionWith(['feup']);

      test('returns the requested faculty (e.g. a free elective)', () {
        expect(
          NetworkRouter.getBaseUrlFromFaculty(session, Faculty.fcup),
          'https://sigarra.up.pt/fcup/pt/',
        );
      });
    });

    group('null faculty falls back to the main faculty', () {
      test('single-faculty student', () {
        expect(
          NetworkRouter.getBaseUrlFromFaculty(_sessionWith(['feup']), null),
          'https://sigarra.up.pt/feup/pt/',
        );
      });

      test('multi-faculty student uses the first faculty', () {
        expect(
          NetworkRouter.getBaseUrlFromFaculty(
            _sessionWith(['flup', 'feup']),
            null,
          ),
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
            Faculty.flup,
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
          NetworkRouter.getBaseUrlFromFaculty(session, Faculty.flup),
          'https://sigarra.up.pt/flup/pt/',
        );
      });
    });
  });
}

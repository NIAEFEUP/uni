import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/controller/networking/network_router.dart';
import 'package:uni/session/flows/credentials/session.dart';

/// Replaces SIGARRA in tests and records every request.
///
/// The given function returns the body for a URL, or null for a 404.
class FakeSigarra {
  FakeSigarra(FutureOr<String?> Function(Uri url) reply) {
    NetworkRouter.authenticationController = null;
    NetworkRouter.httpClient = MockClient((request) async {
      requests.add(request.url);
      final body = await reply(request.url);
      return http.Response(
        body ?? '',
        body == null ? 404 : 200,
        headers: {'content-type': 'text/html; charset=utf-8'},
      );
    });
  }

  final List<Uri> requests = [];

  /// The paths of the requests made to the given endpoint.
  List<String> pathsOf(String endpoint) => [
    for (final url in requests)
      if (url.path.endsWith(endpoint)) url.path,
  ];
}

/// The page that redirects to the faculty that owns the course unit.
const ownerPage = 'ucurr_geral.ficha_uc_view';

String redirectTo(String faculty) =>
    '<html><head><meta http-equiv="Refresh" content="0;'
    'url=http://sigarra.up.pt/$faculty/$ownerPage?pv_ocorrencia_id=1">'
    '</head></html>';

CredentialsSession sessionWith(List<String> faculties) => CredentialsSession(
  username: 'up202000000',
  password: 'password',
  cookies: [],
  faculties: faculties,
);

Future<void> setAppLocale(String locale) async {
  SharedPreferences.setMockInitialValues({'app_locale': locale});
  PreferencesController.prefs = await SharedPreferences.getInstance();
}

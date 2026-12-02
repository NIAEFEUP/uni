import 'package:http/http.dart' as http;
import 'package:openid_client/openid_client.dart';
import 'package:uni/controller/fetchers/academics/faculties_fetcher.dart';
import 'package:uni/observability/telemetry.dart';
import 'package:uni/session/exception.dart';
import 'package:uni/session/flows/base/request.dart';
import 'package:uni/session/flows/federated/client.dart';
import 'package:uni/session/flows/federated/session.dart';
import 'package:uni/sigarra/endpoints/oidc/oidc.dart';
import 'package:uni/sigarra/options.dart';

class FederatedSessionUserInfo {
  FederatedSessionUserInfo(UserInfo userInfo)
    : username = _extractUsername(userInfo),
      faculties = _extractFaculties(userInfo);

  final String username;
  final List<String> faculties;

  static String _extractUsername(UserInfo userInfo) {
    return userInfo.getTyped<String>('nmec')!;
  }

  static List<String> _extractFaculties(UserInfo userInfo) {
    final rawOus = userInfo.getTyped<List<dynamic>>('ous');

    final faculties = _tryExtractFacultiesFromOus(rawOus);

    if (faculties.isNotEmpty) {
      return faculties;
    }

    final email = userInfo.getTyped<String>('email');

    if (email != null) {
      final emailFaculties = _extractFacultiesFromEmail(email);
      if (emailFaculties.isNotEmpty) {
        return emailFaculties;
      }
    }

    return [];
  }

  static List<String> _tryExtractFacultiesFromOus(List<dynamic>? rawOus) {
    if (rawOus == null || rawOus.isEmpty) {
      return [];
    }

    if (rawOus.every((item) => item is String)) {
      return rawOus
          .cast<String>()
          .map((element) => element.toLowerCase())
          .toList();
    }

    return [];
  }

  static List<String> _extractFacultiesFromEmail(String email) {
    final domain = email.split('@').last.toLowerCase();

    final eduPattern = RegExp(r'^edu\.([a-z]+)\.up\.pt$');
    final eduMatch = eduPattern.firstMatch(domain);
    if (eduMatch != null) {
      return [eduMatch.group(1)!];
    }

    return [];
  }
}

class FederatedSessionRequest extends SessionRequest {
  FederatedSessionRequest({required this.credential});

  final Credential credential;

  @override
  Future<FederatedSession> perform([http.Client? httpClient]) async {
    httpClient ??= FederatedDefaultClient();

    final authorizedClient = credential.createHttpClient(httpClient);

    final oidc = SigarraOidc();
    final response = await Telemetry.measure(
      Operation.oidcExchange,
      () => oidc
          .token(options: SigarraRequestOptions(client: authorizedClient))
          .call(),
      classifyResult: (response) =>
          response.success ? Outcome.success : Outcome.upstream,
    );

    if (!response.success) {
      throw const AuthenticationException(
        'Failed to get OIDC token',
        AuthenticationExceptionType.other,
        SigarraExchangeFailure(),
      );
    }

    final userInfo = FederatedSessionUserInfo(await credential.getUserInfo());
    final successfulResponse = response.asSuccessful();

    final tempSession = FederatedSession(
      username: userInfo.username,
      faculties: userInfo.faculties,
      cookies: successfulResponse.cookies,
      credential: credential,
    );

    final faculties = await getStudentFaculties(tempSession, httpClient);

    return FederatedSession(
      username: userInfo.username,
      faculties: faculties,
      cookies: successfulResponse.cookies,
      credential: credential,
    );
  }
}

import 'package:html/dom.dart' as html;
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;
import 'package:uni/http/utils.dart';
import 'package:uni/observability/telemetry.dart';
import 'package:uni/sigarra/endpoint.dart';
import 'package:uni/sigarra/endpoints/html/authentication/login/response.dart';
import 'package:uni/sigarra/options.dart';

class Login extends Endpoint<LoginResponse> {
  const Login({required this.username, required this.password, this.options});

  final String username;
  final String password;
  final FacultyRequestOptions? options;

  @override
  Future<LoginResponse> call() => Telemetry.measure(
    Operation.sigarraLogin,
    _call,
    classifyResult: (response) => switch (response) {
      LoginSuccessfulResponse() => Outcome.success,
      LoginFailedResponse(reason: LoginFailureReason.serverError) =>
        Outcome.upstream,
      LoginFailedResponse(reason: LoginFailureReason.unknown) => Outcome.defect,
      _ => Outcome.rejected,
    },
  );

  Future<LoginResponse> _call() async {
    final options = this.options ?? FacultyRequestOptions();

    final loginUrl = options.baseUrl.resolve('vld_validacao.validacao');

    final response = await options.client.post(
      loginUrl,
      body: {'p_user': username, 'p_pass': password},
    );

    return _parse(response);
  }

  Future<LoginResponse> _parse(http.Response response) async {
    if (response.statusCode != 200) {
      if (response.statusCode >= 500) {
        Telemetry.report(
          Operation.sigarraLogin,
          StateError('SIGARRA returned a server error'),
          StackTrace.current,
          outcome: Outcome.upstream,
        );
      }
      return const LoginFailedResponse(reason: LoginFailureReason.serverError);
    }

    final document = html_parser.parse(response.body);

    if (_isSucessfulResponse(document)) {
      return LoginSuccessfulResponse(cookies: extractCookies(response));
    }

    final failureReason = _parseFailureReason(document);
    return LoginFailedResponse(reason: failureReason);
  }

  bool _isSucessfulResponse(html.Document document) {
    final httpEquivTags =
        document.head
            ?.querySelectorAll('meta[http-equiv]')
            .map((el) => el.attributes['http-equiv']?.toLowerCase()) ??
        [];

    return httpEquivTags.contains('refresh');
  }

  LoginFailureReason _parseFailureReason(html.Document document) {
    final alert = document.body?.querySelector('p.aviso-invalidado')?.text;
    final error = document.body?.querySelector('p.erro-nota')?.text;
    final reason = alert != null
        ? _parseFailureReasonFromInvalidatedWarning(alert)
        : _parseFailureReasonFromErrorNote(error);
    if (reason == LoginFailureReason.unknown) {
      Telemetry.report(
        Operation.sigarraLogin,
        const FormatException('Unrecognized login page'),
        StackTrace.current,
      );
    }
    return reason;
  }

  LoginFailureReason _parseFailureReasonFromInvalidatedWarning(String warning) {
    if (warning.contains('expirad')) {
      return LoginFailureReason.expiredCredentials;
    }

    return switch (warning) {
      'O conjunto utilizador/senha não é válido.' =>
        LoginFailureReason.wrongCredentials,
      'A sua conta encontra-se bloqueada.' => LoginFailureReason.blockedAccount,
      _ => LoginFailureReason.unknown,
    };
  }

  LoginFailureReason _parseFailureReasonFromErrorNote(String? error) {
    if (error?.startsWith('Já se encontra autenticado com o utilizador') ??
        false) {
      return LoginFailureReason.alreadyLoggedIn;
    }

    return LoginFailureReason.unknown;
  }
}

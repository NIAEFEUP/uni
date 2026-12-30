import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uni/controller/fetchers/academics/faculties_fetcher.dart';
import 'package:uni/session/authentication_controller.dart';
import 'package:uni/session/flows/credentials/request.dart';
import 'package:uni/session/flows/credentials/session.dart';
import 'package:uni/sigarra/endpoints/oidc/token/token.dart';
import 'package:uni/sigarra/exception.dart';
import 'package:uni/sigarra/options.dart';

void main() {
  http.Client clientReturning(int statusCode) => MockClient(
    (_) async => http.Response(
      '<html><head><title>Sistema em Manutencao</title></head></html>',
      statusCode,
    ),
  );

  final throwsMaintenance = throwsA(isA<SigarraMaintenanceException>());

  group('When SIGARRA is under maintenance', () {
    test('fetching the faculties throws a maintenance exception', () {
      final session = CredentialsSession(
        username: '201906166',
        password: 'password',
        cookies: [],
        faculties: ['feup'],
      );

      expect(
        getStudentFaculties(session, clientReturning(503)),
        throwsMaintenance,
      );
    });

    test('requesting the OIDC token throws a maintenance exception', () {
      final token = Token(
        options: SigarraRequestOptions(client: clientReturning(503)),
      );

      expect(token.call(), throwsMaintenance);
    });

    test('logging in with credentials throws a maintenance exception', () {
      final request = CredentialsSessionRequest(
        username: 'up201906166',
        password: 'password',
      );

      expect(request.perform(clientReturning(503)), throwsMaintenance);
    });

    test('refreshing the session does not log the user out', () async {
      final session = CredentialsSession(
        username: '201906166',
        password: 'password',
        cookies: [],
        faculties: ['feup'],
      );
      final controller = AuthenticationController(session);

      await http.runWithClient(
        controller.invalidate,
        () => clientReturning(503),
      );

      final snapshot = await controller.snapshot;
      expect(snapshot.session, session);
    });
  });

  test('other token failures are not reported as maintenance', () async {
    final token = Token(
      options: SigarraRequestOptions(client: clientReturning(500)),
    );

    final response = await token.call();

    expect(response.success, isFalse);
  });
}

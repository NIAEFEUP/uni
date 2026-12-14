import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uni/controller/fetchers/campus/niddle_services_fetcher.dart';

http.Response _page(List<Map<String, dynamic>> data, {bool hasNext = false}) {
  return http.Response.bytes(
    utf8.encode(
      jsonEncode({
        'data': data,
        'meta': {'hasNextPage': hasNext},
      }),
    ),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  const baseUrl = 'https://niddle.test/api';

  test('gets the services of a faculty by its acronym', () async {
    final requests = <Uri>[];
    final client = MockClient((request) async {
      requests.add(request.url);
      switch (request.url.path) {
        case '/api/faculties':
          return _page([
            {'id': 'fcup-id', 'name': 'Ciências', 'acronym': 'FCUP'},
            {'id': 'feup-id', 'name': 'Engenharia', 'acronym': 'FEUP'},
          ]);
        case '/api/services':
          return _page([
            {
              'name': 'Biblioteca',
              'schedule': [
                {
                  'dayOfWeek': 'Monday',
                  'startTime': '08:30:00',
                  'endTime': '19:30:00',
                },
              ],
            },
          ]);
      }
      return http.Response('Not found', 404);
    });

    final services = await NiddleServicesFetcher(
      client: client,
      baseUrl: baseUrl,
    ).getServices(facultyAcronym: 'feup');

    expect(services, hasLength(1));
    expect(services.first.name, 'Biblioteca');
    expect(services.first.openingHoursOn(DateTime.monday), ['8:30h - 19:30h']);

    final servicesRequest = requests.last;
    expect(servicesRequest.path, '/api/services');
    expect(servicesRequest.queryParameters['facultyId'], 'feup-id');
    expect(servicesRequest.queryParameters.containsKey('courseId'), isFalse);
  });

  test('passes the course filter and follows pagination', () async {
    final servicesPages = <String>[];
    final client = MockClient((request) async {
      if (request.url.path == '/api/faculties') {
        return _page([
          {'id': 'feup-id', 'acronym': 'FEUP'},
        ]);
      }
      final page = request.url.queryParameters['page']!;
      servicesPages.add(page);
      expect(request.url.queryParameters['courseId'], 'leic-id');
      return page == '1'
          ? _page([
              {'name': 'A'},
            ], hasNext: true)
          : _page([
              {'name': 'B'},
            ]);
    });

    final services = await NiddleServicesFetcher(
      client: client,
      baseUrl: baseUrl,
    ).getServices(facultyAcronym: 'FEUP', courseId: 'leic-id');

    expect(servicesPages, ['1', '2']);
    expect(services.map((s) => s.name), ['A', 'B']);
  });

  test('returns no services when NIddle does not know the faculty', () async {
    final client = MockClient((request) async => _page([]));

    final services = await NiddleServicesFetcher(
      client: client,
      baseUrl: baseUrl,
    ).getServices(facultyAcronym: 'FEUP');

    expect(services, isEmpty);
  });

  test('throws when NIddle is down', () {
    final client = MockClient((request) async => http.Response('', 503));

    expect(
      NiddleServicesFetcher(
        client: client,
        baseUrl: baseUrl,
      ).getServices(facultyAcronym: 'FEUP'),
      throwsException,
    );
  });
}

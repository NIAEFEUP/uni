import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uni/controller/fetchers/academics/exam_fetcher.dart';
import 'package:uni/controller/networking/network_router.dart';

import '../../exam_test_helpers.dart';

void main() {
  final session = testSession(['feup', 'fcup']);
  late List<Uri> requests;

  /// Answers every request with [respond], and records its URL.
  void mockSigarra(http.Response Function(Uri url) respond) {
    requests = [];
    NetworkRouter.httpClient = MockClient((request) async {
      requests.add(request.url);
      return respond(request.url);
    });
  }

  /// FEUP has one exam on each page, and [fcup] answers for FCUP.
  void mockFeupExams({required http.Response Function() fcup}) {
    mockSigarra((url) {
      if (url.path.startsWith('/fcup/')) {
        return fcup();
      }
      final occurrId = url.path.endsWith('_previsto') ? 102 : 101;
      return htmlResponse(examsPage([examRow(occurrId: occurrId)]));
    });
  }

  tearDown(() => NetworkRouter.httpClient = null);

  test('asks each faculty for both pages', () async {
    mockSigarra((_) => htmlResponse(noExamsPage));

    await ExamFetcher().fetchExams(session);

    expect(
      requests.map((url) => url.path),
      unorderedEquals([
        '/feup/pt/exa_geral.mapa_de_exames',
        '/feup/pt/exa_geral.mapa_de_exames_previsto',
        '/fcup/pt/exa_geral.mapa_de_exames',
        '/fcup/pt/exa_geral.mapa_de_exames_previsto',
      ]),
    );
  });

  test('sends only the digits of the student number', () async {
    mockSigarra((_) => htmlResponse(noExamsPage));

    await ExamFetcher().fetchExams(session);

    expect(requests.map((url) => url.queryParameters['pv_estud_num']).toSet(), {
      '202000000',
    });
  });

  test('joins the exams of both pages', () async {
    mockFeupExams(fcup: () => htmlResponse(noExamsPage));

    final result = await ExamFetcher().fetchExams(session);

    expect(result.exams.map((e) => e.occurrId).toSet(), {'101', '102'});
    expect(result.complete, isTrue);
  });

  test('returns nothing when there are no exams', () async {
    mockSigarra((_) => htmlResponse(noExamsPage));

    final result = await ExamFetcher().fetchExams(session);

    expect(result.exams, isEmpty);
    expect(result.complete, isTrue);
  });

  final failures = <String, http.Response Function()>{
    'keeps the other pages when one fails': () => http.Response('', 500),
    'treats a timeout as a failure': () => throw TimeoutException('slow'),
    'treats a login page as a failure': () => htmlResponse(loginPage),
  };

  for (final MapEntry(key: name, value: fcup) in failures.entries) {
    test(name, () async {
      mockFeupExams(fcup: fcup);

      final result = await ExamFetcher().fetchExams(session);

      expect(result.exams.map((e) => e.occurrId).toSet(), {'101', '102'});
      expect(result.complete, isFalse);
    });
  }

  test('throws when every page fails', () async {
    mockSigarra((_) => http.Response('', 500));

    await expectLater(ExamFetcher().fetchExams(session), throwsException);
  });

  test('finds the acronym in the faculty that has the course unit', () async {
    mockSigarra(
      (url) => htmlResponse(
        url.path.startsWith('/fcup/') ? courseUnitPage('BD') : '<h1></h1>',
      ),
    );

    final acronyms = await ExamFetcher().fetchAcronyms({'101'}, session);

    expect(acronyms, {'101': 'BD'});
    expect(requests.map((url) => url.path), [
      '/feup/pt/ucurr_geral.ficha_uc_view',
      '/fcup/pt/ucurr_geral.ficha_uc_view',
    ]);
  });

  test('leaves out the acronyms that could not be read', () async {
    mockSigarra(
      (url) => url.queryParameters['pv_ocorrencia_id'] == '101'
          ? htmlResponse(courseUnitPage('BD'))
          : http.Response('', 500),
    );

    final acronyms = await ExamFetcher().fetchAcronyms({'101', '102'}, session);

    expect(acronyms, {'101': 'BD'});
  });
}

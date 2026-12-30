import 'package:logger/logger.dart';
import 'package:uni/controller/networking/network_router.dart';
import 'package:uni/controller/parsers/parser_exams.dart';
import 'package:uni/model/entities/exam.dart';
import 'package:uni/session/flows/base/session.dart';
import 'package:uni/utils/student_number_getter.dart';

/// `complete` is false when at least one page could not be read.
typedef FetchedExams = ({List<Exam> exams, bool complete});

class ExamFetcher {
  /// The exams the student is enrolled in, and the ones they can still take.
  static const _endpoints = [
    'exa_geral.mapa_de_exames',
    'exa_geral.mapa_de_exames_previsto',
  ];

  /// Fetches the student's exams from all of their faculties.
  ///
  /// The same exam may appear more than once. Throws if no page could be read.
  Future<FetchedExams> fetchExams(Session session) async {
    final pages = await Future.wait([
      for (final baseUrl in NetworkRouter.getBaseUrlsFromSession(session))
        for (final endpoint in _endpoints)
          _fetchPage('$baseUrl$endpoint', session),
    ]);

    final readPages = pages.nonNulls.toList();
    if (readPages.isEmpty) {
      throw Exception('No student exams page could be read');
    }

    return (
      exams: readPages.expand((exams) => exams).toList(),
      complete: readPages.length == pages.length,
    );
  }

  /// Fetches the acronyms of the course units with the given [occurrIds].
  ///
  /// The ones that could not be read are left out.
  Future<Map<String, String>> fetchAcronyms(
    Set<String> occurrIds,
    Session session,
  ) async {
    final acronyms = await Future.wait(
      occurrIds.map((occurrId) => _fetchAcronym(occurrId, session)),
    );

    return {
      for (final (index, occurrId) in occurrIds.indexed)
        occurrId: ?acronyms[index],
    };
  }

  Future<String?> _fetchAcronym(String occurrId, Session session) async {
    // Only the faculty of the course unit shows its page.
    for (final baseUrl in NetworkRouter.getBaseUrlsFromSession(session)) {
      try {
        final response = await NetworkRouter.getWithCookies(
          '${baseUrl}ucurr_geral.ficha_uc_view',
          {'pv_ocorrencia_id': occurrId},
          session,
        );

        final acronym = parseCourseUnitAcronym(response.body);
        if (acronym != null) {
          return acronym;
        }
      } catch (err, st) {
        Logger().w(
          'Failed to fetch the acronym of $occurrId',
          error: err,
          stackTrace: st,
        );
      }
    }

    return null;
  }

  /// Returns null on failure, so that one page does not affect the others.
  Future<List<Exam>?> _fetchPage(String url, Session session) async {
    try {
      final response = await NetworkRouter.getWithCookies(url, {
        'pv_estud_num': getStudentNumber(session).toString(),
      }, session);

      if (response.statusCode != 200) {
        throw Exception('Unexpected status code ${response.statusCode}');
      }

      return parseStudentExams(response.body);
    } catch (err, st) {
      Logger().w('Failed to fetch exams from $url', error: err, stackTrace: st);
      return null;
    }
  }
}

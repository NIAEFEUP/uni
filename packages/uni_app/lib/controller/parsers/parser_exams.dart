import 'package:html/dom.dart' show Element;
import 'package:html/parser.dart' show parse;
import 'package:uni/model/entities/exam.dart';

/// Parses information about the user's exams.
class ParserExams {
  /// Returns the abbreviature of the exam season.
  ///
  /// If an abbreviature doesn't exist, a '?' is returned.
  String getExamSeasonAbbr(String seasonStr) {
    for (final type in Exam.types.keys) {
      if (seasonStr.contains(type)) {
        return Exam.types[type]!;
      }
    }
    return '?';
  }
}

/// Reads the acronym from the page of a course unit, or null if it has none.
String? parseCourseUnitAcronym(String body) {
  final acronym = parse(body)
      .querySelectorAll('td.formulario-legenda')
      .where((label) => label.text.trim() == 'Sigla:')
      .firstOrNull
      ?.nextElementSibling
      ?.text
      .trim();

  return acronym == null || acronym.isEmpty ? null : acronym;
}

/// Reads the exams from one of SIGARRA's student exam pages
/// (`mapa_de_exames` or `mapa_de_exames_previsto`).
///
/// Throws a [FormatException] if the page is not recognised, so that a login
/// or error page is never mistaken for a student without exams.
List<Exam> parseStudentExams(String body) {
  final table = parse(body).querySelector('table.dadossz');

  if (table == null) {
    if (body.contains('foi encontrado qualquer registo')) {
      return [];
    }
    throw const FormatException('Unknown student exams page');
  }

  return table
      .querySelectorAll('tr')
      .map((row) => row.querySelectorAll('td'))
      .where((cells) => cells.isNotEmpty)
      .map(_parseStudentExam)
      .toList();
}

Exam _parseStudentExam(List<Element> cells) {
  if (cells.length < 8) {
    throw const FormatException('Exam row with missing cells');
  }

  // The cell also has a "(P)" after the link, which is not part of the name.
  final link = cells[2].querySelector('a');
  final occurrId = Uri.parse(
    link?.attributes['href'] ?? '',
  ).queryParameters['pv_ocorrencia_id'];
  if (link == null || occurrId == null) {
    throw const FormatException('Exam row without a course unit');
  }

  final name = link.text.trim();
  final type = ParserExams().getExamSeasonAbbr(cells[1].text);
  final date = cells[4].text.trim();
  final start = _parseDateTime(date, cells[5].text.trim());
  final finish = _parseDateTime(date, cells[6].text.trim());
  final rooms = cells[7].text
      .split(',')
      .map((room) => room.trim())
      .where((room) => room.isNotEmpty)
      .toList();

  return Exam(
    '${occurrId}_${type}_${start.toIso8601String()}',
    start,
    finish,
    // The page has no acronym, so the name takes its place until it is known.
    name,
    name,
    rooms,
    type,
    occurrId,
  );
}

/// SIGARRA leaves the time empty until it is decided.
DateTime _parseDateTime(String date, String time) =>
    DateTime.parse('$date ${time.isEmpty ? '00:00' : time}');

import 'dart:async';

  import 'package:html/dom.dart' show Element;
import 'package:html/parser.dart' show parse;
import 'package:http/http.dart' as http;
import 'package:uni/model/entities/course_units/course_unit.dart';
import 'package:uni/model/entities/exam.dart';

/// Parses information about the user's exams.
class ParserExams {
  static final _timeRangeRegex = RegExp(r'(\d{2}:\d{2})-(\d{2}:\d{2})');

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

  /// Extracts a list of exams from an HTTP [response].
  Future<Set<Exam>> parseExams(http.Response response, CourseUnit uc) async {
    final document = parse(response.body);

    final parsedExams = <Exam>[];
    final dates = <String>[];
    final examTypes = <String>[];
    var rooms = <String>[];
    var id = '0';
    var days = 0;
    var tableNum = 0;
    document.querySelectorAll('h3').forEach((examType) {
      if (examType.nextElementSibling!.toString() == '<html table>') {
        examTypes.add(getExamSeasonAbbr(examType.text));
      }
    });

    final tdElements = document.querySelectorAll(
      'div > table > tbody > tr > td',
    );

    for (final element in tdElements) {
      final tables = element.querySelectorAll('table:not(.mapa)');
      for (final table in tables) {
        final dateSpans = table.querySelectorAll('span.exame-data');
        for (final date in dateSpans) {
          dates.add(date.text);
        }
        final examTds = table.querySelectorAll('td.l.k');
        for (final exams in examTds) {
          if (exams.querySelector('td.exame') != null) {
            final examsDays = exams.querySelectorAll('td.exame');
            for (final examsDay in examsDays) {
              if (examsDay.querySelector('a') != null) {
                final href = examsDay.querySelector('a')!.attributes['href']!;
                id = Uri.parse(href).queryParameters['p_exa_id']!;
              }
              if (examsDay.querySelector('span.exame-sala') != null) {
                rooms = examsDay
                    .querySelector('span.exame-sala')!
                    .text
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();
              }
              final DateTime begin;
              final DateTime end;
              if (!examsDay.text.endsWith('-')) {
                final match = _timeRangeRegex.allMatches(examsDay.text).first;
                begin = DateTime.parse('${dates[days]} ${match.group(1)!}');
                end = DateTime.parse('${dates[days]} ${match.group(2)!}');
              } else {
                begin = DateTime.parse('${dates[days]} 00:00');
                end = DateTime.parse('${dates[days]} 00:00');
              }
              parsedExams.add(
                Exam(
                  id,
                  begin,
                  end,
                  uc.abbreviation,
                  uc.name,
                  List.from(rooms),
                  examTypes[tableNum],
                  uc.occurrId.toString(),
                ),
              );
            }
          }
          days++;
        }
      }
      tableNum++;
    }

    return parsedExams.toSet();
  }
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

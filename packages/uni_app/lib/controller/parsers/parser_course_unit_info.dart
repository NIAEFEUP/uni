import 'dart:convert';

import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart';
import 'package:http/http.dart' as http;
import 'package:uni/controller/fetchers/academics/course_units/course_units_info_fetcher.dart';
import 'package:uni/model/entities/course_units/course_unit_class.dart';
import 'package:uni/model/entities/course_units/course_unit_directory.dart';
import 'package:uni/model/entities/course_units/course_unit_file.dart';
import 'package:uni/model/entities/course_units/course_unit_sheet.dart';
import 'package:uni/model/entities/course_units/course_unit_statistics.dart';
import 'package:uni/model/entities/course_units/sheet.dart';
import 'package:uni/session/flows/base/session.dart';
import 'package:uni/utils/constants.dart';

/// Returns the faculty that owns the course unit, read from the redirect page
/// SIGARRA sends when we ask a faculty that doesn't own it.
///
/// Returns null if there is no redirect or if the faculty is unknown.
Faculty? parseOwnerFaculty(http.Response response) {
  // The redirect is an HTML meta refresh with status 200, not an HTTP redirect.
  final match = RegExp(
    r'url=https?://sigarra\.up\.pt/([a-z]+)/',
  ).firstMatch(response.body);

  return Faculty.values.asNameMap()[match?.group(1)];
}

Future<List<CourseUnitFileDirectory>> parseFiles(
  http.Response response,
  Session session,
  int occurId,
) async {
  final json = jsonDecode(response.body) as List<dynamic>;
  final dirs = <CourseUnitFileDirectory>[];
  if (json.isEmpty) {
    return [];
  }

  for (var item in json) {
    item = item as Map<String, dynamic>;
    final files = <CourseUnitFile>[];
    final downloadUrl = await CourseUnitsInfoFetcher().getDownloadLink(
      session,
      occurId,
    );
    for (final file in item['ficheiros'] as List<dynamic>) {
      if (file is Map<String, dynamic>) {
        final fileName = file['nome'];
        final fileDate = file['data_actualizacao'];
        final fileCode = file['codigo'].toString();
        final filenameStr = file['filename']?.toString() ?? '';
        final dotIndex = filenameStr.lastIndexOf('.');
        final format = dotIndex >= 0 ? filenameStr.substring(dotIndex) : '';

        final courseUnitFile = CourseUnitFile(
          '${fileName}_$fileDate$format',
          downloadUrl,
          fileCode,
        );
        files.add(courseUnitFile);
      }
    }
    dirs.add(CourseUnitFileDirectory(item['nome'].toString(), files));
  }
  return dirs;
}

Future<Sheet> parseSheet(http.Response response) async {
  final json = jsonDecode(response.body) as Map<String, dynamic>;

  final professors = getCourseUnitProfessors(
    (json['ds'] as List)
        .map((element) => element as Map<String, dynamic>)
        .toList(),
  );

  final regents = (json['responsabilidades'] as List).map((element) {
    return Professor.fromJson(element as Map<String, dynamic>, isRegent: true);
  }).toList();

  for (final regent in regents) {
    professors
            .firstWhere(
              (professor) => professor.code == regent.code,
              orElse: () {
                regent.isRegent = true;
                professors.add(regent);
                return regent;
              },
            )
            .isRegent =
        true;
  }

  final books = (json['bibliografia'] as List? ?? [])
      .map((element) => element as Map<String, dynamic>)
      .map<Book>((element) {
        return Book(
          title: element['titulo'].toString(),
          isbn: element['isbn'].toString(),
        );
      })
      .toList();

  return Sheet(
    professors: professors,
    content: json['conteudo'].toString(),
    evaluation: json['for_avaliacao'].toString(),
    frequency: json['cond_frequencia'].toString(),
    books: books,
  );
}

List<Professor> getCourseUnitProfessors(List<Map<String, dynamic>> ds) {
  final professors = <Professor>[];
  for (final map in ds) {
    for (final docente in map['docentes'] as List<dynamic>) {
      final professor = Professor.fromJson(
        docente as Map<String, dynamic>,
        classes: [map['tipo'].toString()],
      );

      if (professors.contains(professor)) {
        final existingProfessor =
            professors[professors.indexWhere(
              (element) => element == professor,
            )];

        existingProfessor.classes.add(map['tipo'].toString());
      } else {
        professors.add(professor);
      }
    }
  }
  return professors;
}

Future<CourseUnitSheet> parseCourseUnitSheet(http.Response response) async {
  final document = parse(response.body);
  final titles = document.querySelectorAll('#conteudoinner h3');
  final sections = <String, String>{};

  for (final title in titles) {
    if (title.text.trim().isEmpty) {
      continue;
    }

    try {
      sections[title.text.trim()] = _htmlAfterElement(
        response.body,
        title.outerHtml,
      );
    } catch (_) {
      continue;
    }
  }

  return CourseUnitSheet(sections);
}

List<CourseUnitClass> parseCourseUnitClasses(
  http.Response response,
  String baseUrl,
) {
  final classes = <CourseUnitClass>[];
  final document = parse(response.body);
  final titles = document.querySelectorAll('#conteudoinner h3').sublist(1);

  for (final title in titles) {
    final table = title.nextElementSibling;
    final className = title.innerHtml.substring(
      title.innerHtml.indexOf(' ') + 1,
      title.innerHtml.indexOf('&'),
    );

    final rows = table?.querySelectorAll('tr');
    if (rows == null || rows.length < 2) {
      continue;
    }

    final studentRows = rows.sublist(1);
    final students = <CourseUnitStudent>[];

    for (final row in studentRows) {
      final columns = row.querySelectorAll('td.k.t');
      final studentName = columns[0].children[0].innerHtml;
      final studentNumber = int.tryParse(columns[1].innerHtml.trim()) ?? 0;
      final studentMail =
          _extractStudentEmail(columns[2]) ?? studentNumber.toString();

      final studentPhoto = Uri.parse(
        '${baseUrl}fotografias_service.foto?pct_cod=$studentNumber',
      );
      final studentProfile = Uri.parse(
        '${baseUrl}fest_geral.cursos_list?pv_num_unico=$studentNumber',
      );
      students.add(
        CourseUnitStudent(
          studentName,
          studentNumber,
          studentMail,
          studentPhoto,
          studentProfile,
        ),
      );
    }

    classes.add(CourseUnitClass(className, students));
  }

  return classes;
}

String _htmlAfterElement(String body, String elementOuterHtml) {
  final index = body.indexOf(elementOuterHtml) + elementOuterHtml.length;
  return body.substring(index, body.indexOf('<h3>', index));
}

String shortName(String name) {
  final splitName = name.split(' ');
  return '${splitName.first} ${splitName.last}';
}

Map<String, int> parseOccurences(http.Response response) {
  final data = jsonDecode(response.body) as List<dynamic>;
  final result = <String, int>{};
  for (var occur in data) {
    occur = occur as Map<String, dynamic>;
    final year = occur['ano_letivo'] as int;
    final id = occur['id'] as int;
    final key = '$year/${year + 1}';
    result[key] = id;
  }
  return result;
}

CourseUnitStatistics parseCourseUnitStatistics(http.Response response) {
  final document = parse(response.body);

  final title = document.querySelector('h2');
  final titleParts = title?.text.split(' - ') ?? [];
  final schoolYear = titleParts.length >= 3 ? titleParts[2].trim() : '';

  // The page contains a hidden table used to render the chart and a visible
  // one with the actual statistics. Instead of relying on ordering, find the
  // visible table whose data row contains cells with the "k n" classes. If
  // none exists (e.g. no data for the requested year), return empty values.
  final tables = document
      .querySelectorAll('table.dados')
      .where(
        (element) =>
            !(element.attributes['style']?.contains('display:none') ?? false),
      )
      .where((element) => element.querySelectorAll('td.k.n').length >= 3)
      .toList();

  if (tables.isEmpty) {
    return CourseUnitStatistics(
      schoolYear: schoolYear,
      enrolled: 0,
      approved: 0,
      failed: 0,
      notEvaluated: 0,
    );
  }

  final cells = tables.first.querySelectorAll('td.k.n');

  final enrolled = _parseStatNumber(cells[0].text);
  final evaluated = _parseStatNumber(cells[1].text);
  final approved = _parseStatNumber(cells[2].text);

  return CourseUnitStatistics(
    schoolYear: schoolYear,
    enrolled: enrolled,
    approved: approved,
    failed: evaluated - approved,
    notEvaluated: enrolled - evaluated,
  );
}

int _parseStatNumber(String text) {
  return int.parse(text.replaceAll(RegExp(r'\s'), ''));
}

String? _decodeCloudflareEmail(String encodedHex) {
  try {
    final key = int.parse(encodedHex.substring(0, 2), radix: 16);
    final buffer = StringBuffer();
    for (var i = 2; i < encodedHex.length; i += 2) {
      final charCode =
          int.parse(encodedHex.substring(i, i + 2), radix: 16) ^ key;
      buffer.writeCharCode(charCode);
    }
    final decoded = buffer.toString();
    return decoded.contains('@') ? decoded : null;
  } catch (_) {
    return null;
  }
}

String? _extractStudentEmail(dom.Element cell) {
  final cfEl = cell.querySelector('[data-cfemail]');
  final cfEncoded = cfEl?.attributes['data-cfemail'];
  if (cfEncoded != null) {
    final decoded = _decodeCloudflareEmail(cfEncoded);
    if (decoded != null) {
      return decoded;
    }
  }

  final text = cell.text.trim();
  if (text.contains('@')) {
    return text;
  }

  return null;
}

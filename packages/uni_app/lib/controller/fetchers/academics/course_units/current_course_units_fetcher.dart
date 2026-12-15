import 'dart:convert';
import 'package:uni/controller/fetchers/core/session_dependent_fetcher.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/controller/networking/network_router.dart';
import 'package:uni/model/entities/course_units/course_unit.dart';
import 'package:uni/session/flows/base/session.dart';

class CurrentCourseUnitsFetcher implements SessionDependentFetcher {
  @override
  List<String> getEndpoints(Session session) {
    // all faculties list user course units on all faculties
    final url =
        '${NetworkRouter.getBaseUrlsFromSession(session, languageSensitive: true)[0]}'
        'mob_fest_geral.ucurr_inscricoes_corrente';
    return [url];
  }

  Future<List<CourseUnit>> getCurrentCourseUnits(Session session) async {
    final url = getEndpoints(session)[0];
    final response = await NetworkRouter.getWithCookies(url, {
      'pv_codigo': session.username,
    }, session);

    if (response.statusCode != 200) {
      return <CourseUnit>[];
    }

    final responseBody = json.decode(response.body) as List<dynamic>;

    final ucs = <CourseUnit>[];

    for (final course in responseBody) {
      final castedCourse = course as Map<String, dynamic>;
      final festId = castedCourse['fest_id'] as int?;
      final enrollments = castedCourse['inscricoes'] as List<dynamic>;
      final isEnglish = PreferencesController.getLocale().localeCode.languageCode == 'en';
      for (final uc in enrollments) {
        final json = uc as Map<String, dynamic>;
        final courseUnit = CourseUnit.fromJson(json)..festId = festId;
        final englishName = json['ucurr_name'] as String?;
        if (isEnglish && englishName != null && englishName.isNotEmpty) {
          courseUnit.name = englishName;
        }
        ucs.add(courseUnit);
      }
    }

    return ucs;
  }
}

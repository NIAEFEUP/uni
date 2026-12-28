import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:uni/controller/fetchers/academics/schedule/schedule_fetcher.dart';
import 'package:uni/controller/networking/network_router.dart';
import 'package:uni/controller/parsers/schedule/new_api/parser.dart';
import 'package:uni/model/entities/lecture.dart';
import 'package:uni/session/flows/base/session.dart';

/// Abstract base class for fetching lectures from the schedule's HTML page.
abstract class ScheduleFetcherNewApiBase extends ScheduleFetcher {
  String getEndpointView();

  Map<String, String> getQueryParams(Session session);

  @override
  List<String> getEndpoints(Session session) {
    final urls = NetworkRouter.getBaseUrlsFromSession(
      session,
    ).map((url) => '${url}hor_geral.${getEndpointView()}').toList();
    return urls;
  }

  /// Fetches the lectures from the schedule's HTML page of every faculty in the
  /// session, merged and sorted by start time.
  ///
  /// If only some faculties fail, returns the lectures of the others, marked as
  /// incomplete. If all of them fail, throws the first error.
  @override
  Future<ScheduleResult> getLectures(
    Session session, {
    int? lectiveYear,
  }) async {
    final year = lectiveYear ?? getLectiveYear(DateTime.now());

    final lectures = <Lecture>[];
    final errors = <(Object, StackTrace)>[];
    final urls = getEndpoints(session);

    await Future.wait(
      urls.map((url) async {
        try {
          lectures.addAll(await _getLecturesFromUrl(url, session, year));
        } catch (err, st) {
          Logger().e(
            'Failed to fetch schedule from $url',
            error: err,
            stackTrace: st,
          );
          errors.add((err, st));
        }
      }),
    );

    if (errors.isNotEmpty && errors.length == urls.length) {
      final (error, stackTrace) = errors.first;
      Error.throwWithStackTrace(error, stackTrace);
    }

    lectures.sort((l1, l2) => l1.compare(l2));
    return ScheduleResult(lectures, isIncomplete: errors.isNotEmpty);
  }

  /// Fetches the lectures from the schedule's HTML page of a single faculty.
  Future<List<Lecture>> _getLecturesFromUrl(
    String url,
    Session session,
    int year,
  ) async {
    final scheduleResponse = await NetworkRouter.getWithCookies(url, {
      ...getQueryParams(session),
      'pv_ano_lectivo': year.toString(),
      'pv_periodos': '1',
    }, session);
    _checkStatus(scheduleResponse);

    final scheduleApiUrl = getScheduleApiUrlFromHtml(scheduleResponse);

    if (scheduleApiUrl == null) {
      return <Lecture>[];
    }

    final scheduleApiResponse = await NetworkRouter.getWithCookies(
      scheduleApiUrl,
      {},
      session,
    );
    _checkStatus(scheduleApiResponse);

    return getLecturesFromApiResponse(scheduleApiResponse);
  }

  /// Throws on an error response, which would otherwise look like a faculty
  /// without a schedule.
  void _checkStatus(http.Response response) {
    if (response.statusCode != 200) {
      throw http.ClientException(
        'Schedule request failed with status ${response.statusCode}',
        response.request?.url,
      );
    }
  }
}

/// Class for fetching student lectures from the schedule's HTML page.
class ScheduleFetcherNewApi extends ScheduleFetcherNewApiBase {
  @override
  String getEndpointView() => 'estudantes_view';

  @override
  Map<String, String> getQueryParams(Session session) => {
    'pv_num_unico': session.username,
  };
}

/// Class for fetching professor lectures from the schedule's HTML page.
class ScheduleFetcherNewApiProfessor extends ScheduleFetcherNewApiBase {
  ScheduleFetcherNewApiProfessor({required this.professorCode});
  final String professorCode;

  @override
  String getEndpointView() => 'docentes_view';

  @override
  Map<String, String> getQueryParams(Session session) => {
    'pv_doc_codigo': professorCode,
  };
}

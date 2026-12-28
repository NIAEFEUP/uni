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
  @override
  Future<List<Lecture>> getLectures(Session session, {int? lectiveYear}) async {
    final year = lectiveYear ?? getLectiveYear(DateTime.now());

    final lecturesPerFaculty = await Future.wait(
      getEndpoints(
        session,
      ).map((url) => _getLecturesFromUrl(url, session, year)),
    );

    return lecturesPerFaculty.expand((lectures) => lectures).toList()
      ..sort((l1, l2) => l1.compare(l2));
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

    final scheduleApiUrl = getScheduleApiUrlFromHtml(scheduleResponse);

    if (scheduleApiUrl == null) {
      return <Lecture>[];
    }

    final scheduleApiResponse = await NetworkRouter.getWithCookies(
      scheduleApiUrl,
      {},
      session,
    );

    return getLecturesFromApiResponse(scheduleApiResponse);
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

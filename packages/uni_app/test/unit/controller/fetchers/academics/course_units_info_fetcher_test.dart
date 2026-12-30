import 'package:flutter_test/flutter_test.dart';
import 'package:uni/controller/fetchers/academics/course_units/course_units_info_fetcher.dart';
import 'package:uni/controller/networking/network_router.dart';
import 'package:uni/utils/constants.dart';

import '../../../../helpers/fake_sigarra.dart';

void main() {
  final session = sessionWith(['fep', 'feup', 'fcup']);

  setUp(CourseUnitsInfoFetcher.clearOwnerCache);
  tearDown(() => NetworkRouter.httpClient = null);

  group('fetchOwnerFaculty', () {
    test('asks the main faculty and follows the redirect', () async {
      final sigarra = FakeSigarra((_) => redirectTo('feup'));

      final owner = await CourseUnitsInfoFetcher().fetchOwnerFaculty(
        session,
        1,
      );

      expect(owner, Faculty.feup);
      expect(sigarra.requests.single.path, '/fep/pt/$ownerPage');
      expect(sigarra.requests.single.queryParameters, {
        'pv_ocorrencia_id': '1',
      });
    });

    test('returns the main faculty when there is no redirect', () async {
      FakeSigarra((_) => '<h1>Microeconomia</h1>');

      final owner = await CourseUnitsInfoFetcher().fetchOwnerFaculty(
        session,
        1,
      );

      expect(owner, Faculty.fep);
    });

    test('shares one request between simultaneous and later calls', () async {
      final sigarra = FakeSigarra((_) => redirectTo('feup'));

      await Future.wait([
        CourseUnitsInfoFetcher().fetchOwnerFaculty(session, 1),
        CourseUnitsInfoFetcher().fetchOwnerFaculty(session, 1),
      ]);
      await CourseUnitsInfoFetcher().fetchOwnerFaculty(session, 1);

      expect(sigarra.requests, hasLength(1));
    });

    test('returns null when the request fails, and tries again', () async {
      var online = false;
      FakeSigarra((_) => online ? redirectTo('feup') : null);

      expect(
        await CourseUnitsInfoFetcher().fetchOwnerFaculty(session, 1),
        isNull,
      );

      online = true;
      expect(
        await CourseUnitsInfoFetcher().fetchOwnerFaculty(session, 1),
        Faculty.feup,
      );
    });
  });
}

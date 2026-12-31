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

  group('fetchCourseUnitFiles', () {
    const files = '''
[{"nome": "Aulas Teóricas", "ficheiros": [{"codigo": 7, "nome": "Aula 1",
  "filename": "aula1.pdf", "data_actualizacao": "2024-12-14"}]}]''';

    for (final locale in ['pt', 'en']) {
      test('gets the files and their link from the owner, in $locale', () async {
        await setAppLocale(locale);
        // Like SIGARRA, only the owner returns the files.
        FakeSigarra((url) {
          if (url.path.endsWith(ownerPage)) {
            return redirectTo('feup');
          }
          return url.path == '/feup/$locale/mob_ucurr_geral.conteudos'
              ? files
              : '[]';
        });

        final folders = await CourseUnitsInfoFetcher().fetchCourseUnitFiles(
          session,
          1,
        );

        expect(folders, hasLength(1));
        expect(folders.single.folderName, 'Aulas Teóricas');
        expect(
          folders.single.files.single.url,
          'https://sigarra.up.pt/feup/$locale/conteudos_service.conteudos_cont',
        );
      });
    }
  });

  group('fetchSheet', () {
    const sheet = '''
{"ds": [], "responsabilidades": [], "bibliografia": [],
 "conteudo": "Programa", "for_avaliacao": "Exame", "cond_frequencia": "75%"}''';

    setUp(() => setAppLocale('pt'));

    test('asks only the owner for the sheet', () async {
      final sigarra = FakeSigarra(
        (url) => url.path.endsWith(ownerPage) ? redirectTo('feup') : sheet,
      );

      final result = await CourseUnitsInfoFetcher().fetchSheet(session, 1);

      expect(result.content, 'Programa');
      expect(sigarra.pathsOf('perfil'), ['/feup/pt/mob_ucurr_geral.perfil']);
    });

    test('returns an empty sheet when the request fails', () async {
      FakeSigarra((_) => null);

      final result = await CourseUnitsInfoFetcher().fetchSheet(session, 1);

      expect(result.content, isEmpty);
      expect(result.professors, isEmpty);
    });

    test('returns an empty sheet when the answer is not a sheet', () async {
      FakeSigarra((_) => '<h1>Serviço indisponível</h1>');

      final result = await CourseUnitsInfoFetcher().fetchSheet(session, 1);

      expect(result.content, isEmpty);
      expect(result.professors, isEmpty);
    });

    test('shares the owner request with the files', () async {
      final sigarra = FakeSigarra((url) {
        if (url.path.endsWith(ownerPage)) {
          return redirectTo('feup');
        }
        return url.path.endsWith('perfil') ? sheet : '[]';
      });

      await Future.wait([
        CourseUnitsInfoFetcher().fetchSheet(session, 1),
        CourseUnitsInfoFetcher().fetchCourseUnitFiles(session, 1),
      ]);

      expect(
        sigarra.requests.map((url) => url.path),
        unorderedEquals([
          '/fep/pt/$ownerPage',
          '/feup/pt/mob_ucurr_geral.perfil',
          '/feup/pt/mob_ucurr_geral.conteudos',
        ]),
      );
    });
  });

  group('fetchSheet translation', () {
    const sheet = '''
{"ds": [], "responsabilidades": [], "bibliografia": [],
 "conteudo": "Programa", "for_avaliacao": "Exame", "cond_frequencia": "75%"}''';

    // "Eligibility for exams" is empty, as if it had not been translated.
    const englishPage = '''
<div id="conteudoinner">
<h3>Program</h3><p>Fluid statics</p>
<h3>Eligibility for exams</h3><p> </p>
<h3>Calculation formula of final grade</h3><p>Final exam</p>
<h3>Classification improvement</h3><p>Exam</p>
</div>''';

    // Like SIGARRA, the sheet is in Portuguese even when asked in English.
    FakeSigarra fakeSigarra({String? page = englishPage}) => FakeSigarra((url) {
      if (url.path == '/feup/en/$ownerPage') {
        return page;
      }
      return url.path.endsWith(ownerPage) ? redirectTo('feup') : sheet;
    });

    test('in English, uses the translated sections', () async {
      await setAppLocale('en');
      final sigarra = fakeSigarra();

      final result = await CourseUnitsInfoFetcher().fetchSheet(session, 1);

      expect(result.content, contains('Fluid statics'));
      expect(result.evaluation, contains('Final exam'));
      expect(sigarra.pathsOf('perfil'), ['/feup/en/mob_ucurr_geral.perfil']);
    });

    test(
      'in English, keeps Portuguese where a translation is missing',
      () async {
        await setAppLocale('en');
        fakeSigarra();

        final result = await CourseUnitsInfoFetcher().fetchSheet(session, 1);

        expect(result.content, contains('Fluid statics'));
        expect(result.frequency, '75%');
      },
    );

    test('in English, shows Portuguese when the page fails', () async {
      await setAppLocale('en');
      fakeSigarra(page: null);

      final result = await CourseUnitsInfoFetcher().fetchSheet(session, 1);

      expect(result.content, 'Programa');
    });

    test('in Portuguese, does not request the extra page', () async {
      await setAppLocale('pt');
      final sigarra = fakeSigarra();

      final result = await CourseUnitsInfoFetcher().fetchSheet(session, 1);

      expect(result.content, 'Programa');
      // Only the request that finds the owner.
      expect(sigarra.pathsOf(ownerPage), ['/fep/pt/$ownerPage']);
    });
  });
}

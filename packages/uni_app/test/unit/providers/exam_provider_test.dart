import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/controller/networking/network_router.dart';
import 'package:uni/model/entities/course_units/course_unit.dart';
import 'package:uni/model/entities/exam.dart';
import 'package:uni/model/entities/profile.dart';
import 'package:uni/model/providers/riverpod/exam_provider.dart';
import 'package:uni/model/providers/riverpod/profile_provider.dart';
import 'package:uni/model/providers/riverpod/session_provider.dart';
import 'package:uni/session/flows/base/session.dart';

import '../controller/exam_test_helpers.dart';

class _FakeSessionNotifier extends SessionNotifier {
  @override
  Future<Session?> build() async => testSession(['feup']);
}

class _FakeProfileNotifier extends ProfileNotifier {
  _FakeProfileNotifier(this.profile);

  final Future<Profile?> profile;

  @override
  Future<Profile?> build() => profile;
}

/// Replaces the database, which is not available in unit tests.
class _TestExamNotifier extends ExamNotifier {
  static List<Exam> saved = [];

  @override
  Future<List<Exam>> loadFromStorage() async => saved;

  @override
  Future<void> saveToStorage(List<Exam> exams) async => saved = exams;
}

void main() {
  final enrolledRows = <String>[];
  var previstoFails = false;
  late int acronymRequests;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PreferencesController.prefs = await SharedPreferences.getInstance();

    _TestExamNotifier.saved = [];
    enrolledRows
      ..clear()
      ..add(examRow());
    previstoFails = false;
    acronymRequests = 0;

    NetworkRouter.httpClient = MockClient((request) async {
      if (request.url.path.endsWith('ficha_uc_view')) {
        acronymRequests++;
        return htmlResponse(courseUnitPage('BD'));
      }
      if (request.url.path.endsWith('_previsto')) {
        return previstoFails
            ? http.Response('', 500)
            : htmlResponse(noExamsPage);
      }
      return htmlResponse(examsPage(enrolledRows));
    });
  });

  tearDown(() => NetworkRouter.httpClient = null);

  ProviderContainer createContainer(Future<Profile?> profile) {
    final container = ProviderContainer(
      overrides: [
        sessionProvider.overrideWith(_FakeSessionNotifier.new),
        profileProvider.overrideWith(() => _FakeProfileNotifier(profile)),
        examProvider.overrideWith(_TestExamNotifier.new),
      ],
    );
    addTearDown(container.dispose);
    container.listen(examProvider, (_, _) {});
    return container;
  }

  Profile profileWith(List<CourseUnit> courseUnits) =>
      Profile()..courseUnits = courseUnits;

  List<String>? shownAcronyms(ProviderContainer container) => container
      .read(examProvider)
      .value
      ?.map((exam) => exam.subjectAcronym)
      .toList();

  test('shows the names first and the acronyms after the profile', () async {
    final profile = Completer<Profile?>();
    final container = createContainer(profile.future);

    await pumpEventQueue();
    expect(shownAcronyms(container), ['Bases de Dados']);

    profile.complete(
      profileWith([
        CourseUnit(abbreviation: 'BDAD', name: 'Other', occurrId: 101),
      ]),
    );
    await pumpEventQueue();

    expect(shownAcronyms(container), ['BDAD']);
    expect(_TestExamNotifier.saved.single.subjectAcronym, 'BDAD');
    expect(acronymRequests, 0);
  });

  test('asks once for an acronym the profile does not have', () async {
    final container = createContainer(
      Future.value(
        profileWith([
          CourseUnit(
            abbreviation: 'L.EIC012',
            code: 'L.EIC012',
            name: 'Databases',
            occurrId: 7,
          ),
        ]),
      ),
    );

    await pumpEventQueue();
    expect(shownAcronyms(container), ['BD']);

    await container.read(examProvider.notifier).refreshRemote();
    await pumpEventQueue();

    expect(shownAcronyms(container), ['BD']);
    expect(acronymRequests, 1);
  });

  test('still shows the exams when the profile fails', () async {
    final profile = Completer<Profile?>();
    final container = createContainer(profile.future);
    await pumpEventQueue();

    profile.completeError(Exception('no profile'));
    await pumpEventQueue();

    expect(shownAcronyms(container), ['Bases de Dados']);
  });

  test('keeps the saved exams of a page that fails', () async {
    enrolledRows.add(examRow(occurrId: 102));
    final container = createContainer(Future.value(profileWith([])));
    await pumpEventQueue();

    enrolledRows.removeLast();
    previstoFails = true;
    await container.read(examProvider.notifier).refreshRemote();

    expect(container.read(examProvider).value!.map((e) => e.occurrId), [
      '101',
      '102',
    ]);
  });

  test('keeps a saved mini test when another one is read', () async {
    enrolledRows
      ..clear()
      ..add(examRow(type: 'Mini-testes'))
      ..add(examRow(type: 'Mini-testes', date: '2099-01-20'));
    final container = createContainer(Future.value(profileWith([])));
    await pumpEventQueue();

    enrolledRows.removeLast();
    previstoFails = true;
    await container.read(examProvider.notifier).refreshRemote();

    expect(container.read(examProvider).value!.map((e) => e.start.day), [
      13,
      20,
    ]);
  });

  test('does not keep the exams of the previous user after logout', () async {
    enrolledRows.add(examRow(occurrId: 102));
    final container = createContainer(Future.value(profileWith([])));
    await pumpEventQueue();

    enrolledRows.removeLast();
    previstoFails = true;
    _TestExamNotifier.saved = [];
    container.invalidate(examProvider);
    await pumpEventQueue();

    expect(container.read(examProvider).value!.map((e) => e.occurrId), ['101']);
  });
}

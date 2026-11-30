import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_sqlcipher/sqflite.dart' as sql;
import 'package:synchronized/synchronized.dart';
import 'package:uni/controller/local_storage/database/cache_codec.dart';
import 'package:uni/controller/local_storage/local_data_lifetime.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/controller/local_storage/private_keys.dart';
import 'package:uni/model/entities/calendar_event.dart';
import 'package:uni/model/entities/course.dart';
import 'package:uni/model/entities/course_units/course_unit.dart';
import 'package:uni/model/entities/exam.dart';
import 'package:uni/model/entities/floor_occupation.dart';
import 'package:uni/model/entities/lecture.dart';
import 'package:uni/model/entities/meal.dart';
import 'package:uni/model/entities/news.dart';
import 'package:uni/model/entities/profile.dart';
import 'package:uni/model/entities/profile_info.dart';
import 'package:uni/model/entities/reference.dart';
import 'package:uni/model/entities/restaurant.dart';
import 'package:uni/objectbox.g.dart' as legacy;

class Database {
  factory Database() => _instance;
  Database._();

  static final _instance = Database._();
  static const _table = 'cache';
  static const _migration = '_objectbox_import';
  final _lock = Lock();
  final _records = <String, String>{};
  sql.Database? _store;

  static final _exams = _Cache<Exam>(
    'exams',
    (item) => item.toJson(),
    Exam.fromJson,
  );
  static const _news = _Cache<News>('news', encodeNews, decodeNews);
  static final _lectures = _Cache<Lecture>(
    'lectures',
    (item) => item.toJson(),
    Lecture.fromJson,
  );
  static final _calendar = _Cache<CalendarEvent>(
    'calendarEvents',
    (item) => item.toJson(),
    CalendarEvent.fromJson,
  );
  static final _units = _Cache<CourseUnit>(
    'courseUnits',
    (item) => item.toJson(),
    CourseUnit.fromJson,
  );
  static final _courses = _Cache<Course>(
    'courses',
    (item) => item.toJson(),
    Course.fromJson,
  );
  static final _library = _Cache<FloorOccupation>(
    'libraryOccupations',
    (item) => item.toJson(),
    FloorOccupation.fromJson,
  );
  static final _references = _Cache<Reference>(
    'references',
    (item) => item.toJson(),
    Reference.fromJson,
  );
  static final _restaurants = _Cache<Restaurant>(
    'restaurants',
    (item) => item.toJson(),
    Restaurant.fromJson,
  );
  static final _meals = _Cache<Meal>(
    'meals',
    (item) => item.toJson(),
    Meal.fromJson,
  );
  static const _profile = _Cache<Profile>(
    'profile',
    encodeProfile,
    decodeProfile,
  );
  static const _profileInfo = _Cache<ProfileInfo>(
    'profileInfo',
    encodeProfileInfo,
    decodeProfileInfo,
  );
  static final _groups = <_Cache<Object>>[
    _exams,
    _news,
    _lectures,
    _calendar,
    _units,
    _courses,
    _library,
    _references,
    _restaurants,
    _meals,
    _profile,
    _profileInfo,
  ];

  List<Exam> get exams => _read(_exams);
  Future<void> saveExams(List<Exam> items) => _write(_exams, items);

  List<News> get news => _read(_news);
  Future<void> saveNews(List<News> items) => _write(_news, items);

  List<Lecture> get lectures => _read(_lectures);
  Future<void> saveLectures(List<Lecture> items) => _write(_lectures, items);

  List<CalendarEvent> get calendarEvents => _read(_calendar);
  Future<void> saveCalendarEvents(List<CalendarEvent> items) =>
      _write(_calendar, items);

  List<CourseUnit> get courseUnits => _read(_units);
  Future<void> saveCourseUnits(List<CourseUnit> items) => _write(_units, items);

  List<Course> get courses => _read(_courses);
  Future<void> saveCourses(List<Course> items) => _write(_courses, items);

  List<FloorOccupation> get libraryOccupations => _read(_library);
  Future<void> saveLibraryOccupations(List<FloorOccupation> items) =>
      _write(_library, items);

  List<Reference> get references => _read(_references);
  Future<void> saveReferences(List<Reference> items) =>
      _write(_references, items);

  List<Restaurant> get restaurants => _read(_restaurants);
  Future<void> saveRestaurants(List<Restaurant> items) =>
      _write(_restaurants, items);

  Profile? get profile => _read(_profile).firstOrNull;
  Future<void> saveProfile(Profile item) => _write(_profile, [item]);

  ProfileInfo? get profileInfo => _read(_profileInfo).firstOrNull;
  Future<void> saveProfileInfo(ProfileInfo item) =>
      _write(_profileInfo, [item]);

  List<T> _read<T>(_Cache<T> group) {
    final stored = _records[group.name];
    return stored == null ? [] : group.decode(stored);
  }

  Future<void> _write<T>(_Cache<T> group, List<T> items) =>
      _lock.synchronized(() async {
        if (!LocalDataLifetime.acceptsWrites ||
            !await PreferencesController.isSessionPersistent() ||
            !LocalDataLifetime.acceptsWrites) {
          return;
        }
        final database = _store ?? await _open();
        if (!LocalDataLifetime.acceptsWrites) {
          return;
        }
        final payload = group.encode(items);
        await database.insert(_table, {
          'name': group.name,
          'document': payload,
        }, conflictAlgorithm: sql.ConflictAlgorithm.replace);
        _records[group.name] = payload;
      });

  Future<void> init() => _lock.synchronized(_open);

  Future<sql.Database> _open() async {
    final existing = _store;
    if (existing != null) {
      return existing;
    }
    final encryptedPath = await _encryptedPath();
    final password = await PrivateKeys.load(
      PrivateKeys.databaseKey,
      allowNew: !File(encryptedPath).existsSync(),
    );
    final store = await sql.openDatabase(
      encryptedPath,
      password: password,
      version: 1,
      onConfigure: (db) async {
        final cipher = await db.rawQuery('PRAGMA cipher_version');
        if (cipher.isEmpty || cipher.first.values.firstOrNull == null) {
          throw StateError('SQLCipher is unavailable');
        }
        await db.execute('PRAGMA secure_delete = ON');
      },
      onCreate: (db, _) => db.execute(
        'CREATE TABLE cache (name TEXT PRIMARY KEY, document TEXT NOT NULL)',
      ),
    );
    try {
      await _importLegacy(store);
      final rows = await store.query(_table);
      _records
        ..clear()
        ..addEntries(
          rows
              .where((row) => row['name'] != _migration)
              .map(
                (row) => MapEntry(
                  row['name']! as String,
                  row['document']! as String,
                ),
              ),
        );
      _store = store;
      return store;
    } catch (_) {
      await store.close();
      rethrow;
    }
  }

  Future<void> _importLegacy(sql.Database store) async {
    final oldPath = await _legacyPath();
    if (!File(path.join(oldPath, 'data.mdb')).existsSync()) {
      return;
    }
    final marker = await store.query(
      _table,
      columns: ['name'],
      where: 'name = ?',
      whereArgs: [_migration],
      limit: 1,
    );
    if (marker.isEmpty) {
      final plaintext = await legacy.openStore(directory: oldPath);
      try {
        final snapshot = {
          for (final group in _groups) group.name: group.readLegacy(plaintext),
        };
        await store.transaction((txn) async {
          for (final entry in snapshot.entries) {
            await txn.insert(_table, {
              'name': entry.key,
              'document': entry.value,
            });
          }
          final imported = {
            for (final row in await txn.query(_table))
              row['name']: row['document'],
          };
          if (snapshot.entries.any(
            (entry) => imported[entry.key] != entry.value,
          )) {
            throw StateError('Encrypted cache migration could not be verified');
          }
          await txn.insert(_table, {'name': _migration, 'document': 'true'});
        });
      } finally {
        plaintext.close();
      }
    }
    legacy.Store.removeDbFiles(oldPath);
  }

  Map<String, Object?> exportSnapshot() => {
    for (final group in _groups)
      group.name: _records.containsKey(group.name)
          ? jsonDecode(_records[group.name]!)
          : null,
  };

  Future<void> erase() => _lock.synchronized(() async {
    await _store?.close();
    _store = null;
    _records.clear();
    await sql.deleteDatabase(await _encryptedPath());
    final oldPath = await _legacyPath();
    if (Directory(oldPath).existsSync()) {
      legacy.Store.removeDbFiles(oldPath);
    }
    await PrivateKeys.erase(PrivateKeys.databaseKey);
  });

  Future<String> _encryptedPath() async {
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    return path.join(dir.path, 'uni-cache-v1.sqlite');
  }

  Future<String> _legacyPath() async =>
      path.join((await getApplicationDocumentsDirectory()).path, 'database');
}

class _Cache<T> {
  const _Cache(this.name, this.toJson, this.fromJson);

  final String name;
  final CacheJson Function(T value) toJson;
  final T Function(CacheJson value) fromJson;

  String encode(List<T> values) => jsonEncode(values.map(toJson).toList());

  List<T> decode(String value) => (jsonDecode(value) as List<dynamic>)
      .cast<CacheJson>()
      .map(fromJson)
      .toList();

  String readLegacy(legacy.Store store) => encode(store.box<T>().getAll());
}

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:pointycastle/export.dart';
import 'package:synchronized/synchronized.dart';
import 'package:uni/controller/local_storage/database/cache_codec.dart';
import 'package:uni/controller/local_storage/database/encrypted_record.dart';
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
import 'package:uni/objectbox.g.dart' as obx;

class Database {
  factory Database() => _instance;
  Database._();

  static final _instance = Database._();
  final _lock = Lock();
  final _records = <String, String>{};
  obx.Store? _store;
  Uint8List? _key;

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
        _put(database.box<EncryptedRecord>(), group.name, payload);
        _records[group.name] = payload;
      });

  Future<void> init() => _lock.synchronized(_open);

  Future<obx.Store> _open() async {
    final existing = _store;
    if (existing != null) {
      return existing;
    }
    final directory = await _encryptedPath();
    _key = base64Url.decode(
      await PrivateKeys.load(
        PrivateKeys.databaseKey,
        allowNew: !File(path.join(directory, 'data.mdb')).existsSync(),
      ),
    );
    final store = await obx.openStore(directory: directory);
    try {
      final box = store.box<EncryptedRecord>();
      final oldPath = await _legacyPath();
      if (File(path.join(oldPath, 'data.mdb')).existsSync()) {
        final source = await obx.openStore(directory: oldPath);
        try {
          final snapshot = {
            for (final group in _groups) group.name: group.readLegacy(source),
          };
          store.runInTransaction(obx.TxMode.write, () {
            for (final entry in snapshot.entries) {
              _put(box, entry.key, entry.value);
            }
          });
          final verified = _load(box);
          for (final group in _groups) {
            if (verified[group.name] != snapshot[group.name]) {
              throw StateError('Encrypted cache verification failed');
            }
            group.decode(verified[group.name]!);
          }
        } finally {
          source.close();
        }
        // Until this point the original is authoritative on every retry.
        obx.Store.removeDbFiles(oldPath);
      }
      _records
        ..clear()
        ..addAll(_load(box));
      _store = store;
      return store;
    } catch (_) {
      store.close();
      _key = null;
      rethrow;
    }
  }

  GCMBlockCipher _cipher(
    String category,
    Uint8List nonce, {
    required bool encrypt,
  }) => GCMBlockCipher(AESEngine())
    ..init(
      encrypt,
      AEADParameters(
        KeyParameter(_key!),
        128,
        nonce,
        utf8.encode('uni-record-v1:$category'),
      ),
    );

  void _put(obx.Box<EncryptedRecord> box, String category, String document) {
    final nonce = PrivateKeys.randomBytes(12);
    final ciphertext = _cipher(
      category,
      nonce,
      encrypt: true,
    ).process(utf8.encode(document));
    final query = box
        .query(obx.EncryptedRecord_.category.equals(category))
        .build();
    try {
      box.put(
        EncryptedRecord(category, Uint8List.fromList([...nonce, ...ciphertext]))
          ..id = query.findFirst()?.id ?? 0,
      );
    } finally {
      query.close();
    }
  }

  Map<String, String> _load(obx.Box<EncryptedRecord> box) => {
    for (final record in box.getAll())
      record.category: utf8.decode(
        _cipher(
          record.category,
          Uint8List.sublistView(record.payload, 0, 12),
          encrypt: false,
        ).process(Uint8List.sublistView(record.payload, 12)),
      ),
  };

  Map<String, Object?> exportSnapshot() => {
    for (final group in _groups)
      group.name: _records.containsKey(group.name)
          ? jsonDecode(_records[group.name]!)
          : null,
  };

  Future<void> erase() => _lock.synchronized(() async {
    _store?.close();
    _key = null;
    _store = null;
    _records.clear();
    final directory = await _encryptedPath();
    if (Directory(directory).existsSync()) {
      obx.Store.removeDbFiles(directory);
    }
    // A prior draft may have written these. Only remove them on explicit reset.
    final support = await getApplicationSupportDirectory();
    for (final suffix in ['', '-wal', '-shm', '-journal']) {
      final file = File(path.join(support.path, 'uni-cache-v1.sqlite$suffix'));
      if (file.existsSync()) {
        await file.delete();
      }
    }
    final oldPath = await _legacyPath();
    if (Directory(oldPath).existsSync()) {
      obx.Store.removeDbFiles(oldPath);
    }
    await PrivateKeys.erase(PrivateKeys.databaseKey);
    await PrivateKeys.erase(PrivateKeys.draftDatabaseKey);
  });

  Future<String> _encryptedPath() async {
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    return path.join(dir.path, 'uni-private-objectbox-v1');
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

  String readLegacy(obx.Store store) => encode(store.box<T>().getAll());
}

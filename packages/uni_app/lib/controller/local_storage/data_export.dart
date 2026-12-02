import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderBase;
import 'package:uni/controller/local_storage/database/cache_codec.dart';
import 'package:uni/controller/local_storage/database/database.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/controller/local_storage/private_files.dart';
import 'package:uni/model/entities/course_units/sheet.dart';
import 'package:uni/model/providers/riverpod/calendar_provider.dart';
import 'package:uni/model/providers/riverpod/course_units_info_provider.dart';
import 'package:uni/model/providers/riverpod/current_account_provider.dart';
import 'package:uni/model/providers/riverpod/exam_provider.dart';
import 'package:uni/model/providers/riverpod/faculty_locations_provider.dart';
import 'package:uni/model/providers/riverpod/lecture_provider.dart';
import 'package:uni/model/providers/riverpod/library_occupation_provider.dart';
import 'package:uni/model/providers/riverpod/news_provider.dart';
import 'package:uni/model/providers/riverpod/profile_info_provider.dart';
import 'package:uni/model/providers/riverpod/profile_provider.dart';
import 'package:uni/model/providers/riverpod/restaurant_provider.dart';

abstract final class DataExport {
  static Future<Uri?> save(ProviderContainer container) async {
    final files = await PrivateFiles().exportSnapshot();
    final session = await PreferencesController.getSavedSession();
    final ownNumber = session?.username.replaceFirst(RegExp('^up'), '');
    final document = snapshot(
      container,
      files.where((file) {
        final name = file['name']! as String;
        return !name.endsWith('_profile_picture') ||
            name == '${ownNumber}_profile_picture';
      }).toList(),
    );
    return FilePicker.saveFile(
      fileName: 'uni-data.json',
      bytes: Uint8List.fromList(utf8.encode(jsonEncode(document))),
      mimeType: 'application/json',
    );
  }

  static Map<String, Object?> snapshot(
    ProviderContainer container,
    List<Map<String, Object>> files,
  ) {
    // Reading a provider which hasn't run yet could fetch fresh data.
    T? loaded<T>(ProviderBase<AsyncValue<T>> provider) =>
        container.exists(provider) ? container.read(provider).value : null;

    final profile = loaded(profileProvider);
    final profileInfo = loaded(profileInfoProvider);
    final calendar = loaded(calendarProvider);
    final library = loaded(libraryProvider);
    final courseDetails = loaded(courseUnitsInfoProvider);
    final account = loaded(currentAccountProvider);
    final live = <String, Object?>{
      'profile': profile == null ? null : encodeProfile(profile),
      'profileInfo': profileInfo == null
          ? null
          : encodeProfileInfo(profileInfo),
      'lectures': loaded(
        lectureProvider,
      )?.map((item) => item.toJson()).toList(),
      'exams': loaded(examProvider)?.map((item) => item.toJson()).toList(),
      'news': loaded(newsProvider)?.map(encodeNews).toList(),
      'restaurants': loaded(
        restaurantProvider,
      )?.map((item) => item.toJson()).toList(),
      'libraryOccupations': library?.floors
          .map((item) => item.toJson())
          .toList(),
      'calendarEvents': calendar?.events.map(
        (locale, items) =>
            MapEntry(locale.name, items.map((item) => item.toJson()).toList()),
      ),
      'campusLocations': loaded(
        locationsProvider,
      )?.map((item) => item.toJson()).toList(),
      'courseDetails': courseDetails == null
          ? null
          : _courseDetails(courseDetails),
      'currentAccount': account == null
          ? null
          : {
              'unpaid': [
                for (final item in account.$1)
                  {
                    'description': item.description,
                    'date': item.date.toIso8601String(),
                    'deadline': item.deadline?.toIso8601String(),
                    'value': item.value,
                    'amountDue': item.amountDue,
                    'interest': item.interestOnLatePayment,
                  },
              ],
              'statement': [
                for (final item in account.$2)
                  {
                    'description': item.description,
                    'date': item.date.toIso8601String(),
                    'credit': item.credit,
                  },
              ],
            },
    };
    final cache = Database().exportSnapshot();
    return {
      'formatVersion': 1,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'settings': PreferencesController.exportPreferences(),
      'retrievalTimes': PreferencesController.exportRetrievalTimes(),
      'cache': cache,
      'currentData': live,
      'downloads': files,
      'unavailable': {
        'cache': cache.entries
            .where((entry) => entry.value == null)
            .map((entry) => entry.key)
            .toList(),
        'currentData': live.entries
            .where((entry) => entry.value == null)
            .map((entry) => entry.key)
            .toList(),
      },
    };
  }

  static Map<String, Object?> _courseDetails(CourseUnitsInfoState details) => {
    'sheets': [
      for (final entry in details.$1.entries)
        {
          'courseUnit': entry.key.toJson(),
          'professors': entry.value.professors.map(_professor).toList(),
          'content': entry.value.content,
          'evaluation': entry.value.evaluation,
          'frequency': entry.value.frequency,
          'books': [
            for (final book in entry.value.books)
              {'title': book.title, 'isbn': book.isbn},
          ],
        },
    ],
    'classes': [
      for (final entry in details.$2.entries)
        {
          'courseUnit': entry.key.toJson(),
          'classes': [
            for (final courseClass in entry.value)
              {
                'name': courseClass.className,
                'studentCount': courseClass.students.length,
              },
          ],
        },
    ],
    'files': [
      for (final entry in details.$3.entries)
        {
          'courseUnit': entry.key.toJson(),
          'directories': [
            for (final directory in entry.value)
              {
                'name': directory.folderName,
                'files': [
                  for (final file in directory.files)
                    {'name': file.name, 'code': file.fileCode},
                ],
              },
          ],
        },
    ],
    'classProfessors': [
      for (final entry in details.$4.entries)
        {
          'courseUnit': entry.key.toJson(),
          'classes': entry.value.map(
            (name, professors) =>
                MapEntry(name, professors.map(_professor).toList()),
          ),
        },
    ],
    'lectures': [
      for (final entry in details.$5.entries)
        {
          'courseUnit': entry.key.toJson(),
          'lectures': entry.value.map((item) => item.toJson()).toList(),
        },
    ],
    'statistics': [
      for (final entry in details.$6.entries)
        {
          'courseUnit': entry.key.toJson(),
          'schoolYear': entry.value.schoolYear,
          'enrolled': entry.value.enrolled,
          'approved': entry.value.approved,
          'failed': entry.value.failed,
          'notEvaluated': entry.value.notEvaluated,
        },
    ],
  };

  static Map<String, Object?> _professor(Professor item) => {
    'code': item.code,
    'name': item.name,
    'classes': item.classes,
    'institutionalEmail': item.institutionalEmail,
    'rooms': item.rooms,
    'isRegent': item.isRegent,
  };
}

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uni/controller/cleanup.dart';
import 'package:uni/controller/local_storage/database/database.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/controller/local_storage/private_files.dart';
import 'package:uni/model/entities/course.dart';
import 'package:uni/model/entities/profile.dart';
import 'package:uni/objectbox.g.dart' as legacy;
import 'package:uni/session/flows/credentials/session.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('migrates the legacy cache and erases it locally', (
    tester,
  ) async {
    final docs = await getApplicationDocumentsDirectory();
    final support = await getApplicationSupportDirectory();
    final oldPath = path.join(docs.path, 'database');
    final oldFile = File(path.join(docs.path, 'synthetic-course-material.txt'));
    final encrypted = File(
      path.join(support.path, 'uni-private-objectbox-v1', 'data.mdb'),
    );
    expect(
      [
        File(path.join(oldPath, 'data.mdb')),
        oldFile,
        encrypted,
      ].any((file) => file.existsSync()),
      isFalse,
      reason: 'Run this fixture on a clean emulator or simulator install.',
    );

    const name = 'SYNTHETIC TEST STUDENT';
    const material = 'SYNTHETIC COURSE MATERIAL';
    final store = await legacy.openStore(directory: oldPath);
    store.box<Profile>().put(Profile(name: name));
    store.box<Course>().put(
      Course(id: 1, name: 'Synthetic course', currentAverage: 16),
    );
    store.close();
    await oldFile.writeAsString(material);

    await Database().init();
    await PrivateFiles().migrateLegacy();
    final downloads = await PrivateFiles().exportSnapshot();

    expect(Database().profile?.name, name);
    expect(Database().courses.single.currentAverage, 16);
    expect(
      utf8.decode(base64Decode(downloads.single['contentBase64']! as String)),
      material,
    );
    expect(File(path.join(oldPath, 'data.mdb')).existsSync(), isFalse);
    expect(oldFile.existsSync(), isFalse);
    expect(latin1.decode(await encrypted.readAsBytes()), isNot(contains(name)));
    final cachedFiles = Directory(
      path.join(support.path, 'uni-encrypted-downloads'),
    );
    final onlyFile = cachedFiles.listSync().whereType<File>().single;
    expect(
      latin1.decode(await onlyFile.readAsBytes()),
      isNot(contains(material)),
    );
    final decrypted = await PrivateFiles().read(
      'synthetic-course-material.txt',
    );
    expect(decrypted?.bytes, Uint8List.fromList(utf8.encode(material)));

    final viewer = await PrivateFiles().makeViewerCopy(
      'material.txt',
      decrypted!.bytes,
    );
    expect(await viewer!.readAsString(), material);
    await PrivateFiles().clearViewerCopies();
    expect(viewer.existsSync(), isFalse);

    PreferencesController.prefs = await SharedPreferences.getInstance();
    await PreferencesController.saveSession(
      CredentialsSession(
        username: 'up209999999',
        password: 'synthetic',
        faculties: ['feup'],
        cookies: [],
      ),
    );
    await Database().saveProfile(Profile(name: 'Second synthetic student'));
    expect(Database().profile?.name, 'Second synthetic student');
    await PreferencesController.beginLocalDataReset();
    expect(PreferencesController.localDataResetPending, isTrue);
    await eraseLocalData();
    expect(PreferencesController.localDataResetPending, isFalse);
    expect(await PreferencesController.getSavedSession(), isNull);
    expect(Database().profile, isNull);
    expect(encrypted.existsSync(), isFalse);
    expect(cachedFiles.existsSync(), isFalse);
    await Database().init();
    expect(Database().profile, isNull);
    await Database().erase();
  });
}

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:pointycastle/export.dart';
import 'package:synchronized/synchronized.dart';
import 'package:uni/controller/local_storage/local_data_lifetime.dart';
import 'package:uni/controller/local_storage/private_keys.dart';

class PrivateFiles {
  factory PrivateFiles() => _instance;
  PrivateFiles._();

  static final _instance = PrivateFiles._();
  final _lock = Lock();
  static const _nonceSize = 12;
  static const _version = 1;

  Future<({Uint8List bytes, DateTime savedAt})?> read(String name) =>
      _lock.synchronized(() async {
        if (!LocalDataLifetime.acceptsWrites) {
          return null;
        }
        final directory = await _cacheDirectory();
        if (!directory.existsSync()) {
          return null;
        }
        final key = await _key(directory);
        final file = _cacheFile(directory, key, name);
        if (!file.existsSync()) {
          return null;
        }
        final record = await _readFile(key, file);
        if (record.name != name) {
          throw const FormatException('Invalid encrypted cache record');
        }
        return (bytes: record.bytes, savedAt: file.lastModifiedSync());
      });

  Future<void> save(String name, Uint8List bytes) =>
      _lock.synchronized(() async {
        if (!LocalDataLifetime.acceptsWrites) {
          return;
        }
        final directory = await _cacheDirectory();
        final key = await _key(directory);
        if (!LocalDataLifetime.acceptsWrites) {
          return;
        }
        await _writeFile(directory, key, name, bytes);
      });

  Future<Directory> get _viewerDirectory async =>
      Directory(path.join((await getTemporaryDirectory()).path, 'uni-viewer'));

  Future<File?> makeViewerCopy(String name, Uint8List bytes) =>
      _lock.synchronized(() async {
        if (!LocalDataLifetime.acceptsWrites) {
          return null;
        }
        final parent = await _viewerDirectory;
        await parent.create(recursive: true);
        final dir = await parent.createTemp('open-');
        final extension = path.extension(name);
        final suffix = RegExp(r'^\.[a-zA-Z0-9]{1,12}$').hasMatch(extension)
            ? extension
            : '';
        final file = File(path.join(dir.path, 'document$suffix'));
        return file.writeAsBytes(bytes, flush: true);
      });

  Future<List<Map<String, Object>>> exportSnapshot() =>
      _lock.synchronized(() async {
        final directory = await _cacheDirectory();
        if (!directory.existsSync()) {
          return [];
        }
        final key = await _key(directory);
        final result = <Map<String, Object>>[];
        await for (final file in _items(directory)) {
          final record = await _readFile(key, file);
          result.add({
            'name': record.name,
            'retrievedAt': file.lastModifiedSync().toUtc().toIso8601String(),
            'contentBase64': base64.encode(record.bytes),
          });
        }
        return result;
      });

  Future<void> migrateLegacy() => _lock.synchronized(() async {
    final target = await _cacheDirectory();
    final source = await getApplicationDocumentsDirectory();
    final key = await _key(target);
    await for (final entry in source.list(followLinks: false)) {
      if (entry is! File ||
          path.basename(entry.path) == 'notificationTimeout.json' ||
          (Platform.isAndroid &&
              RegExp(
                r'^res_timestamp-[0-9]+-[0-9]+$',
              ).hasMatch(path.basename(entry.path)))) {
        continue;
      }
      final name = path.basename(entry.path);
      final bytes = await entry.readAsBytes();
      final encrypted = await _writeFile(target, key, name, bytes);
      encrypted.setLastModifiedSync(entry.lastModifiedSync());
      final verified = await _readFile(key, encrypted);
      if (verified.name != name ||
          sha256.convert(verified.bytes) != sha256.convert(bytes)) {
        throw StateError('Encrypted file migration could not be verified');
      }
      await entry.delete();
    }
  });

  Future<void> removeOlderThan(DateTime threshold) =>
      _lock.synchronized(() async {
        final directory = await _cacheDirectory();
        if (!directory.existsSync()) {
          return;
        }
        await for (final file in _items(directory)) {
          if (file.lastModifiedSync().isBefore(threshold)) {
            await file.delete();
          }
        }
      });

  Future<void> clearViewerCopies() => _lock.synchronized(() async {
    final viewer = await _viewerDirectory;
    if (viewer.existsSync()) {
      await viewer.delete(recursive: true);
    }
  });

  Future<void> erase() => _lock.synchronized(() async {
    final directories = [await _cacheDirectory(), await _viewerDirectory];
    for (final directory in directories) {
      if (directory.existsSync()) {
        await directory.delete(recursive: true);
      }
    }
    await PrivateKeys.erase(PrivateKeys.filesKey);
  });

  Future<Directory> _cacheDirectory() async => Directory(
    path.join(
      (await getApplicationSupportDirectory()).path,
      'uni-encrypted-downloads',
    ),
  );

  Stream<File> _items(Directory directory) => directory
      .list(followLinks: false)
      .where((entry) => entry is File && path.extension(entry.path) == '.bin')
      .cast<File>();

  Future<Uint8List> _key(Directory directory) async => base64Url.decode(
    await PrivateKeys.load(
      PrivateKeys.filesKey,
      allowNew: !directory.existsSync() || await _items(directory).isEmpty,
    ),
  );

  File _cacheFile(Directory directory, Uint8List key, String name) {
    final id = Hmac(sha256, key).convert(utf8.encode(name));
    return File(path.join(directory.path, '$id.bin'));
  }

  Future<File> _writeFile(
    Directory directory,
    Uint8List key,
    String name,
    Uint8List bytes,
  ) async {
    await directory.create(recursive: true);
    final file = _cacheFile(directory, key, name);
    final nonce = PrivateKeys.randomBytes(_nonceSize);
    final filename = utf8.encode(name);
    final length = ByteData(4)..setUint32(0, filename.length);
    final cleartext = BytesBuilder(copy: false)
      ..add(length.buffer.asUint8List())
      ..add(filename)
      ..add(bytes);
    final result = _crypt(
      key,
      nonce,
      file,
      cleartext.takeBytes(),
      encrypt: true,
    );
    final container = BytesBuilder(copy: false)
      ..addByte(_version)
      ..add(nonce)
      ..add(result);
    final pending = File('${file.path}.tmp');
    await pending.writeAsBytes(container.takeBytes(), flush: true);
    return pending.rename(file.path);
  }

  Future<({String name, Uint8List bytes})> _readFile(
    Uint8List key,
    File file,
  ) async {
    final container = await file.readAsBytes();
    if (container.length <= 1 + _nonceSize || container.first != _version) {
      throw const FormatException('Invalid encrypted cache format');
    }
    final cleartext = _crypt(
      key,
      Uint8List.sublistView(container, 1, 1 + _nonceSize),
      file,
      Uint8List.sublistView(container, 1 + _nonceSize),
      encrypt: false,
    );
    final end = 4 + ByteData.sublistView(cleartext).getUint32(0);
    return (
      name: utf8.decode(Uint8List.sublistView(cleartext, 4, end)),
      bytes: Uint8List.sublistView(cleartext, end),
    );
  }

  Uint8List _crypt(
    Uint8List key,
    Uint8List nonce,
    File file,
    Uint8List input, {
    required bool encrypt,
  }) {
    final associatedData = Uint8List.fromList(
      utf8.encode('uni-download-v1:${path.basename(file.path)}'),
    );
    final cipher = GCMBlockCipher(AESEngine())
      ..init(
        encrypt,
        AEADParameters(KeyParameter(key), 128, nonce, associatedData),
      );
    return cipher.process(input);
  }
}

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:synchronized/synchronized.dart';

abstract final class PrivateKeys {
  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
  static final _lock = Lock();

  static const databaseKey = 'uni_objectbox_key_v1';
  static const draftDatabaseKey = 'uni_database_key_v1';
  static const filesKey = 'uni_download_key_v1';

  static Uint8List randomBytes(int size) {
    final random = Random.secure();
    return Uint8List.fromList(List.generate(size, (_) => random.nextInt(256)));
  }

  static Future<String> load(String key, {bool allowNew = true}) =>
      _lock.synchronized(() async {
        final stored = await _storage.read(key: key);
        if (stored != null) {
          return stored;
        }
        if (!allowNew) {
          throw StateError('The encryption key is unavailable');
        }
        final generated = base64Url.encode(randomBytes(32));
        await _storage.write(key: key, value: generated);
        return generated;
      });

  static Future<void> erase(String key) =>
      _lock.synchronized(() => _storage.delete(key: key));
}

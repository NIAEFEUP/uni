import 'dart:typed_data';

import 'package:objectbox/objectbox.dart';

/// Only the cache category and an authenticated ciphertext reach ObjectBox.
@Entity()
class EncryptedRecord {
  EncryptedRecord(this.category, this.payload);

  @Id()
  int id = 0;
  @Unique()
  String category;
  Uint8List payload;
}

import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;
import 'package:uni/controller/local_storage/local_data_lifetime.dart';
import 'package:uni/controller/local_storage/private_files.dart';
import 'package:uni/controller/networking/network_router.dart';
import 'package:uni/observability/telemetry.dart';
import 'package:uni/session/flows/base/session.dart';

/// Returns the downloaded bytes without keeping a plaintext copy of the file.
Future<Uint8List?> loadFileFromStorageOrRetrieveNew(
  String localFileName,
  String url,
  Session? session, {
  Map<String, String>? headers,
  int staleDays = 7,
  bool forceRetrieval = false,
}) => LocalDataLifetime.track(() async {
  final name = localFileName.replaceAll(RegExp(r'[/\\]'), '_');
  final files = PrivateFiles();
  ({Uint8List bytes, DateTime savedAt})? cached;
  try {
    cached = await files.read(name);
  } catch (error, stack) {
    Telemetry.report(Operation.cacheRead, error, stack);
  }
  if (cached != null &&
      !forceRetrieval &&
      DateTime.now().difference(cached.savedAt).inDays < staleDays) {
    return cached.bytes;
  }
  final http.Response response;
  try {
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity.contains(ConnectivityResult.none)) {
      return LocalDataLifetime.acceptsWrites ? cached?.bytes : null;
    }
    response = session == null
        ? await http.get(url.toUri(), headers: headers)
        : await NetworkRouter.getWithCookies(url, headers ?? {}, session);
  } on Exception {
    if (cached == null) {
      rethrow;
    }
    return LocalDataLifetime.acceptsWrites ? cached.bytes : null;
  }
  if (!LocalDataLifetime.acceptsWrites) {
    return null;
  }
  if (response.statusCode != 200) {
    return cached?.bytes;
  }
  try {
    await files.save(name, response.bodyBytes);
  } catch (error, stack) {
    Telemetry.report(Operation.downloadWrite, error, stack);
  }
  return LocalDataLifetime.acceptsWrites ? response.bodyBytes : null;
});

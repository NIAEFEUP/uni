import 'dart:async';

/// Fences results from a session that was removed while a fetch was running.
abstract final class LocalDataLifetime {
  static final _zoneKey = Object();
  static int _generation = 0;
  static Future<void>? _clearing;

  static bool get acceptsWrites =>
      _clearing == null &&
      (Zone.current[_zoneKey] ?? _generation) == _generation;

  static Future<T> track<T>(Future<T> Function() action) => runZoned(
    action,
    zoneValues: {_zoneKey: Zone.current[_zoneKey] ?? _generation},
  );

  static Future<void> erase(Future<void> Function() action) {
    final ongoing = _clearing;
    if (ongoing != null) {
      return ongoing;
    }
    _generation++;
    return _clearing = Future<void>.microtask(action).whenComplete(() {
      _clearing = null;
    });
  }
}

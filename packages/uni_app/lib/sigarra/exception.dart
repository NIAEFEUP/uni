import 'dart:io';

import 'package:http/http.dart' as http;

/// Thrown when SIGARRA is under maintenance.
///
/// This is intentionally not an `AuthenticationException`, because those cause
/// the user to be logged out when they happen during a session refresh.
class SigarraMaintenanceException implements Exception {
  const SigarraMaintenanceException();

  @override
  String toString() => 'SigarraMaintenanceException';
}

/// Throws a [SigarraMaintenanceException] if [response] indicates that SIGARRA
/// is under maintenance.
void checkSigarraMaintenance(http.Response response) {
  if (response.statusCode == HttpStatus.serviceUnavailable) {
    throw const SigarraMaintenanceException();
  }
}

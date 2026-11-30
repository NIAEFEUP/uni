enum AuthenticationExceptionType {
  internetError,
  wrongCredentials,
  expiredCredentials,
  other,
}

class AuthenticationException implements Exception {
  const AuthenticationException(
    this.message, [
    this.type = AuthenticationExceptionType.other,
    this.cause,
  ]);

  final String message;
  final AuthenticationExceptionType type;
  final Object? cause;

  @override
  String toString() => 'AuthenticationException($message, $type)';
}

/// An upstream exchange accepted a successful U.Porto sign-in but did not
/// provide a usable SIGARRA session response.
class SigarraExchangeFailure implements Exception {
  const SigarraExchangeFailure();
}

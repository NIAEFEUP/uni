import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:uni/session/exception.dart';
import 'package:uni/utils/uri.dart';

final _authUri = Uri(scheme: 'pt.up.fe.ni.uni', host: 'auth');

class UniAppLinks {
  final login = _AuthenticationAppLink(
    redirectUri: _authUri.replace(path: '/login'),
  );

  final logout = _AuthenticationAppLink(
    redirectUri: _authUri.replace(path: '/logout'),
  );
}

class _AuthenticationAppLink {
  _AuthenticationAppLink({required this.redirectUri});

  final _appLinks = AppLinks();
  final Uri redirectUri;

  StreamIterator<Uri>? _pending;

  Future<void> cancel() async => _pending?.cancel();

  Future<Uri> intercept(
    FutureOr<void> Function(Uri redirectUri) callback,
  ) async {
    final iterator = StreamIterator(
      _appLinks.uriLinkStream.where(
        (uri) => redirectUri == uri.stripQueryComponent(),
      ),
    );
    _pending = iterator;
    try {
      final result = iterator.moveNext();
      await callback(redirectUri);
      if (!await result) {
        throw const SignInCancelled();
      }
      return iterator.current;
    } finally {
      _pending = null;
      await iterator.cancel();
    }
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/controller/networking/network_router.dart';
import 'package:uni/model/entities/profile.dart';
import 'package:uni/model/providers/riverpod/profile_provider.dart';
import 'package:uni/model/providers/riverpod/session_provider.dart';
import 'package:uni/session/flows/base/initiator.dart';
import 'package:uni/session/flows/base/request.dart';
import 'package:uni/session/flows/base/session.dart';

import '../controller/exam_test_helpers.dart';

class _FakeLogin implements SessionInitiator, SessionRequest {
  @override
  SessionRequest initiate([http.Client? httpClient]) => this;

  @override
  Session perform([http.Client? httpClient]) => testSession(['feup']);
}

class _FakeProfileNotifier extends ProfileNotifier {
  /// Whether the session was already saved, each time the profile was loaded.
  static final sessionWasSaved = <bool>[];

  @override
  Future<Profile?> build() async {
    final session = await ref.read(sessionProvider.future);
    sessionWasSaved.add(await PreferencesController.isSessionPersistent());
    return session == null ? null : Profile();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PreferencesController.prefs = await SharedPreferences.getInstance();
    FlutterSecureStorage.setMockInitialValues({});
    _FakeProfileNotifier.sessionWasSaved.clear();
  });

  tearDown(() => NetworkRouter.authenticationController = null);

  test('loads the profile again after login', () async {
    final container = ProviderContainer(
      overrides: [profileProvider.overrideWith(_FakeProfileNotifier.new)],
    );
    addTearDown(container.dispose);

    // The app asks for the profile as soon as it opens, before the login.
    container.listen(profileProvider, (_, _) {});
    expect(await container.read(profileProvider.future), isNull);

    await container
        .read(sessionProvider.notifier)
        .login(_FakeLogin(), persistentSession: true);

    expect(await container.read(profileProvider.future), isNotNull);
    // The database only stores data if the session is saved first.
    expect(_FakeProfileNotifier.sessionWasSaved, [false, true]);
  });
}

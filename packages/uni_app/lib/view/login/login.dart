import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:logger/logger.dart';
import 'package:uni/app_links/uni_app_links.dart';
import 'package:uni/controller/networking/url_launcher.dart';
import 'package:uni/generated/l10n.dart';
import 'package:uni/model/providers/riverpod/session_provider.dart';
import 'package:uni/observability/telemetry.dart';
import 'package:uni/session/exception.dart';
import 'package:uni/session/flows/credentials/initiator.dart';
import 'package:uni/session/flows/federated/initiator.dart';
import 'package:uni/utils/constants.dart';
import 'package:uni/utils/navigation_items.dart';
import 'package:uni/view/home/widgets/exit_app_dialog.dart';
import 'package:uni/view/login/widgets/create_link.dart';
import 'package:uni/view/login/widgets/f_login_button.dart';
import 'package:uni/view/login/widgets/inputs.dart';
import 'package:uni/view/login/widgets/remember_me_checkbox.dart';
import 'package:uni/view/login/widgets/terms_and_conditions_button.dart';
import 'package:uni/view/profile/widgets/privacy_data_settings.dart';
import 'package:uni/view/widgets/toast_message.dart';
import 'package:uni/view/widgets/uni_action_dialog.dart';
import 'package:uni_ui/modal/modal.dart';
import 'package:uni_ui/theme.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginPageView extends ConsumerStatefulWidget {
  const LoginPageView({super.key});

  @override
  ConsumerState<LoginPageView> createState() => LoginPageViewState();
}

/// Manages the 'login section' view.
class LoginPageViewState extends ConsumerState<LoginPageView> {
  final usernameFocus = FocusNode();
  final passwordFocus = FocusNode();

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  var _keepSignedIn = true;
  var _obscurePasswordInput = true;
  var _loggingIn = false;
  final _appLinks = UniAppLinks();
  bool _waitingForRedirect = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    unawaited(_appLinks.login.cancel());
    usernameController.dispose();
    passwordController.dispose();
    usernameFocus.dispose();
    passwordFocus.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    super.dispose();
  }

  Future<void> _login() async {
    final sessionNotifier = ref.read(sessionProvider.notifier);

    if (!_loggingIn && _formKey.currentState!.validate()) {
      final user = usernameController.text.trim();
      final pass = passwordController.text.trim();

      try {
        setState(() {
          _loggingIn = true;
        });

        final initiator = CredentialsSessionInitiator(
          username: user,
          password: pass,
        );
        await sessionNotifier.login(
          initiator,
          persistentSession: _keepSignedIn,
        );

        if (mounted) {
          usernameController.clear();
          passwordController.clear();
          await Navigator.pushReplacementNamed(
            context,
            '/${NavigationItem.navIntroduction.route}',
          );
          setState(() {
            _loggingIn = false;
          });
        }
      } on AuthenticationException catch (err, st) {
        if (mounted) {
          setState(() {
            _loggingIn = false;
          });

          switch (err.type) {
            case AuthenticationExceptionType.expiredCredentials:
              _updatePasswordDialog();

            case AuthenticationExceptionType.internetError:
              unawaited(
                ToastMessage.warning(
                  context,
                  S.of(context).internet_status_exception,
                ),
              );

            case AuthenticationExceptionType.wrongCredentials:
              unawaited(
                ToastMessage.error(
                  context,
                  S.of(context).wrong_credentials_exception,
                ),
              );
            default:
              Logger().e('Sign-in failed', stackTrace: st);
              unawaited(
                ToastMessage.error(context, S.of(context).failed_login),
              );
          }
        } else {
          // Not mounted: log and capture the error but avoid UI calls
          Logger().e('Sign-in failed', stackTrace: st);
        }
      }
      // Handles other unexpected exceptions
      catch (err, st) {
        if (mounted) {
          setState(() {
            _loggingIn = false;
          });
          Logger().e('Sign-in failed', stackTrace: st);
          unawaited(ToastMessage.error(context, S.of(context).failed_login));
        } else {
          // Not mounted: log and capture, avoid UI calls
          Logger().e('Sign-in failed', stackTrace: st);
        }
      }
    }
  }

  Future<void> _falogin() async {
    final sessionNotifier = ref.read(sessionProvider.notifier);

    if (_loggingIn) {
      return;
    }
    setState(() => _loggingIn = true);
    try {
      await Telemetry.measure(
        Operation.federatedLogin,
        () => sessionNotifier.login(
          FederatedSessionInitiator(
            clientId: clientId,
            realm: Uri.parse(realm),
            performAuthentication: (flow) async {
              if (!mounted) {
                throw const SignInCancelled();
              }
              setState(() => _waitingForRedirect = true);
              final data = await _appLinks.login.intercept((redirectUri) async {
                flow.redirectUri = redirectUri;
                if (!await launchUrl(flow.authenticationUri)) {
                  throw StateError('Could not open sign-in');
                }
              });

              if (mounted) {
                setState(() => _waitingForRedirect = false);
              }
              await closeInAppWebView();

              return data;
            },
          ),
          persistentSession: _keepSignedIn,
        ),
      );

      if (mounted) {
        await Navigator.pushReplacementNamed(
          context,
          '/${NavigationItem.navIntroduction.route}',
        );
      }
    } on SignInCancelled {
      await closeInAppWebView();
    } catch (err, st) {
      await closeInAppWebView();
      if (mounted) {
        Logger().e(S.of(context).fail_to_authenticate);
        unawaited(
          ToastMessage.error(context, S.of(context).fail_to_authenticate),
        );
      } else {
        Logger().e('Sign-in failed', stackTrace: st);
      }
    } finally {
      if (mounted) {
        setState(() {
          _waitingForRedirect = false;
          _loggingIn = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    return Theme(
      data: Theme.of(context),
      child: Builder(
        builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppSystemOverlayStyles.base.copyWith(
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
            systemNavigationBarIconBrightness: Brightness.light,
          ),
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: const Color(0xFF280709),
            body: BackButtonExitWrapper(
              child: Stack(
                children: [
                  Center(
                    child: Align(
                      alignment: const Alignment(0, -0.4),
                      child: Hero(
                        tag: 'logo',
                        flightShuttleBuilder:
                            (
                              flightContext,
                              animation,
                              flightDirection,
                              fromHeroContext,
                              toHeroContext,
                            ) {
                              return ScaleTransition(
                                scale: animation.drive(
                                  Tween<double>(
                                    begin: 1,
                                    end: 1,
                                  ).chain(CurveTween(curve: Curves.easeInOut)),
                                ),
                                child: SvgPicture.asset(
                                  'assets/images/logo_dark.svg',
                                  width: 90,
                                  height: 90,
                                  colorFilter: const ColorFilter.mode(
                                    Color(0xFFFFF5F3),
                                    BlendMode.srcIn,
                                  ),
                                ),
                              );
                            },
                        child: SvgPicture.asset(
                          'assets/images/logo_dark.svg',
                          width: 90,
                          height: 90,
                          colorFilter: const ColorFilter.mode(
                            Color(0xFFFFF5F3),
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(-0.95, -1),
                        colors: [Color(0x705F171D), Color(0x02511515)],
                        stops: [0, 1],
                      ),
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(0.1, 0.95),
                        radius: 0.3,
                        colors: [Color(0x705F171D), Color(0x02511515)],
                        stops: [0, 1],
                      ),
                    ),
                  ),
                  if (_loggingIn)
                    Align(
                      alignment: const Alignment(0, 0.35),
                      child: CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  if (_waitingForRedirect)
                    Align(
                      alignment: const Alignment(0, 0.51),
                      child: TextButton(
                        onPressed: _appLinks.login.cancel,
                        child: Text(S.of(context).cancel),
                      ),
                    ),
                  if (!_loggingIn)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.of(context).size.width / 14,
                      ),
                      child: Align(
                        alignment: const Alignment(0, 0.35),
                        child: FLoginButton(onPressed: _falogin),
                      ),
                    ),
                  if (!_loggingIn)
                    Align(
                      alignment: const Alignment(0, 0.51),
                      child: RememberMeCheckBox(
                        keepSignedIn: _keepSignedIn,
                        onToggle: () {
                          setState(() {
                            _keepSignedIn = !_keepSignedIn;
                          });
                        },
                        padding: const EdgeInsets.symmetric(horizontal: 37),
                        theme: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  Align(
                    alignment: const Alignment(0, 0.58),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 35),
                      child: LinkWidget(
                        textStart: S.of(context).try_different_login,
                        textEnd: S.of(context).login_with_credentials,
                        recognizer: TapGestureRecognizer()
                          ..onTap = _loggingIn ? null : _showAlternativeLogin,
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, 0.65),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 35),
                      child: LinkWidget(
                        textStart: S.of(context).spotted_an_error,
                        textEnd: S.of(context).report_bug,
                        recognizer: TapGestureRecognizer()..onTap = _reportABug,
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, 0.88),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const TermsAndConditionsButton(),
                        TextButton(
                          onPressed: _showPrivacySettings,
                          child: Text(S.of(context).privacy_settings),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showPrivacySettings() => showDialog<void>(
    context: context,
    builder: (context) => UniActionDialog(
      title: S.of(context).privacy_settings,
      content: const PrivacyDataSettings(),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    ),
  );

  Future<void> _showAlternativeLogin() {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (_) {
        return ModalDialog(
          children: [
            Text(
              S.of(context).login_with_credentials,
              style: Theme.of(context).textTheme.headlineLarge,
              textAlign: TextAlign.center,
            ),
            StatefulBuilder(
              builder: (context, setState) {
                return SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        createUsernameInput(
                          context,
                          usernameController,
                          usernameFocus,
                          passwordFocus,
                        ),
                        const SizedBox(height: 8),
                        createPasswordInput(
                          context,
                          passwordController,
                          passwordFocus,
                          () {
                            setState(() {
                              _obscurePasswordInput = !_obscurePasswordInput;
                            });
                          },
                          _login,
                          obscurePasswordInput: _obscurePasswordInput,
                        ),
                        const SizedBox(height: 15),
                        RememberMeCheckBox(
                          keepSignedIn: _keepSignedIn,
                          onToggle: () {
                            setState(() {
                              _keepSignedIn = !_keepSignedIn;
                            });
                          },
                          textColor: Theme.of(
                            context,
                          ).colorScheme.onSurfaceVariant,
                          padding: EdgeInsets.zero,
                          theme: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSecondary,
                              ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    S.of(context).cancel,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () {
                    _login();
                    if (_formKey.currentState!.validate()) {
                      Navigator.of(context).pop();
                    }
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.onSecondary,
                  ),
                  child: Text(
                    S.of(context).login,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _reportABug() async {
    await Navigator.pushNamed(context, '/${NavigationItem.navBugreport.route}');
  }

  void _updatePasswordDialog() {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(S.of(context).expired_password),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                S.of(context).pass_change_request,
                textAlign: TextAlign.start,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  S.of(context).change_prompt,
                  textAlign: TextAlign.start,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text(S.of(context).cancel),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              child: Text(S.of(context).change),
              onPressed: () =>
                  launchUrlWithToast(context, 'https://self-id.up.pt/password'),
            ),
          ],
        );
      },
    );
  }
}

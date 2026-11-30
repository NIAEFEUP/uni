import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/controller/privacy/policy_configuration.dart';

/// Returns the content of the Terms and Conditions file for the given
/// [languageCode] ('en' or 'pt'). Falls back to English if not found.
Future<String> fetchTermsAndConditions([String languageCode = 'en']) {
  final suffix = languageCode == 'pt' ? 'PT' : 'EN';
  return rootBundle.loadString('assets/text/TermsAndConditions$suffix.md');
}

/// Returns a combined string of all Terms and Conditions files (EN + PT),
/// used for hashing to detect any change across languages.
Future<String> _fetchAllTermsAndConditions() async {
  final en = await rootBundle.loadString('assets/text/TermsAndConditionsEN.md');
  final pt = await rootBundle.loadString('assets/text/TermsAndConditionsPT.md');
  return en + pt;
}

/// Checks if the current Terms and Conditions have been accepted by the user,
/// by fetching the current terms, hashing them and comparing
/// with the stored hash.
/// Sets the acceptance to false if the terms have changed,
/// or true if they haven't.
/// Returns the updated value.
Future<bool> updateTermsAndConditionsAcceptancePreference() async {
  final hash = PreferencesController.getTermsAndConditionHash();
  if (uniTermsVersion.isNotEmpty && uniTermsUrl.isNotEmpty) {
    return hash == uniTermsVersion &&
        PreferencesController.areTermsAndConditionsAccepted();
  }
  final termsAndConditions = await _fetchAllTermsAndConditions();
  final currentHash = md5.convert(utf8.encode(termsAndConditions)).toString();

  if (hash == null) {
    await PreferencesController.setTermsAndConditionsAcceptance(
      areAccepted: true,
    );
    await PreferencesController.setTermsAndConditionHash(currentHash);
    return true;
  }

  if (currentHash != hash) {
    await PreferencesController.setTermsAndConditionsAcceptance(
      areAccepted: false,
    );
    await PreferencesController.setTermsAndConditionHash(currentHash);
    return false;
  }

  await PreferencesController.setTermsAndConditionsAcceptance(
    areAccepted: true,
  );
  return true;
}

/// Accepts the current Terms and Conditions.
Future<void> acceptTermsAndConditions() async {
  final termsAndConditions = await _fetchAllTermsAndConditions();
  final currentHash = md5.convert(utf8.encode(termsAndConditions)).toString();
  await PreferencesController.setTermsAndConditionHash(
    uniTermsVersion.isNotEmpty && uniTermsUrl.isNotEmpty
        ? uniTermsVersion
        : currentHash,
  );
  await PreferencesController.setTermsAndConditionsAcceptance(
    areAccepted: true,
  );
}

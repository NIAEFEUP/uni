import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:synchronized/synchronized.dart';
import 'package:uni/controller/local_storage/local_data_lifetime.dart';
import 'package:uni/model/entities/app_locale.dart';
import 'package:uni/model/entities/exam.dart';
import 'package:uni/session/flows/base/session.dart';
import 'package:uni/utils/favorite_widget_type.dart';

/// Manages the app's Shared Preferences.
///
/// This database stores the user's student number, password and favorite
/// widgets.
class PreferencesController {
  static late SharedPreferences prefs;

  static const _version = 'preferences_version';
  static const _lastUpdateTimeKeySuffix = '_last_update_time';
  static const _userSession = 'user_session';
  static const _localDataEpoch = 'local_data_epoch';
  static const _resetPending = 'local_data_reset_pending';
  static const _termsAndConditions = 'terms_and_conditions';
  static const _areTermsAndConditionsAcceptedKey = 'is_t&c_accepted';
  static const _pedagogicalSurveysDismissedKey =
      'pedagogical_surveys_dismissed';
  static const _pedagogicalSurveysShowDialogKey =
      'pedagogical_surveys_show_dialog';
  static const _tuitionNotificationsToggleKey = 'tuition_notification_toogle';
  static const _telemetryConsentKey = 'telemetry_consent_v1';
  static const _themeMode = 'theme_mode';
  static const _locale = 'app_locale';
  static const _lastCacheCleanUpDate = 'last_clean';
  static const _favoriteCards = 'favorite_cards';
  static final List<FavoriteWidgetType> _homeDefaultcards = [
    FavoriteWidgetType.schedule,
    FavoriteWidgetType.exams,
  ];
  static const _hiddenExams = 'hidden_exams';
  static const _favoriteRestaurants = 'favorite_restaurants';
  static const _filteredExamsTypes = 'filtered_exam_types';
  static final List<String> _defaultFilteredExamTypes = Exam.displayedTypes;
  static const _semesterValue = 'semester_value';
  static const _schoolYearValue = 'school_year_value';
  static const _serviceCardsIsGrid = 'service_cards_is_grid';
  static const _selectedDishType = 'selected_dish_type';
  static const _selectedDishTypes = 'selected_dish_types';
  static final _defaultSelectedDishes = <String>{
    'meat_dishes',
    'fish_dishes',
    'vegetarian_dishes',
    'soups',
    'salads',
    'diet_dishes',
    'dishes_of_the_day',
  };
  static const _isFavoriteRestaurantsFilterOn =
      'is_favorite_restaurant_filter_on';
  static const _selectedCampusFilter = 'selected_campus';
  static const _isRestaurantReminderDismissed =
      'is_restaurant_reminder_dismissed';
  static const _selectedAccountFaculty = 'selected_account_faculty';

  static final _statsToggleStreamController =
      StreamController<bool>.broadcast();
  static final onStatsToggle = _statsToggleStreamController.stream;

  static final _hiddenExamsChangeStreamController =
      StreamController<List<String>>.broadcast();
  static final onHiddenExamsChange = _hiddenExamsChangeStreamController.stream;

  static int getPreferencesVersion() {
    return prefs.getInt(_version) ?? 1;
  }

  static Future<bool> setPreferencesVersion(int newVersion) {
    return prefs.setInt(_version, newVersion);
  }

  /// Returns the last time the data with given key was updated.
  static DateTime? getLastDataClassUpdateTime(String dataKey) {
    final lastUpdateTime = prefs.getString(dataKey + _lastUpdateTimeKeySuffix);
    return lastUpdateTime != null ? DateTime.parse(lastUpdateTime) : null;
  }

  /// Sets the last time the data with given key was updated.
  static Future<void> setLastDataClassUpdateTime(
    String dataKey,
    DateTime dateTime,
  ) async {
    if (!LocalDataLifetime.acceptsWrites) {
      return;
    }
    await prefs.setString(
      dataKey + _lastUpdateTimeKeySuffix,
      dateTime.toString(),
    );
  }

  static Future<void> clearMapCache() async {
    await prefs.remove('FacultyLocationsNotifier$_lastUpdateTimeKeySuffix');
    await prefs.remove('IndoorFloorPlansNotifier$_lastUpdateTimeKeySuffix');
  }

  /// Saves the user's student number, password and faculties.
  static const _secureStorage = FlutterSecureStorage();
  static final _sessionLock = Lock();
  static Future<void> saveSession(Session session) =>
      _sessionLock.synchronized(() async {
        if (!LocalDataLifetime.acceptsWrites) {
          return;
        }
        await _secureStorage.write(
          key: _userSession,
          value: jsonEncode(session.toJson()),
        );
      });

  static Future<Session?> getSavedSession() async {
    String? value;

    try {
      value = await _secureStorage.read(key: _userSession);
    } catch (err) {
      return null;
    }

    if (value == null) {
      return null;
    }

    final json = jsonDecode(value) as Map<String, dynamic>;
    return Session.fromJson(json);
  }

  static Future<bool> isSessionPersistent() {
    return _secureStorage.containsKey(key: _userSession);
  }

  /// Sets whether or not the Terms and Conditions have been accepted.
  static Future<void> setTermsAndConditionsAcceptance({
    required bool areAccepted,
  }) async {
    await prefs.setBool(_areTermsAndConditionsAcceptedKey, areAccepted);
  }

  /// Returns whether or not the Terms and Conditions have been accepted.
  static bool areTermsAndConditionsAccepted() {
    return prefs.getBool(_areTermsAndConditionsAcceptedKey) ?? false;
  }

  /// Sets whether or not the Pedagogical Surveys have been dismissed.
  static Future<void> setPedagogicalSurveysDismissed({
    required bool dismissed,
  }) async {
    await prefs.setBool(_pedagogicalSurveysDismissedKey, dismissed);
  }

  /// Returns whether or not the Pedagogical Surveys have been dismissed.
  static bool isPedagogicalSurveysDismissed() {
    return prefs.getBool(_pedagogicalSurveysDismissedKey) ?? false;
  }

  /// Sets whether or not the Pedagogical Surveys dialog should be shown.
  static Future<void> setPedagogicalSurveysShowDialog({
    required bool show,
  }) async {
    await prefs.setBool(_pedagogicalSurveysShowDialogKey, show);
  }

  /// Returns whether or not the Pedagogical Surveys dialog should be shown.
  static bool shouldShowPedagogicalSurveysDialog() {
    return prefs.getBool(_pedagogicalSurveysShowDialogKey) ?? false;
  }

  /// Returns the hash of the last Terms and Conditions that have
  /// been accepted by the user.
  static String? getTermsAndConditionHash() {
    return prefs.getString(_termsAndConditions);
  }

  /// Sets the hash of the Terms and Conditions that have been accepted
  /// by the user.
  static Future<bool> setTermsAndConditionHash(String hashed) {
    return prefs.setString(_termsAndConditions, hashed);
  }

  /// Gets current used theme mode.
  static ThemeMode getThemeMode() {
    return ThemeMode.values[prefs.getInt(_themeMode) ?? ThemeMode.system.index];
  }

  /// Set new app theme mode.
  static Future<bool> setThemeMode(ThemeMode thmMode) {
    return prefs.setInt(_themeMode, thmMode.index);
  }

  /// Set app next theme mode.
  static Future<bool> setNextThemeMode() {
    final themeIndex = getThemeMode().index;
    return prefs.setInt(_themeMode, (themeIndex + 1) % 3);
  }

  static Future<void> setLocale(AppLocale appLocale) async {
    await prefs.setString(_locale, appLocale.name);
  }

  static AppLocale getLocale() {
    final appLocale =
        prefs.getString(_locale) ?? Platform.localeName.substring(0, 2);

    return AppLocale.values.firstWhere(
      (e) => e.toString() == 'AppLocale.$appLocale',
      orElse: () => AppLocale.en,
    );
  }

  static Future<void> setLastCleanUpDate(DateTime date) async {
    await prefs.setString(_lastCacheCleanUpDate, date.toString());
  }

  static DateTime getLastCleanUpDate() {
    final date = prefs.getString(_lastCacheCleanUpDate);
    return DateTime.tryParse(date ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }

  static Future<void> removeSavedSession() =>
      _sessionLock.synchronized(() => _secureStorage.delete(key: _userSession));

  static bool get localDataResetPending =>
      prefs.getBool(_resetPending) ?? false;

  static Future<int> readLocalDataEpoch() async {
    await prefs.reload();
    return prefs.getInt(_localDataEpoch) ?? 0;
  }

  static Future<void> beginLocalDataReset() async {
    final epoch = await readLocalDataEpoch();
    if (!await prefs.setBool(_resetPending, true) ||
        !await prefs.setInt(_localDataEpoch, epoch + 1)) {
      throw StateError('Could not record data reset');
    }
  }

  static Future<void> clearLocalPreferences() async {
    for (final key in prefs.getKeys()) {
      if (key != _localDataEpoch && key != _resetPending) {
        if (!await prefs.remove(key)) {
          throw StateError('Could not clear local preference');
        }
      }
    }
  }

  static Future<void> finishLocalDataReset() async {
    await prefs.remove(_resetPending);
  }

  static Map<String, Object?> exportPreferences() => {
    for (final key in const [
      _areTermsAndConditionsAcceptedKey,
      _termsAndConditions,
      _pedagogicalSurveysDismissedKey,
      _pedagogicalSurveysShowDialogKey,
      _tuitionNotificationsToggleKey,
      _telemetryConsentKey,
      _themeMode,
      _locale,
      _favoriteCards,
      _hiddenExams,
      _favoriteRestaurants,
      _filteredExamsTypes,
      _semesterValue,
      _schoolYearValue,
      _serviceCardsIsGrid,
      _selectedDishType,
      _selectedDishTypes,
      _isFavoriteRestaurantsFilterOn,
      _selectedCampusFilter,
      _isRestaurantReminderDismissed,
      _selectedAccountFaculty,
    ])
      if (prefs.containsKey(key)) key: prefs.get(key),
  };

  static Map<String, Object?> exportRetrievalTimes() => {
    for (final key in prefs.getKeys())
      if (key.endsWith(_lastUpdateTimeKeySuffix))
        key.substring(0, key.length - _lastUpdateTimeKeySuffix.length): prefs
            .getString(key),
  };

  static Future<void> setDefaultCards() async {
    await prefs.setStringList(
      _favoriteCards,
      _homeDefaultcards.map((elem) => elem.name).toList(),
    );
  }

  static Future<void> saveFavoriteCards(
    List<FavoriteWidgetType> newFavorites,
  ) async {
    await prefs.setStringList(
      _favoriteCards,
      newFavorites
          .fold(<FavoriteWidgetType>[], (toStore, widgetType) {
            if (!toStore.contains(widgetType)) {
              toStore.add(widgetType);
            }

            return toStore;
          })
          .map((elem) => elem.name)
          .toList(),
    );
  }

  static List<FavoriteWidgetType> getFavoriteCards() {
    final storedFavorites = prefs.getStringList(_favoriteCards);

    if (storedFavorites == null) {
      return _homeDefaultcards;
    }

    return storedFavorites
        .map(
          (elem) => FavoriteWidgetType.values.firstWhere((e) => e.name == elem),
        )
        .toList();
  }

  static Future<void> saveFavoriteRestaurants(
    List<String> newFavoriteRestaurants,
  ) async {
    await prefs.setStringList(_favoriteRestaurants, newFavoriteRestaurants);
  }

  static List<String> getFavoriteRestaurants() {
    final storedFavoriteRestaurants =
        prefs.getStringList(_favoriteRestaurants) ?? [];
    return storedFavoriteRestaurants;
  }

  static Future<void> saveHiddenExams(List<String> newHiddenExams) async {
    await prefs.setStringList(_hiddenExams, newHiddenExams);
    _hiddenExamsChangeStreamController.add(newHiddenExams);
  }

  static List<String> getHiddenExams() {
    final storedHiddenExam = prefs.getStringList(_hiddenExams) ?? [];
    return storedHiddenExam;
  }

  /// Replaces the user's exam filter settings with [newFilteredExamTypes].
  static Future<void> saveFilteredExams(
    Map<String, bool> newFilteredExamTypes,
  ) async {
    final newTypes = newFilteredExamTypes.keys
        .where((type) => newFilteredExamTypes[type] ?? false)
        .toList();
    await prefs.setStringList(_filteredExamsTypes, newTypes);
  }

  /// Returns the user's exam filter settings.
  static Map<String, bool> getFilteredExams() {
    final storedFilteredExamTypes = prefs.getStringList(_filteredExamsTypes);

    if (storedFilteredExamTypes == null) {
      return Map.fromIterable(_defaultFilteredExamTypes, value: (type) => true);
    }
    return Map.fromIterable(
      _defaultFilteredExamTypes,
      value: storedFilteredExamTypes.contains,
    );
  }

  static bool getTuitionNotificationToggle() {
    return prefs.getBool(_tuitionNotificationsToggleKey) ?? true;
  }

  static Future<void> setTuitionNotificationToggle({
    required bool value,
  }) async {
    await prefs.setBool(_tuitionNotificationsToggleKey, value);
  }

  static bool getUsageStatsToggle() {
    return !localDataResetPending &&
        (prefs.getBool(_telemetryConsentKey) ?? false);
  }

  static int get telemetryGrant => prefs.getInt('telemetry_grant') ?? 0;

  static Future<bool> reloadTelemetryConsent() async {
    await prefs.reload();
    return getUsageStatsToggle();
  }

  static Future<void> setUsageStatsToggle({required bool value}) async {
    if (value &&
        !getUsageStatsToggle() &&
        !await prefs.setInt(
          'telemetry_grant',
          DateTime.now().microsecondsSinceEpoch,
        )) {
      throw StateError('Could not save telemetry grant');
    }
    if (!await prefs.setBool(_telemetryConsentKey, value)) {
      throw StateError('Could not save telemetry consent');
    }
    _statsToggleStreamController.add(value);
  }

  static Future<void> setSemesterValue(String? value) async {
    await prefs.setString(_semesterValue, value ?? '');
    if (value == null) {
      await prefs.remove(_semesterValue);
    }
  }

  static String? getSemesterValue() {
    return prefs.getString(_semesterValue);
  }

  static Future<void> setSchoolYearValue(String? value) async {
    await prefs.setString(_schoolYearValue, value ?? '');
    if (value == null) {
      await prefs.remove(_schoolYearValue);
    }
  }

  static String? getSchoolYearValue() {
    return prefs.getString(_schoolYearValue);
  }

  static Future<void> setServiceCardsIsGrid(bool value) async {
    await prefs.setBool(_serviceCardsIsGrid, value);
  }

  static bool getServiceCardsIsGrid() {
    return prefs.getBool(_serviceCardsIsGrid) ?? true;
  }

  static Future<void> setSelectedDishTypes(Set<String> values) async {
    await prefs.setStringList(_selectedDishTypes, values.toList());
  }

  static Set<String> getSelectedDishTypes() {
    final stored = prefs.getStringList(_selectedDishTypes);
    if (stored == null) {
      return _defaultSelectedDishes;
    }
    return stored.toSet();
  }

  static Future<void> setIsFavoriteRestaurantsFilterOn(bool? value) async {
    await prefs.setBool(_isFavoriteRestaurantsFilterOn, value ?? false);
    if (value == null) {
      await prefs.remove(_selectedDishType);
    }
  }

  static bool? getIsFavoriteRestaurantsFilterOn() {
    return prefs.getBool(_isFavoriteRestaurantsFilterOn);
  }

  static Future<void> setSelectedCampus(int value) async {
    await prefs.setInt(_selectedCampusFilter, value);
  }

  static int? getSelectedCampus() {
    return prefs.getInt(_selectedCampusFilter);
  }

  static Future<void> setRestaurantReminderDismissed(bool isDismissed) async {
    await prefs.setBool(_isRestaurantReminderDismissed, isDismissed);
  }

  static bool isRestaurantReminderDismissed() {
    return prefs.getBool(_isRestaurantReminderDismissed) ?? false;
  }

  static Future<void> setSelectedAccountFaculty(String? value) async {
    if (value == null) {
      await prefs.remove(_selectedAccountFaculty);
    } else {
      await prefs.setString(_selectedAccountFaculty, value);
    }
  }

  static String? getSelectedAccountFaculty() {
    return prefs.getString(_selectedAccountFaculty);
  }
}

// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Do you really want to exit?`
  String get exit_confirm {
    return Intl.message(
      'Do you really want to exit?',
      name: 'exit_confirm',
      desc: '',
      args: [],
    );
  }

  /// `No`
  String get no {
    return Intl.message('No', name: 'no', desc: '', args: []);
  }

  /// `Yes`
  String get yes {
    return Intl.message('Yes', name: 'yes', desc: '', args: []);
  }

  /// `About us`
  String get about {
    return Intl.message('About us', name: 'about', desc: '', args: []);
  }

  /// `Language`
  String get language {
    return Intl.message('Language', name: 'language', desc: '', args: []);
  }

  /// `Theme`
  String get theme {
    return Intl.message('Theme', name: 'theme', desc: '', args: []);
  }

  /// `Notifications`
  String get notifications {
    return Intl.message(
      'Notifications',
      name: 'notifications',
      desc: '',
      args: [],
    );
  }

  /// `Academic services`
  String get academic_services {
    return Intl.message(
      'Academic services',
      name: 'academic_services',
      desc: '',
      args: [],
    );
  }

  /// `Accept`
  String get accept {
    return Intl.message('Accept', name: 'accept', desc: '', args: []);
  }

  /// `Checking account`
  String get account_card_title {
    return Intl.message(
      'Checking account',
      name: 'account_card_title',
      desc: '',
      args: [],
    );
  }

  /// `Add`
  String get add {
    return Intl.message('Add', name: 'add', desc: '', args: []);
  }

  /// `Add quota`
  String get add_quota {
    return Intl.message('Add quota', name: 'add_quota', desc: '', args: []);
  }

  /// `Add widget`
  String get add_widget {
    return Intl.message('Add widget', name: 'add_widget', desc: '', args: []);
  }

  /// `Add restaurants`
  String get add_restaurants {
    return Intl.message(
      'Add restaurants',
      name: 'add_restaurants',
      desc: '',
      args: [],
    );
  }

  /// `By entering you agree with these`
  String get agree_terms {
    return Intl.message(
      'By entering you agree with these',
      name: 'agree_terms',
      desc: '',
      args: [],
    );
  }

  /// `All available widgets have already been added to your personal area!`
  String get all_widgets_added {
    return Intl.message(
      'All available widgets have already been added to your personal area!',
      name: 'all_widgets_added',
      desc: '',
      args: [],
    );
  }

  /// `Select at least one college`
  String get at_least_one_college {
    return Intl.message(
      'Select at least one college',
      name: 'at_least_one_college',
      desc: '',
      args: [],
    );
  }

  /// `Available amount`
  String get available_amount {
    return Intl.message(
      'Available amount',
      name: 'available_amount',
      desc: '',
      args: [],
    );
  }

  /// `Average`
  String get average {
    return Intl.message('Average', name: 'average', desc: '', args: []);
  }

  /// `We collect anonymous usage data to help improve your experience. You can opt out anytime in the settings.`
  String get banner_info {
    return Intl.message(
      'We collect anonymous usage data to help improve your experience. You can opt out anytime in the settings.',
      name: 'banner_info',
      desc: '',
      args: [],
    );
  }

  /// `Balance`
  String get balance {
    return Intl.message('Balance', name: 'balance', desc: '', args: []);
  }

  /// `Bibliography`
  String get bibliography {
    return Intl.message(
      'Bibliography',
      name: 'bibliography',
      desc: '',
      args: [],
    );
  }

  /// `Breakfast`
  String get breakfast {
    return Intl.message('Breakfast', name: 'breakfast', desc: '', args: []);
  }

  /// `Did you find any bugs in the application?\nDo you have any suggestions for the app?\nTell us so we can improve!`
  String get bs_description {
    return Intl.message(
      'Did you find any bugs in the application?\nDo you have any suggestions for the app?\nTell us so we can improve!',
      name: 'bs_description',
      desc: '',
      args: [],
    );
  }

  /// `Bug found, how to reproduce it, etc.`
  String get bug_description {
    return Intl.message(
      'Bug found, how to reproduce it, etc.',
      name: 'bug_description',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `Apply`
  String get apply {
    return Intl.message('Apply', name: 'apply', desc: '', args: []);
  }

  /// `Change`
  String get change {
    return Intl.message('Change', name: 'change', desc: '', args: []);
  }

  /// `Change password`
  String get change_password {
    return Intl.message(
      'Change password',
      name: 'change_password',
      desc: '',
      args: [],
    );
  }

  /// `Do you want to change the password?`
  String get change_prompt {
    return Intl.message(
      'Do you want to change the password?',
      name: 'change_prompt',
      desc: '',
      args: [],
    );
  }

  /// `Check your internet connection`
  String get check_internet {
    return Intl.message(
      'Check your internet connection',
      name: 'check_internet',
      desc: '',
      args: [],
    );
  }

  /// `Classes`
  String get course_class {
    return Intl.message('Classes', name: 'course_class', desc: '', args: []);
  }

  /// `Class Registration`
  String get class_registration {
    return Intl.message(
      'Class Registration',
      name: 'class_registration',
      desc: '',
      args: [],
    );
  }

  /// `College: `
  String get college {
    return Intl.message('College: ', name: 'college', desc: '', args: []);
  }

  /// `select your college(s)`
  String get college_select {
    return Intl.message(
      'select your college(s)',
      name: 'college_select',
      desc: '',
      args: [],
    );
  }

  /// `Done`
  String get conclude {
    return Intl.message('Done', name: 'conclude', desc: '', args: []);
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `I agree to send the content I select to Sentry for NIFEUP to review.`
  String get consent {
    return Intl.message(
      'I agree to send the content I select to Sentry for NIFEUP to review.',
      name: 'consent',
      desc: '',
      args: [],
    );
  }

  /// `Contact (optional)`
  String get contact {
    return Intl.message(
      'Contact (optional)',
      name: 'contact',
      desc: '',
      args: [],
    );
  }

  /// `Contacts`
  String get contacts {
    return Intl.message('Contacts', name: 'contacts', desc: '', args: []);
  }

  /// `Copy center`
  String get copy_center {
    return Intl.message('Copy center', name: 'copy_center', desc: '', args: []);
  }

  /// `Floor -1 of building B | AEFEUP building`
  String get copy_center_building {
    return Intl.message(
      'Floor -1 of building B | AEFEUP building',
      name: 'copy_center_building',
      desc: '',
      args: [],
    );
  }

  /// `Info`
  String get course_info {
    return Intl.message('Info', name: 'course_info', desc: '', args: []);
  }

  /// `Current state: `
  String get current_state {
    return Intl.message(
      'Current state: ',
      name: 'current_state',
      desc: '',
      args: [],
    );
  }

  /// `Current academic year: `
  String get current_year {
    return Intl.message(
      'Current academic year: ',
      name: 'current_year',
      desc: '',
      args: [],
    );
  }

  /// `Decrement 1,00€`
  String get decrement {
    return Intl.message(
      'Decrement 1,00€',
      name: 'decrement',
      desc: '',
      args: [],
    );
  }

  /// `Description`
  String get description {
    return Intl.message('Description', name: 'description', desc: '', args: []);
  }

  /// `Email where you want to be contacted`
  String get desired_email {
    return Intl.message(
      'Email where you want to be contacted',
      name: 'desired_email',
      desc: '',
      args: [],
    );
  }

  /// `Dinner`
  String get dinner {
    return Intl.message('Dinner', name: 'dinner', desc: '', args: []);
  }

  /// `D. Beatriz's stationery store`
  String get dona_bia {
    return Intl.message(
      'D. Beatriz\'s stationery store',
      name: 'dona_bia',
      desc: '',
      args: [],
    );
  }

  /// `Floor -1 of building B (B-142)`
  String get dona_bia_building {
    return Intl.message(
      'Floor -1 of building B (B-142)',
      name: 'dona_bia_building',
      desc: '',
      args: [],
    );
  }

  /// `Don't show again`
  String get dont_show_again {
    return Intl.message(
      'Don\'t show again',
      name: 'dont_show_again',
      desc: '',
      args: [],
    );
  }

  /// `ECTS performed: `
  String get ects {
    return Intl.message('ECTS performed: ', name: 'ects', desc: '', args: []);
  }

  /// `Edit`
  String get edit_off {
    return Intl.message('Edit', name: 'edit_off', desc: '', args: []);
  }

  /// `Finish editing`
  String get edit_on {
    return Intl.message('Finish editing', name: 'edit_on', desc: '', args: []);
  }

  /// `Please fill in this field`
  String get empty_text {
    return Intl.message(
      'Please fill in this field',
      name: 'empty_text',
      desc: '',
      args: [],
    );
  }

  /// `Evaluation`
  String get evaluation {
    return Intl.message('Evaluation', name: 'evaluation', desc: '', args: []);
  }

  /// `Eligibility for exams`
  String get frequency {
    return Intl.message(
      'Eligibility for exams',
      name: 'frequency',
      desc: '',
      args: [],
    );
  }

  /// `Exams Filter Settings`
  String get exams_filter {
    return Intl.message(
      'Exams Filter Settings',
      name: 'exams_filter',
      desc: '',
      args: [],
    );
  }

  /// `Your password has expired`
  String get expired_password {
    return Intl.message(
      'Your password has expired',
      name: 'expired_password',
      desc: '',
      args: [],
    );
  }

  /// `Login failed`
  String get failed_login {
    return Intl.message(
      'Login failed',
      name: 'failed_login',
      desc: '',
      args: [],
    );
  }

  /// `Deadline`
  String get fee_date {
    return Intl.message('Deadline', name: 'fee_date', desc: '', args: []);
  }

  /// `Fee deadline`
  String get fee_notification {
    return Intl.message(
      'Fee deadline',
      name: 'fee_notification',
      desc: '',
      args: [],
    );
  }

  /// `Report an issue or suggest an improvement`
  String get feedback_description {
    return Intl.message(
      'Report an issue or suggest an improvement',
      name: 'feedback_description',
      desc: '',
      args: [],
    );
  }

  /// `Year of first registration: `
  String get first_year_registration {
    return Intl.message(
      'Year of first registration: ',
      name: 'first_year_registration',
      desc: '',
      args: [],
    );
  }

  /// `Floor`
  String get floor {
    return Intl.message('Floor', name: 'floor', desc: '', args: []);
  }

  /// `Floors`
  String get floors {
    return Intl.message('Floors', name: 'floors', desc: '', args: []);
  }

  /// `Forgot password?`
  String get forgot_password {
    return Intl.message(
      'Forgot password?',
      name: 'forgot_password',
      desc: '',
      args: [],
    );
  }

  /// `Generate reference`
  String get generate_reference {
    return Intl.message(
      'Generate reference',
      name: 'generate_reference',
      desc: '',
      args: [],
    );
  }

  /// `General Registration`
  String get geral_registration {
    return Intl.message(
      'General Registration',
      name: 'geral_registration',
      desc: '',
      args: [],
    );
  }

  /// `Enrollment for Improvement`
  String get improvement_registration {
    return Intl.message(
      'Enrollment for Improvement',
      name: 'improvement_registration',
      desc: '',
      args: [],
    );
  }

  /// `Increment 1,00€`
  String get increment {
    return Intl.message(
      'Increment 1,00€',
      name: 'increment',
      desc: '',
      args: [],
    );
  }

  /// `Invalid credentials`
  String get invalid_credentials {
    return Intl.message(
      'Invalid credentials',
      name: 'invalid_credentials',
      desc: '',
      args: [],
    );
  }

  /// `Remember me`
  String get keep_login {
    return Intl.message('Remember me', name: 'keep_login', desc: '', args: []);
  }

  /// `last refresh at {time}`
  String last_refresh_time(Object time) {
    return Intl.message(
      'last refresh at $time',
      name: 'last_refresh_time',
      desc: '',
      args: [time],
    );
  }

  /// `{time, plural, zero{Refreshed {time} minutes ago} one{Refreshed {time} minute ago} other{Refreshed {time} minutes ago}}`
  String last_timestamp(num time) {
    return Intl.plural(
      time,
      zero: 'Refreshed $time minutes ago',
      one: 'Refreshed $time minute ago',
      other: 'Refreshed $time minutes ago',
      name: 'last_timestamp',
      desc: '',
      args: [time],
    );
  }

  /// `Leave feedback`
  String get leave_feedback {
    return Intl.message(
      'Leave feedback',
      name: 'leave_feedback',
      desc: '',
      args: [],
    );
  }

  /// `Library Occupation`
  String get library_occupation {
    return Intl.message(
      'Library Occupation',
      name: 'library_occupation',
      desc: '',
      args: [],
    );
  }

  /// `Lunch`
  String get lunch {
    return Intl.message('Lunch', name: 'lunch', desc: '', args: []);
  }

  /// `Error downloading the file`
  String get download_error {
    return Intl.message(
      'Error downloading the file',
      name: 'download_error',
      desc: '',
      args: [],
    );
  }

  /// `Loading Terms and Conditions...`
  String get loading_terms {
    return Intl.message(
      'Loading Terms and Conditions...',
      name: 'loading_terms',
      desc: '',
      args: [],
    );
  }

  /// `Login`
  String get login {
    return Intl.message('Login', name: 'login', desc: '', args: []);
  }

  /// `Settings`
  String get settings {
    return Intl.message('Settings', name: 'settings', desc: '', args: []);
  }

  /// `Snackbar`
  String get snackbar {
    return Intl.message('Snackbar', name: 'snackbar', desc: '', args: []);
  }

  /// `Log out`
  String get logout {
    return Intl.message('Log out', name: 'logout', desc: '', args: []);
  }

  /// `Menus`
  String get menus {
    return Intl.message('Menus', name: 'menus', desc: '', args: []);
  }

  /// `Minimum value: 1,00 €`
  String get min_value_reference {
    return Intl.message(
      'Minimum value: 1,00 €',
      name: 'min_value_reference',
      desc: '',
      args: [],
    );
  }

  /// `Multimedia center`
  String get multimedia_center {
    return Intl.message(
      'Multimedia center',
      name: 'multimedia_center',
      desc: '',
      args: [],
    );
  }

  /// `{title, select, horario{Schedule} exames{Exams} area{Personal Area} cadeiras{Course Units} locais{Places} restaurantes{Restaurants} calendario{Calendar} biblioteca{Library} percurso_academico{Academic Path} mapa{Map} faculdade{Faculty} bug_report{Leave Feedback} conta_corrente{Current Account} other{Other}}`
  String nav_title(Object title) {
    return Intl.select(
      title,
      {
        'horario': 'Schedule',
        'exames': 'Exams',
        'area': 'Personal Area',
        'cadeiras': 'Course Units',
        'locais': 'Places',
        'restaurantes': 'Restaurants',
        'calendario': 'Calendar',
        'biblioteca': 'Library',
        'percurso_academico': 'Academic Path',
        'mapa': 'Map',
        'faculdade': 'Faculty',
        'bug_report': 'Leave Feedback',
        'conta_corrente': 'Current Account',
        'other': 'Other',
      },
      name: 'nav_title',
      desc: '',
      args: [title],
    );
  }

  /// `News`
  String get news {
    return Intl.message('News', name: 'news', desc: '', args: []);
  }

  /// `There are no classes to display`
  String get no_class {
    return Intl.message(
      'There are no classes to display',
      name: 'no_class',
      desc: '',
      args: [],
    );
  }

  /// `You have no classes this week`
  String get no_classes_this_week {
    return Intl.message(
      'You have no classes this week',
      name: 'no_classes_this_week',
      desc: '',
      args: [],
    );
  }

  /// `No classes to present`
  String get no_classes {
    return Intl.message(
      'No classes to present',
      name: 'no_classes',
      desc: '',
      args: [],
    );
  }

  /// `No news to display`
  String get no_news {
    return Intl.message(
      'No news to display',
      name: 'no_news',
      desc: '',
      args: [],
    );
  }

  /// `You don't have classes on`
  String get no_classes_on {
    return Intl.message(
      'You don\'t have classes on',
      name: 'no_classes_on',
      desc: '',
      args: [],
    );
  }

  /// `You don't have classes on`
  String get no_classes_on_weekend {
    return Intl.message(
      'You don\'t have classes on',
      name: 'no_classes_on_weekend',
      desc: '',
      args: [],
    );
  }

  /// `You don't have any more classes today.`
  String get no_classes_today {
    return Intl.message(
      'You don\'t have any more classes today.',
      name: 'no_classes_today',
      desc: '',
      args: [],
    );
  }

  /// `no college`
  String get no_college {
    return Intl.message('no college', name: 'no_college', desc: '', args: []);
  }

  /// `No course units in the selected period`
  String get no_course_units {
    return Intl.message(
      'No course units in the selected period',
      name: 'no_course_units',
      desc: '',
      args: [],
    );
  }

  /// `There is no data to show at this time`
  String get no_data {
    return Intl.message(
      'There is no data to show at this time',
      name: 'no_data',
      desc: '',
      args: [],
    );
  }

  /// `No date`
  String get no_date {
    return Intl.message('No date', name: 'no_date', desc: '', args: []);
  }

  /// `Date`
  String get date {
    return Intl.message('Date', name: 'date', desc: '', args: []);
  }

  /// `No events found`
  String get no_events {
    return Intl.message(
      'No events found',
      name: 'no_events',
      desc: '',
      args: [],
    );
  }

  /// `You have no exams scheduled\n`
  String get no_exams {
    return Intl.message(
      'You have no exams scheduled\n',
      name: 'no_exams',
      desc: '',
      args: [],
    );
  }

  /// `Looks like you are on vacation!`
  String get no_exams_label {
    return Intl.message(
      'Looks like you are on vacation!',
      name: 'no_exams_label',
      desc: '',
      args: [],
    );
  }

  /// `There are no files attached`
  String get no_files {
    return Intl.message(
      'There are no files attached',
      name: 'no_files',
      desc: '',
      args: [],
    );
  }

  /// `You have nothing to see!`
  String get no_files_label {
    return Intl.message(
      'You have nothing to see!',
      name: 'no_files_label',
      desc: '',
      args: [],
    );
  }

  /// `No favorite restaurants open`
  String get no_favorite_restaurants {
    return Intl.message(
      'No favorite restaurants open',
      name: 'no_favorite_restaurants',
      desc: '',
      args: [],
    );
  }

  /// `There is no information to display`
  String get no_info {
    return Intl.message(
      'There is no information to display',
      name: 'no_info',
      desc: '',
      args: [],
    );
  }

  /// `There is no information available about meals`
  String get no_menu_info {
    return Intl.message(
      'There is no information available about meals',
      name: 'no_menu_info',
      desc: '',
      args: [],
    );
  }

  /// `There is no information available about places`
  String get no_places_info {
    return Intl.message(
      'There is no information available about places',
      name: 'no_places_info',
      desc: '',
      args: [],
    );
  }

  /// `There are no meals available`
  String get no_menus {
    return Intl.message(
      'There are no meals available',
      name: 'no_menus',
      desc: '',
      args: [],
    );
  }

  /// `Unnamed course`
  String get no_name_course {
    return Intl.message(
      'Unnamed course',
      name: 'no_name_course',
      desc: '',
      args: [],
    );
  }

  /// `There are no references to pay`
  String get no_references {
    return Intl.message(
      'There are no references to pay',
      name: 'no_references',
      desc: '',
      args: [],
    );
  }

  /// `No match`
  String get no_results {
    return Intl.message('No match', name: 'no_results', desc: '', args: []);
  }

  /// `There are no course units to display`
  String get no_selected_courses {
    return Intl.message(
      'There are no course units to display',
      name: 'no_selected_courses',
      desc: '',
      args: [],
    );
  }

  /// `There are no exams to present`
  String get no_selected_exams {
    return Intl.message(
      'There are no exams to present',
      name: 'no_selected_exams',
      desc: '',
      args: [],
    );
  }

  /// `No print balance information`
  String get no_print_info {
    return Intl.message(
      'No print balance information',
      name: 'no_print_info',
      desc: '',
      args: [],
    );
  }

  /// `No library occupation information available`
  String get no_library_info {
    return Intl.message(
      'No library occupation information available',
      name: 'no_library_info',
      desc: '',
      args: [],
    );
  }

  /// `Type of occurrence`
  String get occurrence_type {
    return Intl.message(
      'Type of occurrence',
      name: 'occurrence_type',
      desc: '',
      args: [],
    );
  }

  /// `of`
  String get of_month {
    return Intl.message('of', name: 'of_month', desc: '', args: []);
  }

  /// `We couldn't open the link`
  String get no_link {
    return Intl.message(
      'We couldn\'t open the link',
      name: 'no_link',
      desc: '',
      args: [],
    );
  }

  /// `It looks like you're offline`
  String get no_internet {
    return Intl.message(
      'It looks like you\'re offline',
      name: 'no_internet',
      desc: '',
      args: [],
    );
  }

  /// `No files found`
  String get no_files_found {
    return Intl.message(
      'No files found',
      name: 'no_files_found',
      desc: '',
      args: [],
    );
  }

  /// `No trips found at the moment`
  String get no_trips {
    return Intl.message(
      'No trips found at the moment',
      name: 'no_trips',
      desc: '',
      args: [],
    );
  }

  /// `Other links`
  String get other_links {
    return Intl.message('Other links', name: 'other_links', desc: '', args: []);
  }

  /// `For security reasons, passwords must be changed periodically.`
  String get pass_change_request {
    return Intl.message(
      'For security reasons, passwords must be changed periodically.',
      name: 'pass_change_request',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get password {
    return Intl.message('Password', name: 'password', desc: '', args: []);
  }

  /// `Pending references`
  String get pendent_references {
    return Intl.message(
      'Pending references',
      name: 'pendent_references',
      desc: '',
      args: [],
    );
  }

  /// `Face-to-face assistance`
  String get personal_assistance {
    return Intl.message(
      'Face-to-face assistance',
      name: 'personal_assistance',
      desc: '',
      args: [],
    );
  }

  /// `Press again to exit`
  String get press_again {
    return Intl.message(
      'Press again to exit',
      name: 'press_again',
      desc: '',
      args: [],
    );
  }

  /// `Print`
  String get print {
    return Intl.message('Print', name: 'print', desc: '', args: []);
  }

  /// `Print balance`
  String get print_balance {
    return Intl.message(
      'Print balance',
      name: 'print_balance',
      desc: '',
      args: [],
    );
  }

  /// `File opened successfully`
  String get successful_open {
    return Intl.message(
      'File opened successfully',
      name: 'successful_open',
      desc: '',
      args: [],
    );
  }

  /// `Permission denied`
  String get permission_denied {
    return Intl.message(
      'Permission denied',
      name: 'permission_denied',
      desc: '',
      args: [],
    );
  }

  /// `Program`
  String get program {
    return Intl.message('Program', name: 'program', desc: '', args: []);
  }

  /// `Error opening the file`
  String get open_error {
    return Intl.message(
      'Error opening the file',
      name: 'open_error',
      desc: '',
      args: [],
    );
  }

  /// `No app found to open the file`
  String get no_app {
    return Intl.message(
      'No app found to open the file',
      name: 'no_app',
      desc: '',
      args: [],
    );
  }

  /// `Error loading the information`
  String get load_error {
    return Intl.message(
      'Error loading the information',
      name: 'load_error',
      desc: '',
      args: [],
    );
  }

  /// `Prints`
  String get prints {
    return Intl.message('Prints', name: 'prints', desc: '', args: []);
  }

  /// `Brief identification of the problem`
  String get problem_id {
    return Intl.message(
      'Brief identification of the problem',
      name: 'problem_id',
      desc: '',
      args: [],
    );
  }

  /// `The generated reference data will appear in Sigarra, checking account.\nProfile > Checking Account`
  String get reference_sigarra_help {
    return Intl.message(
      'The generated reference data will appear in Sigarra, checking account.\nProfile > Checking Account',
      name: 'reference_sigarra_help',
      desc: '',
      args: [],
    );
  }

  /// `Reference created successfully!`
  String get reference_success {
    return Intl.message(
      'Reference created successfully!',
      name: 'reference_success',
      desc: '',
      args: [],
    );
  }

  /// `Reject`
  String get reject {
    return Intl.message('Reject', name: 'reject', desc: '', args: []);
  }

  /// `Delete`
  String get remove {
    return Intl.message('Delete', name: 'remove', desc: '', args: []);
  }

  /// `Report error`
  String get report_error {
    return Intl.message(
      'Report error',
      name: 'report_error',
      desc: '',
      args: [],
    );
  }

  /// `Do you want to see your favorite restaurants in the main page?`
  String get restaurant_main_page {
    return Intl.message(
      'Do you want to see your favorite restaurants in the main page?',
      name: 'restaurant_main_page',
      desc: '',
      args: [],
    );
  }

  /// `Room`
  String get room {
    return Intl.message('Room', name: 'room', desc: '', args: []);
  }

  /// `Files`
  String get files {
    return Intl.message('Files', name: 'files', desc: '', args: []);
  }

  /// `School Calendar`
  String get school_calendar {
    return Intl.message(
      'School Calendar',
      name: 'school_calendar',
      desc: '',
      args: [],
    );
  }

  /// `Semester`
  String get semester {
    return Intl.message('Semester', name: 'semester', desc: '', args: []);
  }

  /// `Send`
  String get send {
    return Intl.message('Send', name: 'send', desc: '', args: []);
  }

  /// `An error occurred in sending`
  String get sent_error {
    return Intl.message(
      'An error occurred in sending',
      name: 'sent_error',
      desc: '',
      args: [],
    );
  }

  /// `Some error!`
  String get some_error {
    return Intl.message('Some error!', name: 'some_error', desc: '', args: []);
  }

  /// `Student Number`
  String get student_number {
    return Intl.message(
      'Student Number',
      name: 'student_number',
      desc: '',
      args: [],
    );
  }

  /// `Sent with success`
  String get success {
    return Intl.message(
      'Sent with success',
      name: 'success',
      desc: '',
      args: [],
    );
  }

  /// `Telephone assistance`
  String get tele_assistance {
    return Intl.message(
      'Telephone assistance',
      name: 'tele_assistance',
      desc: '',
      args: [],
    );
  }

  /// `Face-to-face and telephone assistance`
  String get tele_personal_assistance {
    return Intl.message(
      'Face-to-face and telephone assistance',
      name: 'tele_personal_assistance',
      desc: '',
      args: [],
    );
  }

  /// `Telephone`
  String get telephone {
    return Intl.message('Telephone', name: 'telephone', desc: '', args: []);
  }

  /// `Terms and Conditions`
  String get terms {
    return Intl.message(
      'Terms and Conditions',
      name: 'terms',
      desc: '',
      args: [],
    );
  }

  /// `Changes on uni's Terms and Conditions`
  String get terms_change {
    return Intl.message(
      'Changes on uni\'s Terms and Conditions',
      name: 'terms_change',
      desc: '',
      args: [],
    );
  }

  /// `Title`
  String get title {
    return Intl.message('Title', name: 'title', desc: '', args: []);
  }

  /// `Open UC page`
  String get uc_info {
    return Intl.message('Open UC page', name: 'uc_info', desc: '', args: []);
  }

  /// `Unavailable`
  String get unavailable {
    return Intl.message('Unavailable', name: 'unavailable', desc: '', args: []);
  }

  /// `Personal Information`
  String get user_informations {
    return Intl.message(
      'Personal Information',
      name: 'user_informations',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid email`
  String get valid_email {
    return Intl.message(
      'Please enter a valid email',
      name: 'valid_email',
      desc: '',
      args: [],
    );
  }

  /// `Choose a widget to add to your personal area:`
  String get widget_prompt {
    return Intl.message(
      'Choose a widget to add to your personal area:',
      name: 'widget_prompt',
      desc: '',
      args: [],
    );
  }

  /// `Year`
  String get year {
    return Intl.message('Year', name: 'year', desc: '', args: []);
  }

  /// `See more`
  String get see_more {
    return Intl.message('See more', name: 'see_more', desc: '', args: []);
  }

  /// `Search here`
  String get search_here {
    return Intl.message('Search here', name: 'search_here', desc: '', args: []);
  }

  /// `Clear search`
  String get clear_search {
    return Intl.message(
      'Clear search',
      name: 'clear_search',
      desc: '',
      args: [],
    );
  }

  /// `Do you really want to log out? Your local data will be deleted and you will have to log in again.`
  String get confirm_logout {
    return Intl.message(
      'Do you really want to log out? Your local data will be deleted and you will have to log in again.',
      name: 'confirm_logout',
      desc: '',
      args: [],
    );
  }

  /// `Share automatic diagnostics`
  String get collect_usage_stats {
    return Intl.message(
      'Share automatic diagnostics',
      name: 'collect_usage_stats',
      desc: '',
      args: [],
    );
  }

  /// `Try again`
  String get try_again {
    return Intl.message('Try again', name: 'try_again', desc: '', args: []);
  }

  /// `Having trouble signing in?`
  String get try_different_login {
    return Intl.message(
      'Having trouble signing in?',
      name: 'try_different_login',
      desc: '',
      args: [],
    );
  }

  /// `Login with credentials`
  String get login_with_credentials {
    return Intl.message(
      'Login with credentials',
      name: 'login_with_credentials',
      desc: '',
      args: [],
    );
  }

  /// `Something not right?`
  String get spotted_an_error {
    return Intl.message(
      'Something not right?',
      name: 'spotted_an_error',
      desc: '',
      args: [],
    );
  }

  /// `Report a bug`
  String get report_bug {
    return Intl.message('Report a bug', name: 'report_bug', desc: '', args: []);
  }

  /// `Failed to authenticate`
  String get fail_to_authenticate {
    return Intl.message(
      'Failed to authenticate',
      name: 'fail_to_authenticate',
      desc: '',
      args: [],
    );
  }

  /// `Invalid credentials`
  String get wrong_credentials_exception {
    return Intl.message(
      'Invalid credentials',
      name: 'wrong_credentials_exception',
      desc: '',
      args: [],
    );
  }

  /// `Check your internet connection`
  String get internet_status_exception {
    return Intl.message(
      'Check your internet connection',
      name: 'internet_status_exception',
      desc: '',
      args: [],
    );
  }

  /// `Visual Detail`
  String get bug_description_visual_detail {
    return Intl.message(
      'Visual Detail',
      name: 'bug_description_visual_detail',
      desc: '',
      args: [],
    );
  }

  /// `Error`
  String get bug_description_error {
    return Intl.message(
      'Error',
      name: 'bug_description_error',
      desc: '',
      args: [],
    );
  }

  /// `Suggestion`
  String get bug_description_Suggestion {
    return Intl.message(
      'Suggestion',
      name: 'bug_description_Suggestion',
      desc: '',
      args: [],
    );
  }

  /// `Unexpected Behaviour`
  String get bug_description_unexpected_behaviour {
    return Intl.message(
      'Unexpected Behaviour',
      name: 'bug_description_unexpected_behaviour',
      desc: '',
      args: [],
    );
  }

  /// `Other`
  String get bug_description_other {
    return Intl.message(
      'Other',
      name: 'bug_description_other',
      desc: '',
      args: [],
    );
  }

  /// `Add photo`
  String get add_photo {
    return Intl.message('Add photo', name: 'add_photo', desc: '', args: []);
  }

  /// `Failed to upload`
  String get failed_upload {
    return Intl.message(
      'Failed to upload',
      name: 'failed_upload',
      desc: '',
      args: [],
    );
  }

  /// `Schedule`
  String get schedule {
    return Intl.message('Schedule', name: 'schedule', desc: '', args: []);
  }

  /// `Instructors`
  String get instructors {
    return Intl.message('Instructors', name: 'instructors', desc: '', args: []);
  }

  /// `Remaining Instructors`
  String get remaining_instructors {
    return Intl.message(
      'Remaining Instructors',
      name: 'remaining_instructors',
      desc: '',
      args: [],
    );
  }

  /// `Assessments`
  String get assessments {
    return Intl.message('Assessments', name: 'assessments', desc: '', args: []);
  }

  /// `No exams scheduled`
  String get noExamsScheduled {
    return Intl.message(
      'No exams scheduled',
      name: 'noExamsScheduled',
      desc: '',
      args: [],
    );
  }

  /// `No instructors assigned`
  String get noInstructors {
    return Intl.message(
      'No instructors assigned',
      name: 'noInstructors',
      desc: '',
      args: [],
    );
  }

  /// `Course Regent`
  String get courseRegent {
    return Intl.message(
      'Course Regent',
      name: 'courseRegent',
      desc: '',
      args: [],
    );
  }

  /// `Instructor`
  String get instructor {
    return Intl.message('Instructor', name: 'instructor', desc: '', args: []);
  }

  /// `Class Professor`
  String get classProfessor {
    return Intl.message(
      'Class Professor',
      name: 'classProfessor',
      desc: '',
      args: [],
    );
  }

  /// `Lectures`
  String get lectures {
    return Intl.message('Lectures', name: 'lectures', desc: '', args: []);
  }

  /// `Exams`
  String get exams {
    return Intl.message('Exams', name: 'exams', desc: '', args: []);
  }

  /// `Courses`
  String get courses {
    return Intl.message('Courses', name: 'courses', desc: '', args: []);
  }

  /// `All`
  String get all_feminine {
    return Intl.message('All', name: 'all_feminine', desc: '', args: []);
  }

  /// `{type, select, all_dishes{All dishes} meat_dishes{Meat dishes} fish_dishes{Fish dishes} vegetarian_dishes{Vegetarian dishes} soups{Soups} salads{Salads} diet_dishes{Diet dishes} dishes_of_the_day{Dishes of the Day} closed{Closed} other{Other}}`
  String dish_type(Object type) {
    return Intl.select(
      type,
      {
        'all_dishes': 'All dishes',
        'meat_dishes': 'Meat dishes',
        'fish_dishes': 'Fish dishes',
        'vegetarian_dishes': 'Vegetarian dishes',
        'soups': 'Soups',
        'salads': 'Salads',
        'diet_dishes': 'Diet dishes',
        'dishes_of_the_day': 'Dishes of the Day',
        'closed': 'Closed',
        'other': 'Other',
      },
      name: 'dish_type',
      desc: '',
      args: [type],
    );
  }

  /// `Dish Types`
  String get dish_types {
    return Intl.message('Dish Types', name: 'dish_types', desc: '', args: []);
  }

  /// `Select All`
  String get select_all {
    return Intl.message('Select All', name: 'select_all', desc: '', args: []);
  }

  /// `Favorites`
  String get favorite_filter {
    return Intl.message(
      'Favorites',
      name: 'favorite_filter',
      desc: '',
      args: [],
    );
  }

  /// `{period, select, lunch{Lunch} dinner{Dinner} other{Other}}`
  String restaurant_period(Object period) {
    return Intl.select(
      period,
      {'lunch': 'Lunch', 'dinner': 'Dinner', 'other': 'Other'},
      name: 'restaurant_period',
      desc: '',
      args: [period],
    );
  }

  /// `No courses we're found`
  String get no_courses {
    return Intl.message(
      'No courses we\'re found',
      name: 'no_courses',
      desc: '',
      args: [],
    );
  }

  /// `Try to refresh the page`
  String get no_courses_description {
    return Intl.message(
      'Try to refresh the page',
      name: 'no_courses_description',
      desc: '',
      args: [],
    );
  }

  /// `Now`
  String get now {
    return Intl.message('Now', name: 'now', desc: '', args: []);
  }

  /// `All`
  String get all {
    return Intl.message('All', name: 'all', desc: '', args: []);
  }

  /// `Drag and drop elements`
  String get drag_and_drop {
    return Intl.message(
      'Drag and drop elements',
      name: 'drag_and_drop',
      desc: '',
      args: [],
    );
  }

  /// `Available elements`
  String get available_elements {
    return Intl.message(
      'Available elements',
      name: 'available_elements',
      desc: '',
      args: [],
    );
  }

  /// `Library`
  String get library {
    return Intl.message('Library', name: 'library', desc: '', args: []);
  }

  /// `Building C (Library)`
  String get library_building {
    return Intl.message(
      'Building C (Library)',
      name: 'library_building',
      desc: '',
      args: [],
    );
  }

  /// `Restaurants`
  String get restaurants {
    return Intl.message('Restaurants', name: 'restaurants', desc: '', args: []);
  }

  /// `Tomorrow's Menu`
  String get tomorrows_meals {
    return Intl.message(
      'Tomorrow\'s Menu',
      name: 'tomorrows_meals',
      desc: '',
      args: [],
    );
  }

  /// `Tomorrow's Menu Unavailable`
  String get no_menu_tomorrow {
    return Intl.message(
      'Tomorrow\'s Menu Unavailable',
      name: 'no_menu_tomorrow',
      desc: '',
      args: [],
    );
  }

  /// `Calendar`
  String get calendar {
    return Intl.message('Calendar', name: 'calendar', desc: '', args: []);
  }

  /// `UCS`
  String get ucs {
    return Intl.message('UCS', name: 'ucs', desc: '', args: []);
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Location`
  String get location {
    return Intl.message('Location', name: 'location', desc: '', args: []);
  }

  /// `Email`
  String get email {
    return Intl.message('Email', name: 'email', desc: '', args: []);
  }

  /// `Add to calendar`
  String get add_to_calendar {
    return Intl.message(
      'Add to calendar',
      name: 'add_to_calendar',
      desc: '',
      args: [],
    );
  }

  /// `View course details`
  String get view_course_details {
    return Intl.message(
      'View course details',
      name: 'view_course_details',
      desc: '',
      args: [],
    );
  }

  /// `Until`
  String get until {
    return Intl.message('Until', name: 'until', desc: '', args: []);
  }

  /// `Services`
  String get services {
    return Intl.message('Services', name: 'services', desc: '', args: []);
  }

  /// `Psychology and Guidance Service`
  String get goi {
    return Intl.message(
      'Psychology and Guidance Service',
      name: 'goi',
      desc: '',
      args: [],
    );
  }

  /// `Map`
  String get map {
    return Intl.message('Map', name: 'map', desc: '', args: []);
  }

  /// `Stay always updated with your exams`
  String get exams_intro_message {
    return Intl.message(
      'Stay always updated with your exams',
      name: 'exams_intro_message',
      desc: '',
      args: [],
    );
  }

  /// `Keep track of your daily classes and activities`
  String get schedule_intro_message {
    return Intl.message(
      'Keep track of your daily classes and activities',
      name: 'schedule_intro_message',
      desc: '',
      args: [],
    );
  }

  /// `Discover campus dining options and menus`
  String get restaurants_intro_message {
    return Intl.message(
      'Discover campus dining options and menus',
      name: 'restaurants_intro_message',
      desc: '',
      args: [],
    );
  }

  /// `Access various campus services at your fingertips`
  String get services_intro_message {
    return Intl.message(
      'Access various campus services at your fingertips',
      name: 'services_intro_message',
      desc: '',
      args: [],
    );
  }

  /// `Explore the campus with our interactive map`
  String get map_intro_message {
    return Intl.message(
      'Explore the campus with our interactive map',
      name: 'map_intro_message',
      desc: '',
      args: [],
    );
  }

  /// `Would you like to receive notifications regarding important updates and alerts, including fee deadlines?`
  String get notifications_intro_message {
    return Intl.message(
      'Would you like to receive notifications regarding important updates and alerts, including fee deadlines?',
      name: 'notifications_intro_message',
      desc: '',
      args: [],
    );
  }

  /// `Nationalities`
  String get nationalities {
    return Intl.message(
      'Nationalities',
      name: 'nationalities',
      desc: '',
      args: [],
    );
  }

  /// `Nationality`
  String get nationality {
    return Intl.message('Nationality', name: 'nationality', desc: '', args: []);
  }

  /// `Identification Documents`
  String get identification_documents {
    return Intl.message(
      'Identification Documents',
      name: 'identification_documents',
      desc: '',
      args: [],
    );
  }

  /// `Addresses`
  String get addresses {
    return Intl.message('Addresses', name: 'addresses', desc: '', args: []);
  }

  /// `Try to refresh the page`
  String get no_info_description {
    return Intl.message(
      'Try to refresh the page',
      name: 'no_info_description',
      desc: '',
      args: [],
    );
  }

  /// `tomorrow:`
  String get tomorrow {
    return Intl.message('tomorrow:', name: 'tomorrow', desc: '', args: []);
  }

  /// `today:`
  String get today {
    return Intl.message('today:', name: 'today', desc: '', args: []);
  }

  /// `Here are your classes for `
  String get nextclasses {
    return Intl.message(
      'Here are your classes for ',
      name: 'nextclasses',
      desc: '',
      args: [],
    );
  }

  /// `No classes have been assigned to this course unit yet`
  String get no_course_unit_classes {
    return Intl.message(
      'No classes have been assigned to this course unit yet',
      name: 'no_course_unit_classes',
      desc: '',
      args: [],
    );
  }

  /// `This course unit has no information available yet`
  String get no_course_unit_info {
    return Intl.message(
      'This course unit has no information available yet',
      name: 'no_course_unit_info',
      desc: '',
      args: [],
    );
  }

  /// `Unable to load data`
  String get unable_to_load_data {
    return Intl.message(
      'Unable to load data',
      name: 'unable_to_load_data',
      desc: '',
      args: [],
    );
  }

  /// `Pedagogical Surveys`
  String get pedagogical_surveys {
    return Intl.message(
      'Pedagogical Surveys',
      name: 'pedagogical_surveys',
      desc: '',
      args: [],
    );
  }

  /// `Have you already filled out the pedagogical surveys? If not, please take a moment to fill them out. Your feedback is valuable and helps us improve the quality of education at your course.`
  String get pedagogical_surveys_description {
    return Intl.message(
      'Have you already filled out the pedagogical surveys? If not, please take a moment to fill them out. Your feedback is valuable and helps us improve the quality of education at your course.',
      name: 'pedagogical_surveys_description',
      desc: '',
      args: [],
    );
  }

  /// `Answer`
  String get answer {
    return Intl.message('Answer', name: 'answer', desc: '', args: []);
  }

  /// `Close`
  String get close {
    return Intl.message('Close', name: 'close', desc: '', args: []);
  }

  /// `There are no restaurants to display`
  String get no_restaurants_available {
    return Intl.message(
      'There are no restaurants to display',
      name: 'no_restaurants_available',
      desc: '',
      args: [],
    );
  }

  /// `Bring your lunchbox from home.`
  String get no_restaurants_available_sublabel {
    return Intl.message(
      'Bring your lunchbox from home.',
      name: 'no_restaurants_available_sublabel',
      desc: '',
      args: [],
    );
  }

  /// `Vending Machine`
  String get vending_machine {
    return Intl.message(
      'Vending Machine',
      name: 'vending_machine',
      desc: '',
      args: [],
    );
  }

  /// `Coffee Machine`
  String get coffee_machine {
    return Intl.message(
      'Coffee Machine',
      name: 'coffee_machine',
      desc: '',
      args: [],
    );
  }

  /// `ATM`
  String get atm {
    return Intl.message('ATM', name: 'atm', desc: '', args: []);
  }

  /// `Printer`
  String get printer {
    return Intl.message('Printer', name: 'printer', desc: '', args: []);
  }

  /// `WC`
  String get wc {
    return Intl.message('WC', name: 'wc', desc: '', args: []);
  }

  /// `Parking`
  String get parking {
    return Intl.message('Parking', name: 'parking', desc: '', args: []);
  }

  /// `Shop`
  String get shop {
    return Intl.message('Shop', name: 'shop', desc: '', args: []);
  }

  /// `Current Account`
  String get current_account {
    return Intl.message(
      'Current Account',
      name: 'current_account',
      desc: '',
      args: [],
    );
  }

  /// `Track your fees, due dates and payment history.`
  String get current_account_description {
    return Intl.message(
      'Track your fees, due dates and payment history.',
      name: 'current_account_description',
      desc: '',
      args: [],
    );
  }

  /// `Faculty`
  String get account_faculty {
    return Intl.message('Faculty', name: 'account_faculty', desc: '', args: []);
  }

  /// `Overview`
  String get overview {
    return Intl.message('Overview', name: 'overview', desc: '', args: []);
  }

  /// `Upcoming Due`
  String get upcoming_due {
    return Intl.message(
      'Upcoming Due',
      name: 'upcoming_due',
      desc: '',
      args: [],
    );
  }

  /// `Transactions`
  String get transactions {
    return Intl.message(
      'Transactions',
      name: 'transactions',
      desc: '',
      args: [],
    );
  }

  /// `Pending`
  String get pending {
    return Intl.message('Pending', name: 'pending', desc: '', args: []);
  }

  /// `Tuition Fees`
  String get tuition_fees {
    return Intl.message(
      'Tuition Fees',
      name: 'tuition_fees',
      desc: '',
      args: [],
    );
  }

  /// `General History`
  String get general_history {
    return Intl.message(
      'General History',
      name: 'general_history',
      desc: '',
      args: [],
    );
  }

  /// `Your total outstanding balance`
  String get balance_description {
    return Intl.message(
      'Your total outstanding balance',
      name: 'balance_description',
      desc: '',
      args: [],
    );
  }

  /// `Due date for your next payment`
  String get fee_date_description {
    return Intl.message(
      'Due date for your next payment',
      name: 'fee_date_description',
      desc: '',
      args: [],
    );
  }

  /// `Funds for university printing services`
  String get print_balance_description {
    return Intl.message(
      'Funds for university printing services',
      name: 'print_balance_description',
      desc: '',
      args: [],
    );
  }

  /// `Interest on late payments`
  String get interest_on_late_payments {
    return Intl.message(
      'Interest on late payments',
      name: 'interest_on_late_payments',
      desc: '',
      args: [],
    );
  }

  /// `Due in`
  String get due_in {
    return Intl.message('Due in', name: 'due_in', desc: '', args: []);
  }

  /// `No records`
  String get no_records {
    return Intl.message('No records', name: 'no_records', desc: '', args: []);
  }

  /// `Try refreshing the page or check back later.`
  String get no_current_account_info {
    return Intl.message(
      'Try refreshing the page or check back later.',
      name: 'no_current_account_info',
      desc: '',
      args: [],
    );
  }

  /// `All caught up!`
  String get no_pending_label {
    return Intl.message(
      'All caught up!',
      name: 'no_pending_label',
      desc: '',
      args: [],
    );
  }

  /// `You have no pending payments.`
  String get no_pending_sublabel {
    return Intl.message(
      'You have no pending payments.',
      name: 'no_pending_sublabel',
      desc: '',
      args: [],
    );
  }

  /// `Nothing here yet`
  String get no_history_label {
    return Intl.message(
      'Nothing here yet',
      name: 'no_history_label',
      desc: '',
      args: [],
    );
  }

  /// `Your payment history will appear here.`
  String get no_history_sublabel {
    return Intl.message(
      'Your payment history will appear here.',
      name: 'no_history_sublabel',
      desc: '',
      args: [],
    );
  }

  /// `No tuition fees found`
  String get no_tuition_fees_label {
    return Intl.message(
      'No tuition fees found',
      name: 'no_tuition_fees_label',
      desc: '',
      args: [],
    );
  }

  /// `Your tuition fee records will appear here.`
  String get no_tuition_fees_sublabel {
    return Intl.message(
      'Your tuition fee records will appear here.',
      name: 'no_tuition_fees_sublabel',
      desc: '',
      args: [],
    );
  }

  /// `Select the type of feedback`
  String get feedback_type_title_section {
    return Intl.message(
      'Select the type of feedback',
      name: 'feedback_type_title_section',
      desc: '',
      args: [],
    );
  }

  /// `Please choose the category that best describes your feedback to help us address it effectively.`
  String get feedback_type_description_section {
    return Intl.message(
      'Please choose the category that best describes your feedback to help us address it effectively.',
      name: 'feedback_type_description_section',
      desc: '',
      args: [],
    );
  }

  /// `Provide a clear and concise title along with a detailed description of the issue or suggestion. The more information you provide, the better we can understand and address your feedback.`
  String get feedback_description_section {
    return Intl.message(
      'Provide a clear and concise title along with a detailed description of the issue or suggestion. The more information you provide, the better we can understand and address your feedback.',
      name: 'feedback_description_section',
      desc: '',
      args: [],
    );
  }

  /// `Privacy and Consent`
  String get feedback_privacy_section {
    return Intl.message(
      'Privacy and Consent',
      name: 'feedback_privacy_section',
      desc: '',
      args: [],
    );
  }

  /// `Your privacy is important to us. You consent to the collection and use of your feedback and any attached images for the purpose of improving our app. You can choose to provide your email for follow-up, but it is not required.`
  String get feedback_privacy_description_section {
    return Intl.message(
      'Your privacy is important to us. You consent to the collection and use of your feedback and any attached images for the purpose of improving our app. You can choose to provide your email for follow-up, but it is not required.',
      name: 'feedback_privacy_description_section',
      desc: '',
      args: [],
    );
  }

  /// `Attach images`
  String get feedback_images_title_section {
    return Intl.message(
      'Attach images',
      name: 'feedback_images_title_section',
      desc: '',
      args: [],
    );
  }

  /// `Attached images will appear here.`
  String get feedback_images_empty_section {
    return Intl.message(
      'Attached images will appear here.',
      name: 'feedback_images_empty_section',
      desc: '',
      args: [],
    );
  }

  /// `Consent to data collection`
  String get feedback_consent_title {
    return Intl.message(
      'Consent to data collection',
      name: 'feedback_consent_title',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get edit_homepage {
    return Intl.message('Edit', name: 'edit_homepage', desc: '', args: []);
  }

  /// `Pay`
  String get pay {
    return Intl.message('Pay', name: 'pay', desc: '', args: []);
  }

  /// `No records for this filter.`
  String get no_records_for_filter {
    return Intl.message(
      'No records for this filter.',
      name: 'no_records_for_filter',
      desc: '',
      args: [],
    );
  }

  /// `Session expired`
  String get session_expired {
    return Intl.message(
      'Session expired',
      name: 'session_expired',
      desc: '',
      args: [],
    );
  }

  /// `Skip`
  String get skip {
    return Intl.message('Skip', name: 'skip', desc: '', args: []);
  }

  /// `Allow`
  String get allow {
    return Intl.message('Allow', name: 'allow', desc: '', args: []);
  }

  /// `Snacks`
  String get snacks {
    return Intl.message('Snacks', name: 'snacks', desc: '', args: []);
  }

  /// `Stores`
  String get stores {
    return Intl.message('Stores', name: 'stores', desc: '', args: []);
  }

  /// `Statistics`
  String get statistics {
    return Intl.message('Statistics', name: 'statistics', desc: '', args: []);
  }

  /// `Statistics {year}`
  String statistics_year(Object year) {
    return Intl.message(
      'Statistics $year',
      name: 'statistics_year',
      desc: '',
      args: [year],
    );
  }

  /// `Distribution of passed, failed, and not evaluated students`
  String get statistics_distribution_description {
    return Intl.message(
      'Distribution of passed, failed, and not evaluated students',
      name: 'statistics_distribution_description',
      desc: '',
      args: [],
    );
  }

  /// `No statistics were found for this year or the previous year.`
  String get statistics_not_found {
    return Intl.message(
      'No statistics were found for this year or the previous year.',
      name: 'statistics_not_found',
      desc: '',
      args: [],
    );
  }

  /// `Approved`
  String get approved {
    return Intl.message('Approved', name: 'approved', desc: '', args: []);
  }

  /// `Failed`
  String get failed {
    return Intl.message('Failed', name: 'failed', desc: '', args: []);
  }

  /// `Not evaluated`
  String get not_evaluated {
    return Intl.message(
      'Not evaluated',
      name: 'not_evaluated',
      desc: '',
      args: [],
    );
  }

  /// `Total Enrolled`
  String get enrolled {
    return Intl.message('Total Enrolled', name: 'enrolled', desc: '', args: []);
  }

  /// `Want to see how the app is built? Check out our GitHub`
  String get feedback_github_title_section {
    return Intl.message(
      'Want to see how the app is built? Check out our GitHub',
      name: 'feedback_github_title_section',
      desc: '',
      args: [],
    );
  }

  /// `Welcome to university!`
  String get welcome_title {
    return Intl.message(
      'Welcome to university!',
      name: 'welcome_title',
      desc: '',
      args: [],
    );
  }

  /// `The UNI team welcomes you and wishes you the best of luck on your course!`
  String get welcome_message {
    return Intl.message(
      'The UNI team welcomes you and wishes you the best of luck on your course!',
      name: 'welcome_message',
      desc: '',
      args: [],
    );
  }

  /// `You are using uni {version}`
  String settings_app_version(Object version) {
    return Intl.message(
      'You are using uni $version',
      name: 'settings_app_version',
      desc: '',
      args: [version],
    );
  }

  /// `Enable sharing`
  String get enable_telemetry {
    return Intl.message(
      'Enable sharing',
      name: 'enable_telemetry',
      desc: '',
      args: [],
    );
  }

  /// `Optional. Sentry receives app errors and performance data. You can change this in Settings.`
  String get telemetry_disclosure {
    return Intl.message(
      'Optional. Sentry receives app errors and performance data. You can change this in Settings.',
      name: 'telemetry_disclosure',
      desc: '',
      args: [],
    );
  }

  /// `Privacy Policy`
  String get privacy_policy {
    return Intl.message(
      'Privacy Policy',
      name: 'privacy_policy',
      desc: '',
      args: [],
    );
  }

  /// `Contact for privacy requests`
  String get privacy_contact {
    return Intl.message(
      'Contact for privacy requests',
      name: 'privacy_contact',
      desc: '',
      args: [],
    );
  }

  /// `Policies pending publication · NIFEUP website`
  String get policy_pending {
    return Intl.message(
      'Policies pending publication · NIFEUP website',
      name: 'policy_pending',
      desc: '',
      args: [],
    );
  }

  /// `Could not open the link. Check your connection and try again.`
  String get policy_open_error {
    return Intl.message(
      'Could not open the link. Check your connection and try again.',
      name: 'policy_open_error',
      desc: '',
      args: [],
    );
  }

  /// `Could not complete this action. Please try again.`
  String get privacy_action_error {
    return Intl.message(
      'Could not complete this action. Please try again.',
      name: 'privacy_action_error',
      desc: '',
      args: [],
    );
  }

  /// `Review report`
  String get review_feedback {
    return Intl.message(
      'Review report',
      name: 'review_feedback',
      desc: '',
      args: [],
    );
  }

  /// `Crop or cover private details in images before sending. Only the content shown here will be sent to Sentry for NIFEUP to review.`
  String get feedback_review_details {
    return Intl.message(
      'Crop or cover private details in images before sending. Only the content shown here will be sent to Sentry for NIFEUP to review.',
      name: 'feedback_review_details',
      desc: '',
      args: [],
    );
  }

  /// `Include recent diagnostic logs`
  String get feedback_include_diagnostics {
    return Intl.message(
      'Include recent diagnostic logs',
      name: 'feedback_include_diagnostics',
      desc: '',
      args: [],
    );
  }

  /// `You cannot recall a sent report in Uni. Keep this reference to request access to or deletion of your report. Check NIFEUP’s privacy information for contact details.`
  String get feedback_reference {
    return Intl.message(
      'You cannot recall a sent report in Uni. Keep this reference to request access to or deletion of your report. Check NIFEUP’s privacy information for contact details.',
      name: 'feedback_reference',
      desc: '',
      args: [],
    );
  }

  /// `Privacy and data`
  String get privacy_settings {
    return Intl.message(
      'Privacy and data',
      name: 'privacy_settings',
      desc: '',
      args: [],
    );
  }

  /// `Export my data (.json)`
  String get privacy_export {
    return Intl.message(
      'Export my data (.json)',
      name: 'privacy_export',
      desc: '',
      args: [],
    );
  }

  /// `Clear all local data`
  String get privacy_purge {
    return Intl.message(
      'Clear all local data',
      name: 'privacy_purge',
      desc: '',
      args: [],
    );
  }

  /// `This signs you out and removes your saved session, preferences, offline data, downloads and notifications on this device.`
  String get privacy_purge_details {
    return Intl.message(
      'This signs you out and removes your saved session, preferences, offline data, downloads and notifications on this device.',
      name: 'privacy_purge_details',
      desc: '',
      args: [],
    );
  }

  /// `The export is a readable copy of data currently available to Uni. Manage copies where you save them. Official academic records come from SIGARRA. To correct them, contact the university. NIFEUP handles access and deletion requests for reports you send.`
  String get privacy_boundary {
    return Intl.message(
      'The export is a readable copy of data currently available to Uni. Manage copies where you save them. Official academic records come from SIGARRA. To correct them, contact the university. NIFEUP handles access and deletion requests for reports you send.',
      name: 'privacy_boundary',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'pt', countryCode: 'PT'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}

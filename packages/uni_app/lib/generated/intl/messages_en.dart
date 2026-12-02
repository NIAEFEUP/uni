// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static m0(type) =>
      "${Intl.select(type, {'all_dishes': 'All dishes', 'meat_dishes': 'Meat dishes', 'fish_dishes': 'Fish dishes', 'vegetarian_dishes': 'Vegetarian dishes', 'soups': 'Soups', 'salads': 'Salads', 'diet_dishes': 'Diet dishes', 'dishes_of_the_day': 'Dishes of the Day', 'closed': 'Closed', 'other': 'Other'})}";

  static m1(time) => "last refresh at ${time}";

  static m2(time) =>
      "${Intl.plural(time, zero: 'Refreshed ${time} minutes ago', one: 'Refreshed ${time} minute ago', other: 'Refreshed ${time} minutes ago')}";

  static m3(title) =>
      "${Intl.select(title, {'horario': 'Schedule', 'exames': 'Exams', 'area': 'Personal Area', 'cadeiras': 'Course Units', 'locais': 'Places', 'restaurantes': 'Restaurants', 'calendario': 'Calendar', 'biblioteca': 'Library', 'percurso_academico': 'Academic Path', 'mapa': 'Map', 'faculdade': 'Faculty', 'bug_report': 'Leave Feedback', 'conta_corrente': 'Current Account', 'other': 'Other'})}";

  static m4(period) =>
      "${Intl.select(period, {'lunch': 'Lunch', 'dinner': 'Dinner', 'other': 'Other'})}";

  static m5(version) => "You are using uni ${version}";

  static m6(year) => "Statistics ${year}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("About us"),
    "academic_services": MessageLookupByLibrary.simpleMessage(
      "Academic services",
    ),
    "accept": MessageLookupByLibrary.simpleMessage("Accept"),
    "account_card_title": MessageLookupByLibrary.simpleMessage(
      "Checking account",
    ),
    "account_faculty": MessageLookupByLibrary.simpleMessage("Faculty"),
    "add": MessageLookupByLibrary.simpleMessage("Add"),
    "add_photo": MessageLookupByLibrary.simpleMessage("Add photo"),
    "add_quota": MessageLookupByLibrary.simpleMessage("Add quota"),
    "add_restaurants": MessageLookupByLibrary.simpleMessage("Add restaurants"),
    "add_to_calendar": MessageLookupByLibrary.simpleMessage("Add to calendar"),
    "add_widget": MessageLookupByLibrary.simpleMessage("Add widget"),
    "addresses": MessageLookupByLibrary.simpleMessage("Addresses"),
    "agree_terms": MessageLookupByLibrary.simpleMessage(
      "By entering you agree with these",
    ),
    "all": MessageLookupByLibrary.simpleMessage("All"),
    "all_feminine": MessageLookupByLibrary.simpleMessage("All"),
    "all_widgets_added": MessageLookupByLibrary.simpleMessage(
      "All available widgets have already been added to your personal area!",
    ),
    "allow": MessageLookupByLibrary.simpleMessage("Allow"),
    "answer": MessageLookupByLibrary.simpleMessage("Answer"),
    "apply": MessageLookupByLibrary.simpleMessage("Apply"),
    "approved": MessageLookupByLibrary.simpleMessage("Approved"),
    "assessments": MessageLookupByLibrary.simpleMessage("Assessments"),
    "at_least_one_college": MessageLookupByLibrary.simpleMessage(
      "Select at least one college",
    ),
    "atm": MessageLookupByLibrary.simpleMessage("ATM"),
    "available_amount": MessageLookupByLibrary.simpleMessage(
      "Available amount",
    ),
    "available_elements": MessageLookupByLibrary.simpleMessage(
      "Available elements",
    ),
    "average": MessageLookupByLibrary.simpleMessage("Average"),
    "balance": MessageLookupByLibrary.simpleMessage("Balance"),
    "balance_description": MessageLookupByLibrary.simpleMessage(
      "Your total outstanding balance",
    ),
    "banner_info": MessageLookupByLibrary.simpleMessage(
      "We collect anonymous usage data to help improve your experience. You can opt out anytime in the settings.",
    ),
    "bibliography": MessageLookupByLibrary.simpleMessage("Bibliography"),
    "breakfast": MessageLookupByLibrary.simpleMessage("Breakfast"),
    "bs_description": MessageLookupByLibrary.simpleMessage(
      "Did you find any bugs in the application?\nDo you have any suggestions for the app?\nTell us so we can improve!",
    ),
    "bug_description": MessageLookupByLibrary.simpleMessage(
      "Bug found, how to reproduce it, etc.",
    ),
    "bug_description_Suggestion": MessageLookupByLibrary.simpleMessage(
      "Suggestion",
    ),
    "bug_description_error": MessageLookupByLibrary.simpleMessage("Error"),
    "bug_description_other": MessageLookupByLibrary.simpleMessage("Other"),
    "bug_description_unexpected_behaviour":
        MessageLookupByLibrary.simpleMessage("Unexpected Behaviour"),
    "bug_description_visual_detail": MessageLookupByLibrary.simpleMessage(
      "Visual Detail",
    ),
    "calendar": MessageLookupByLibrary.simpleMessage("Calendar"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "change": MessageLookupByLibrary.simpleMessage("Change"),
    "change_password": MessageLookupByLibrary.simpleMessage("Change password"),
    "change_prompt": MessageLookupByLibrary.simpleMessage(
      "Do you want to change the password?",
    ),
    "check_internet": MessageLookupByLibrary.simpleMessage(
      "Check your internet connection",
    ),
    "classProfessor": MessageLookupByLibrary.simpleMessage("Class Professor"),
    "class_registration": MessageLookupByLibrary.simpleMessage(
      "Class Registration",
    ),
    "clear_search": MessageLookupByLibrary.simpleMessage("Clear search"),
    "close": MessageLookupByLibrary.simpleMessage("Close"),
    "coffee_machine": MessageLookupByLibrary.simpleMessage("Coffee Machine"),
    "collect_usage_stats": MessageLookupByLibrary.simpleMessage(
      "Share automatic diagnostics",
    ),
    "college": MessageLookupByLibrary.simpleMessage("College: "),
    "college_select": MessageLookupByLibrary.simpleMessage(
      "select your college(s)",
    ),
    "conclude": MessageLookupByLibrary.simpleMessage("Done"),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "confirm_logout": MessageLookupByLibrary.simpleMessage(
      "Do you really want to log out? Your local data will be deleted and you will have to log in again.",
    ),
    "consent": MessageLookupByLibrary.simpleMessage(
      "I agree to send the content I select to Sentry for NIFEUP to review.",
    ),
    "contact": MessageLookupByLibrary.simpleMessage("Contact (optional)"),
    "contacts": MessageLookupByLibrary.simpleMessage("Contacts"),
    "copy_center": MessageLookupByLibrary.simpleMessage("Copy center"),
    "copy_center_building": MessageLookupByLibrary.simpleMessage(
      "Floor -1 of building B | AEFEUP building",
    ),
    "courseRegent": MessageLookupByLibrary.simpleMessage("Course Regent"),
    "course_class": MessageLookupByLibrary.simpleMessage("Classes"),
    "course_info": MessageLookupByLibrary.simpleMessage("Info"),
    "courses": MessageLookupByLibrary.simpleMessage("Courses"),
    "current_account": MessageLookupByLibrary.simpleMessage("Current Account"),
    "current_account_description": MessageLookupByLibrary.simpleMessage(
      "Track your fees, due dates and payment history.",
    ),
    "current_state": MessageLookupByLibrary.simpleMessage("Current state: "),
    "current_year": MessageLookupByLibrary.simpleMessage(
      "Current academic year: ",
    ),
    "date": MessageLookupByLibrary.simpleMessage("Date"),
    "decrement": MessageLookupByLibrary.simpleMessage("Decrement 1,00€"),
    "description": MessageLookupByLibrary.simpleMessage("Description"),
    "desired_email": MessageLookupByLibrary.simpleMessage(
      "Email where you want to be contacted",
    ),
    "dinner": MessageLookupByLibrary.simpleMessage("Dinner"),
    "dish_type": m0,
    "dish_types": MessageLookupByLibrary.simpleMessage("Dish Types"),
    "dona_bia": MessageLookupByLibrary.simpleMessage(
      "D. Beatriz\'s stationery store",
    ),
    "dona_bia_building": MessageLookupByLibrary.simpleMessage(
      "Floor -1 of building B (B-142)",
    ),
    "dont_show_again": MessageLookupByLibrary.simpleMessage(
      "Don\'t show again",
    ),
    "download_error": MessageLookupByLibrary.simpleMessage(
      "Error downloading the file",
    ),
    "drag_and_drop": MessageLookupByLibrary.simpleMessage(
      "Drag and drop elements",
    ),
    "due_in": MessageLookupByLibrary.simpleMessage("Due in"),
    "ects": MessageLookupByLibrary.simpleMessage("ECTS performed: "),
    "edit_homepage": MessageLookupByLibrary.simpleMessage("Edit"),
    "edit_off": MessageLookupByLibrary.simpleMessage("Edit"),
    "edit_on": MessageLookupByLibrary.simpleMessage("Finish editing"),
    "email": MessageLookupByLibrary.simpleMessage("Email"),
    "empty_text": MessageLookupByLibrary.simpleMessage(
      "Please fill in this field",
    ),
    "enable_telemetry": MessageLookupByLibrary.simpleMessage("Enable sharing"),
    "enrolled": MessageLookupByLibrary.simpleMessage("Total Enrolled"),
    "evaluation": MessageLookupByLibrary.simpleMessage("Evaluation"),
    "exams": MessageLookupByLibrary.simpleMessage("Exams"),
    "exams_filter": MessageLookupByLibrary.simpleMessage(
      "Exams Filter Settings",
    ),
    "exams_intro_message": MessageLookupByLibrary.simpleMessage(
      "Stay always updated with your exams",
    ),
    "exit_confirm": MessageLookupByLibrary.simpleMessage(
      "Do you really want to exit?",
    ),
    "expired_password": MessageLookupByLibrary.simpleMessage(
      "Your password has expired",
    ),
    "fail_to_authenticate": MessageLookupByLibrary.simpleMessage(
      "Failed to authenticate",
    ),
    "failed": MessageLookupByLibrary.simpleMessage("Failed"),
    "failed_login": MessageLookupByLibrary.simpleMessage("Login failed"),
    "failed_upload": MessageLookupByLibrary.simpleMessage("Failed to upload"),
    "favorite_filter": MessageLookupByLibrary.simpleMessage("Favorites"),
    "fee_date": MessageLookupByLibrary.simpleMessage("Deadline"),
    "fee_date_description": MessageLookupByLibrary.simpleMessage(
      "Due date for your next payment",
    ),
    "fee_notification": MessageLookupByLibrary.simpleMessage("Fee deadline"),
    "feedback_consent_title": MessageLookupByLibrary.simpleMessage(
      "Consent to data collection",
    ),
    "feedback_description": MessageLookupByLibrary.simpleMessage(
      "Report an issue or suggest an improvement",
    ),
    "feedback_description_section": MessageLookupByLibrary.simpleMessage(
      "Provide a clear and concise title along with a detailed description of the issue or suggestion. The more information you provide, the better we can understand and address your feedback.",
    ),
    "feedback_github_title_section": MessageLookupByLibrary.simpleMessage(
      "Want to see how the app is built? Check out our GitHub",
    ),
    "feedback_images_empty_section": MessageLookupByLibrary.simpleMessage(
      "Attached images will appear here.",
    ),
    "feedback_images_title_section": MessageLookupByLibrary.simpleMessage(
      "Attach images",
    ),
    "feedback_include_diagnostics": MessageLookupByLibrary.simpleMessage(
      "Include recent diagnostic logs",
    ),
    "feedback_privacy_description_section": MessageLookupByLibrary.simpleMessage(
      "Your privacy is important to us. You consent to the collection and use of your feedback and any attached images for the purpose of improving our app. You can choose to provide your email for follow-up, but it is not required.",
    ),
    "feedback_privacy_section": MessageLookupByLibrary.simpleMessage(
      "Privacy and Consent",
    ),
    "feedback_reference": MessageLookupByLibrary.simpleMessage(
      "You cannot recall a sent report in Uni. Keep this reference to request access to or deletion of your report. Check NIFEUP’s privacy information for contact details.",
    ),
    "feedback_review_details": MessageLookupByLibrary.simpleMessage(
      "Crop or cover private details in images before sending. Only the content shown here will be sent to Sentry for NIFEUP to review.",
    ),
    "feedback_type_description_section": MessageLookupByLibrary.simpleMessage(
      "Please choose the category that best describes your feedback to help us address it effectively.",
    ),
    "feedback_type_title_section": MessageLookupByLibrary.simpleMessage(
      "Select the type of feedback",
    ),
    "files": MessageLookupByLibrary.simpleMessage("Files"),
    "first_year_registration": MessageLookupByLibrary.simpleMessage(
      "Year of first registration: ",
    ),
    "floor": MessageLookupByLibrary.simpleMessage("Floor"),
    "floors": MessageLookupByLibrary.simpleMessage("Floors"),
    "forgot_password": MessageLookupByLibrary.simpleMessage("Forgot password?"),
    "frequency": MessageLookupByLibrary.simpleMessage("Eligibility for exams"),
    "general_history": MessageLookupByLibrary.simpleMessage("General History"),
    "generate_reference": MessageLookupByLibrary.simpleMessage(
      "Generate reference",
    ),
    "geral_registration": MessageLookupByLibrary.simpleMessage(
      "General Registration",
    ),
    "goi": MessageLookupByLibrary.simpleMessage(
      "Psychology and Guidance Service",
    ),
    "identification_documents": MessageLookupByLibrary.simpleMessage(
      "Identification Documents",
    ),
    "improvement_registration": MessageLookupByLibrary.simpleMessage(
      "Enrollment for Improvement",
    ),
    "increment": MessageLookupByLibrary.simpleMessage("Increment 1,00€"),
    "instructor": MessageLookupByLibrary.simpleMessage("Instructor"),
    "instructors": MessageLookupByLibrary.simpleMessage("Instructors"),
    "interest_on_late_payments": MessageLookupByLibrary.simpleMessage(
      "Interest on late payments",
    ),
    "internet_status_exception": MessageLookupByLibrary.simpleMessage(
      "Check your internet connection",
    ),
    "invalid_credentials": MessageLookupByLibrary.simpleMessage(
      "Invalid credentials",
    ),
    "keep_login": MessageLookupByLibrary.simpleMessage("Remember me"),
    "language": MessageLookupByLibrary.simpleMessage("Language"),
    "last_refresh_time": m1,
    "last_timestamp": m2,
    "leave_feedback": MessageLookupByLibrary.simpleMessage("Leave feedback"),
    "lectures": MessageLookupByLibrary.simpleMessage("Lectures"),
    "library": MessageLookupByLibrary.simpleMessage("Library"),
    "library_building": MessageLookupByLibrary.simpleMessage(
      "Building C (Library)",
    ),
    "library_occupation": MessageLookupByLibrary.simpleMessage(
      "Library Occupation",
    ),
    "load_error": MessageLookupByLibrary.simpleMessage(
      "Error loading the information",
    ),
    "loading_terms": MessageLookupByLibrary.simpleMessage(
      "Loading Terms and Conditions...",
    ),
    "location": MessageLookupByLibrary.simpleMessage("Location"),
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "login_with_credentials": MessageLookupByLibrary.simpleMessage(
      "Login with credentials",
    ),
    "logout": MessageLookupByLibrary.simpleMessage("Log out"),
    "lunch": MessageLookupByLibrary.simpleMessage("Lunch"),
    "map": MessageLookupByLibrary.simpleMessage("Map"),
    "map_intro_message": MessageLookupByLibrary.simpleMessage(
      "Explore the campus with our interactive map",
    ),
    "menus": MessageLookupByLibrary.simpleMessage("Menus"),
    "min_value_reference": MessageLookupByLibrary.simpleMessage(
      "Minimum value: 1,00 €",
    ),
    "multimedia_center": MessageLookupByLibrary.simpleMessage(
      "Multimedia center",
    ),
    "nationalities": MessageLookupByLibrary.simpleMessage("Nationalities"),
    "nationality": MessageLookupByLibrary.simpleMessage("Nationality"),
    "nav_title": m3,
    "news": MessageLookupByLibrary.simpleMessage("News"),
    "nextclasses": MessageLookupByLibrary.simpleMessage(
      "Here are your classes for ",
    ),
    "no": MessageLookupByLibrary.simpleMessage("No"),
    "noExamsScheduled": MessageLookupByLibrary.simpleMessage(
      "No exams scheduled",
    ),
    "noInstructors": MessageLookupByLibrary.simpleMessage(
      "No instructors assigned",
    ),
    "no_app": MessageLookupByLibrary.simpleMessage(
      "No app found to open the file",
    ),
    "no_class": MessageLookupByLibrary.simpleMessage(
      "There are no classes to display",
    ),
    "no_classes": MessageLookupByLibrary.simpleMessage("No classes to present"),
    "no_classes_on": MessageLookupByLibrary.simpleMessage(
      "You don\'t have classes on",
    ),
    "no_classes_on_weekend": MessageLookupByLibrary.simpleMessage(
      "You don\'t have classes on",
    ),
    "no_classes_this_week": MessageLookupByLibrary.simpleMessage(
      "You have no classes this week",
    ),
    "no_classes_today": MessageLookupByLibrary.simpleMessage(
      "You don\'t have any more classes today.",
    ),
    "no_college": MessageLookupByLibrary.simpleMessage("no college"),
    "no_course_unit_classes": MessageLookupByLibrary.simpleMessage(
      "No classes have been assigned to this course unit yet",
    ),
    "no_course_unit_info": MessageLookupByLibrary.simpleMessage(
      "This course unit has no information available yet",
    ),
    "no_course_units": MessageLookupByLibrary.simpleMessage(
      "No course units in the selected period",
    ),
    "no_courses": MessageLookupByLibrary.simpleMessage(
      "No courses we\'re found",
    ),
    "no_courses_description": MessageLookupByLibrary.simpleMessage(
      "Try to refresh the page",
    ),
    "no_current_account_info": MessageLookupByLibrary.simpleMessage(
      "Try refreshing the page or check back later.",
    ),
    "no_data": MessageLookupByLibrary.simpleMessage(
      "There is no data to show at this time",
    ),
    "no_date": MessageLookupByLibrary.simpleMessage("No date"),
    "no_events": MessageLookupByLibrary.simpleMessage("No events found"),
    "no_exams": MessageLookupByLibrary.simpleMessage(
      "You have no exams scheduled\n",
    ),
    "no_exams_label": MessageLookupByLibrary.simpleMessage(
      "Looks like you are on vacation!",
    ),
    "no_favorite_restaurants": MessageLookupByLibrary.simpleMessage(
      "No favorite restaurants open",
    ),
    "no_files": MessageLookupByLibrary.simpleMessage(
      "There are no files attached",
    ),
    "no_files_found": MessageLookupByLibrary.simpleMessage("No files found"),
    "no_files_label": MessageLookupByLibrary.simpleMessage(
      "You have nothing to see!",
    ),
    "no_history_label": MessageLookupByLibrary.simpleMessage(
      "Nothing here yet",
    ),
    "no_history_sublabel": MessageLookupByLibrary.simpleMessage(
      "Your payment history will appear here.",
    ),
    "no_info": MessageLookupByLibrary.simpleMessage(
      "There is no information to display",
    ),
    "no_info_description": MessageLookupByLibrary.simpleMessage(
      "Try to refresh the page",
    ),
    "no_internet": MessageLookupByLibrary.simpleMessage(
      "It looks like you\'re offline",
    ),
    "no_library_info": MessageLookupByLibrary.simpleMessage(
      "No library occupation information available",
    ),
    "no_link": MessageLookupByLibrary.simpleMessage(
      "We couldn\'t open the link",
    ),
    "no_menu_info": MessageLookupByLibrary.simpleMessage(
      "There is no information available about meals",
    ),
    "no_menu_tomorrow": MessageLookupByLibrary.simpleMessage(
      "Tomorrow\'s Menu Unavailable",
    ),
    "no_menus": MessageLookupByLibrary.simpleMessage(
      "There are no meals available",
    ),
    "no_name_course": MessageLookupByLibrary.simpleMessage("Unnamed course"),
    "no_news": MessageLookupByLibrary.simpleMessage("No news to display"),
    "no_pending_label": MessageLookupByLibrary.simpleMessage("All caught up!"),
    "no_pending_sublabel": MessageLookupByLibrary.simpleMessage(
      "You have no pending payments.",
    ),
    "no_places_info": MessageLookupByLibrary.simpleMessage(
      "There is no information available about places",
    ),
    "no_print_info": MessageLookupByLibrary.simpleMessage(
      "No print balance information",
    ),
    "no_records": MessageLookupByLibrary.simpleMessage("No records"),
    "no_records_for_filter": MessageLookupByLibrary.simpleMessage(
      "No records for this filter.",
    ),
    "no_references": MessageLookupByLibrary.simpleMessage(
      "There are no references to pay",
    ),
    "no_restaurants_available": MessageLookupByLibrary.simpleMessage(
      "There are no restaurants to display",
    ),
    "no_restaurants_available_sublabel": MessageLookupByLibrary.simpleMessage(
      "Bring your lunchbox from home.",
    ),
    "no_results": MessageLookupByLibrary.simpleMessage("No match"),
    "no_selected_courses": MessageLookupByLibrary.simpleMessage(
      "There are no course units to display",
    ),
    "no_selected_exams": MessageLookupByLibrary.simpleMessage(
      "There are no exams to present",
    ),
    "no_trips": MessageLookupByLibrary.simpleMessage(
      "No trips found at the moment",
    ),
    "no_tuition_fees_label": MessageLookupByLibrary.simpleMessage(
      "No tuition fees found",
    ),
    "no_tuition_fees_sublabel": MessageLookupByLibrary.simpleMessage(
      "Your tuition fee records will appear here.",
    ),
    "not_evaluated": MessageLookupByLibrary.simpleMessage("Not evaluated"),
    "notifications": MessageLookupByLibrary.simpleMessage("Notifications"),
    "notifications_intro_message": MessageLookupByLibrary.simpleMessage(
      "Would you like to receive notifications regarding important updates and alerts, including fee deadlines?",
    ),
    "now": MessageLookupByLibrary.simpleMessage("Now"),
    "occurrence_type": MessageLookupByLibrary.simpleMessage(
      "Type of occurrence",
    ),
    "of_month": MessageLookupByLibrary.simpleMessage("of"),
    "open_error": MessageLookupByLibrary.simpleMessage(
      "Error opening the file",
    ),
    "other_links": MessageLookupByLibrary.simpleMessage("Other links"),
    "overview": MessageLookupByLibrary.simpleMessage("Overview"),
    "parking": MessageLookupByLibrary.simpleMessage("Parking"),
    "pass_change_request": MessageLookupByLibrary.simpleMessage(
      "For security reasons, passwords must be changed periodically.",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "pay": MessageLookupByLibrary.simpleMessage("Pay"),
    "pedagogical_surveys": MessageLookupByLibrary.simpleMessage(
      "Pedagogical Surveys",
    ),
    "pedagogical_surveys_description": MessageLookupByLibrary.simpleMessage(
      "Have you already filled out the pedagogical surveys? If not, please take a moment to fill them out. Your feedback is valuable and helps us improve the quality of education at your course.",
    ),
    "pendent_references": MessageLookupByLibrary.simpleMessage(
      "Pending references",
    ),
    "pending": MessageLookupByLibrary.simpleMessage("Pending"),
    "permission_denied": MessageLookupByLibrary.simpleMessage(
      "Permission denied",
    ),
    "personal_assistance": MessageLookupByLibrary.simpleMessage(
      "Face-to-face assistance",
    ),
    "policy_open_error": MessageLookupByLibrary.simpleMessage(
      "Could not open the link. Check your connection and try again.",
    ),
    "policy_pending": MessageLookupByLibrary.simpleMessage(
      "Policies pending publication · NIFEUP website",
    ),
    "press_again": MessageLookupByLibrary.simpleMessage("Press again to exit"),
    "print": MessageLookupByLibrary.simpleMessage("Print"),
    "print_balance": MessageLookupByLibrary.simpleMessage("Print balance"),
    "print_balance_description": MessageLookupByLibrary.simpleMessage(
      "Funds for university printing services",
    ),
    "printer": MessageLookupByLibrary.simpleMessage("Printer"),
    "prints": MessageLookupByLibrary.simpleMessage("Prints"),
    "privacy_action_error": MessageLookupByLibrary.simpleMessage(
      "Could not complete this action. Please try again.",
    ),
    "privacy_boundary": MessageLookupByLibrary.simpleMessage(
      "The export is a readable copy of data currently available to Uni. Manage copies where you save them. Official academic records come from SIGARRA. To correct them, contact the university. NIFEUP handles access and deletion requests for reports you send.",
    ),
    "privacy_contact": MessageLookupByLibrary.simpleMessage(
      "Contact for privacy requests",
    ),
    "privacy_export": MessageLookupByLibrary.simpleMessage(
      "Export my data (.json)",
    ),
    "privacy_policy": MessageLookupByLibrary.simpleMessage("Privacy Policy"),
    "privacy_purge": MessageLookupByLibrary.simpleMessage(
      "Clear all local data",
    ),
    "privacy_purge_details": MessageLookupByLibrary.simpleMessage(
      "This signs you out and removes your saved session, preferences, offline data, downloads and notifications on this device.",
    ),
    "privacy_settings": MessageLookupByLibrary.simpleMessage(
      "Privacy and data",
    ),
    "problem_id": MessageLookupByLibrary.simpleMessage(
      "Brief identification of the problem",
    ),
    "program": MessageLookupByLibrary.simpleMessage("Program"),
    "reference_sigarra_help": MessageLookupByLibrary.simpleMessage(
      "The generated reference data will appear in Sigarra, checking account.\nProfile > Checking Account",
    ),
    "reference_success": MessageLookupByLibrary.simpleMessage(
      "Reference created successfully!",
    ),
    "reject": MessageLookupByLibrary.simpleMessage("Reject"),
    "remaining_instructors": MessageLookupByLibrary.simpleMessage(
      "Remaining Instructors",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Delete"),
    "report_bug": MessageLookupByLibrary.simpleMessage("Report a bug"),
    "report_error": MessageLookupByLibrary.simpleMessage("Report error"),
    "restaurant_main_page": MessageLookupByLibrary.simpleMessage(
      "Do you want to see your favorite restaurants in the main page?",
    ),
    "restaurant_period": m4,
    "restaurants": MessageLookupByLibrary.simpleMessage("Restaurants"),
    "restaurants_intro_message": MessageLookupByLibrary.simpleMessage(
      "Discover campus dining options and menus",
    ),
    "review_feedback": MessageLookupByLibrary.simpleMessage("Review report"),
    "room": MessageLookupByLibrary.simpleMessage("Room"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "schedule": MessageLookupByLibrary.simpleMessage("Schedule"),
    "schedule_intro_message": MessageLookupByLibrary.simpleMessage(
      "Keep track of your daily classes and activities",
    ),
    "school_calendar": MessageLookupByLibrary.simpleMessage("School Calendar"),
    "search_here": MessageLookupByLibrary.simpleMessage("Search here"),
    "see_more": MessageLookupByLibrary.simpleMessage("See more"),
    "select_all": MessageLookupByLibrary.simpleMessage("Select All"),
    "semester": MessageLookupByLibrary.simpleMessage("Semester"),
    "send": MessageLookupByLibrary.simpleMessage("Send"),
    "sent_error": MessageLookupByLibrary.simpleMessage(
      "An error occurred in sending",
    ),
    "services": MessageLookupByLibrary.simpleMessage("Services"),
    "services_intro_message": MessageLookupByLibrary.simpleMessage(
      "Access various campus services at your fingertips",
    ),
    "session_expired": MessageLookupByLibrary.simpleMessage("Session expired"),
    "settings": MessageLookupByLibrary.simpleMessage("Settings"),
    "settings_app_version": m5,
    "shop": MessageLookupByLibrary.simpleMessage("Shop"),
    "skip": MessageLookupByLibrary.simpleMessage("Skip"),
    "snackbar": MessageLookupByLibrary.simpleMessage("Snackbar"),
    "snacks": MessageLookupByLibrary.simpleMessage("Snacks"),
    "some_error": MessageLookupByLibrary.simpleMessage("Some error!"),
    "spotted_an_error": MessageLookupByLibrary.simpleMessage(
      "Something not right?",
    ),
    "statistics": MessageLookupByLibrary.simpleMessage("Statistics"),
    "statistics_distribution_description": MessageLookupByLibrary.simpleMessage(
      "Distribution of passed, failed, and not evaluated students",
    ),
    "statistics_not_found": MessageLookupByLibrary.simpleMessage(
      "No statistics were found for this year or the previous year.",
    ),
    "statistics_year": m6,
    "stores": MessageLookupByLibrary.simpleMessage("Stores"),
    "student_number": MessageLookupByLibrary.simpleMessage("Student Number"),
    "success": MessageLookupByLibrary.simpleMessage("Sent with success"),
    "successful_open": MessageLookupByLibrary.simpleMessage(
      "File opened successfully",
    ),
    "tele_assistance": MessageLookupByLibrary.simpleMessage(
      "Telephone assistance",
    ),
    "tele_personal_assistance": MessageLookupByLibrary.simpleMessage(
      "Face-to-face and telephone assistance",
    ),
    "telemetry_disclosure": MessageLookupByLibrary.simpleMessage(
      "Optional. Sentry receives app errors and performance data. You can change this in Settings.",
    ),
    "telephone": MessageLookupByLibrary.simpleMessage("Telephone"),
    "terms": MessageLookupByLibrary.simpleMessage("Terms and Conditions"),
    "terms_change": MessageLookupByLibrary.simpleMessage(
      "Changes on uni\'s Terms and Conditions",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("Theme"),
    "title": MessageLookupByLibrary.simpleMessage("Title"),
    "today": MessageLookupByLibrary.simpleMessage("today:"),
    "tomorrow": MessageLookupByLibrary.simpleMessage("tomorrow:"),
    "tomorrows_meals": MessageLookupByLibrary.simpleMessage("Tomorrow\'s Menu"),
    "transactions": MessageLookupByLibrary.simpleMessage("Transactions"),
    "try_again": MessageLookupByLibrary.simpleMessage("Try again"),
    "try_different_login": MessageLookupByLibrary.simpleMessage(
      "Having trouble signing in?",
    ),
    "tuition_fees": MessageLookupByLibrary.simpleMessage("Tuition Fees"),
    "uc_info": MessageLookupByLibrary.simpleMessage("Open UC page"),
    "ucs": MessageLookupByLibrary.simpleMessage("UCS"),
    "unable_to_load_data": MessageLookupByLibrary.simpleMessage(
      "Unable to load data",
    ),
    "unavailable": MessageLookupByLibrary.simpleMessage("Unavailable"),
    "until": MessageLookupByLibrary.simpleMessage("Until"),
    "upcoming_due": MessageLookupByLibrary.simpleMessage("Upcoming Due"),
    "user_informations": MessageLookupByLibrary.simpleMessage(
      "Personal Information",
    ),
    "valid_email": MessageLookupByLibrary.simpleMessage(
      "Please enter a valid email",
    ),
    "vending_machine": MessageLookupByLibrary.simpleMessage("Vending Machine"),
    "view_course_details": MessageLookupByLibrary.simpleMessage(
      "View course details",
    ),
    "wc": MessageLookupByLibrary.simpleMessage("WC"),
    "welcome_message": MessageLookupByLibrary.simpleMessage(
      "The UNI team welcomes you and wishes you the best of luck on your course!",
    ),
    "welcome_title": MessageLookupByLibrary.simpleMessage(
      "Welcome to university!",
    ),
    "widget_prompt": MessageLookupByLibrary.simpleMessage(
      "Choose a widget to add to your personal area:",
    ),
    "wrong_credentials_exception": MessageLookupByLibrary.simpleMessage(
      "Invalid credentials",
    ),
    "year": MessageLookupByLibrary.simpleMessage("Year"),
    "yes": MessageLookupByLibrary.simpleMessage("Yes"),
  };
}

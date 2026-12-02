import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:uni/generated/l10n.dart';
import 'package:uni/observability/feedback.dart';
import 'package:uni/observability/telemetry.dart';
import 'package:uni/utils/navigation_items.dart';
import 'package:uni/view/about/widgets/policy_links.dart';
import 'package:uni/view/bug_report/widgets/text_field.dart';
import 'package:uni/view/widgets/pages_layouts/secondary/secondary.dart';
import 'package:uni/view/widgets/toast_message.dart';
import 'package:uni/view/widgets/uni_action_dialog.dart';
import 'package:uni_ui/cards/generic_card.dart';
import 'package:uni_ui/icons.dart';
import 'package:url_launcher/url_launcher.dart';

class BugReportPageView extends ConsumerStatefulWidget {
  const BugReportPageView({super.key});

  @override
  ConsumerState<BugReportPageView> createState() => BugReportPageViewState();
}

/// Manages the 'Bugs and sugestions' section of the app.
class BugReportPageViewState extends SecondaryPageViewState<BugReportPageView> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    loadBugClassList();
  }

  @override
  void initState() {
    super.initState();
  }

  final bugDescriptions = <int, String>{
    0: 'bug_description_visual_detail',
    1: 'bug_description_error',
    2: 'bug_description_Suggestion',
    3: 'bug_description_unexpected_behaviour',
    4: 'bug_description_other',
  };

  List<DropdownMenuItem<int>> bugList = [];
  List<Uint8List> pickedFiles = [];

  var _selectedBug = 0;
  String _draftSalt = SentryId.newId().toString();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final emailController = TextEditingController();

  var _isButtonTapped = false;
  var _isConsentGiven = false;

  static final _formKey = GlobalKey<FormState>();

  // TODO (thePeras): This is weird, we should change
  void loadBugClassList() {
    final bugD = {
      0: S.of(context).bug_description_visual_detail,
      1: S.of(context).bug_description_error,
      2: S.of(context).bug_description_Suggestion,
      3: S.of(context).bug_description_unexpected_behaviour,
      4: S.of(context).bug_description_other,
    };

    bugList = bugD.entries
        .map(
          (entry) =>
              DropdownMenuItem(value: entry.key, child: Text(entry.value)),
        )
        .toList();
  }

  @override
  Widget getBody(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 20,
            children: <Widget>[
              // Header section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    S.of(context).feedback_type_title_section,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    S.of(context).feedback_type_description_section,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),

              GenericCard(
                tooltip: S.of(context).feedback_type_title_section,
                margin: EdgeInsets.zero,
                child: DropdownButton<int>(
                  underline: const SizedBox(),
                  isDense: true,
                  isExpanded: true,
                  style: Theme.of(context).textTheme.bodyMedium,
                  borderRadius: BorderRadius.circular(20),
                  dropdownColor: Theme.of(context).colorScheme.secondary,
                  value: _selectedBug,
                  onChanged: (newValue) {
                    setState(() {
                      _selectedBug = newValue ?? 0;
                    });
                  },
                  items: bugList,
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    S.of(context).description,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    S.of(context).feedback_description_section,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),

              FormTextField(
                titleController,
                maxLines: 3,
                maxLength: 180,
                hintText: S.of(context).problem_id,
                labelText: S.of(context).title,
              ),

              FormTextField(
                descriptionController,
                minLines: 3,
                maxLines: 5,
                maxLength: 1900,
                hintText: S.of(context).bug_description,
                labelText: S.of(context).description,
              ),

              GenericCard(
                tooltip: S.of(context).feedback_images_title_section,
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          S.of(context).feedback_images_title_section,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        GestureDetector(
                          onTap: uploadImages,
                          child: Icon(
                            Icons.add,
                            color: Theme.of(context).colorScheme.onSecondary,
                          ),
                        ),
                      ],
                    ),
                    if (pickedFiles.isEmpty)
                      Center(
                        child: Text(
                          S.of(context).feedback_images_empty_section,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    if (pickedFiles.isNotEmpty)
                      GridView.count(
                        crossAxisCount: 3,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        children: [
                          for (final (index, bytes) in pickedFiles.indexed)
                            Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.memory(bytes, fit: BoxFit.cover),
                                Align(
                                  alignment: Alignment.topRight,
                                  child: IconButton.filledTonal(
                                    tooltip: MaterialLocalizations.of(
                                      context,
                                    ).deleteButtonTooltip,
                                    onPressed: _isButtonTapped
                                        ? null
                                        : () => setState(
                                            () => pickedFiles.removeAt(index),
                                          ),
                                    icon: const Icon(Icons.close),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                  ],
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    S.of(context).feedback_privacy_section,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    S.of(context).feedback_privacy_description_section,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const PolicyLinks(showTerms: false),
                ],
              ),

              FormTextField(
                emailController,
                maxLines: 2,
                description: S.of(context).contact,
                labelText: S.of(context).desired_email,
                isOptional: true,
                formatValidator: (value) {
                  if (value == null || value.isEmpty) {
                    return null;
                  }
                  return EmailValidator.validate(value)
                      ? null
                      : S.of(context).valid_email;
                },
              ),

              GenericCard(
                tooltip: S.of(context).feedback_consent_title,
                margin: EdgeInsets.zero,
                child: CheckboxListTile(
                  value: _isConsentGiven,
                  onChanged: (newValue) {
                    setState(() {
                      _isConsentGiven = newValue ?? false;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.trailing,
                  activeColor: Theme.of(context).colorScheme.onSecondary,
                  checkColor: Theme.of(context).colorScheme.secondary,
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.onSecondary,
                  ),
                  title: Text(
                    S.of(context).consent,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
              GenericCard(
                tooltip: S.of(context).feedback_github_title_section,
                margin: EdgeInsets.zero,
                child: InkWell(
                  onTap: () async {
                    final uri = Uri.parse('https://github.com/NIAEFEUP/uni');
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        UniIcon(
                          UniIcons.github,
                          size: 30,
                          color: Theme.of(context).colorScheme.onSecondary,
                        ),
                        const SizedBox(width: 25),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                S.of(context).feedback_github_title_section,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              Text(
                                'github.com/NIAEFEUP/uni',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSecondary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.open_in_new,
                          size: 25,
                          color: Theme.of(context).colorScheme.onSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    shape: RoundedSuperellipseBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    backgroundColor: _isConsentGiven
                        ? Theme.of(context).colorScheme.onSecondary
                        : Theme.of(context).disabledColor,
                    disabledBackgroundColor: Theme.of(context).disabledColor,
                  ),
                  onPressed: !_isConsentGiven || _isButtonTapped
                      ? null
                      : () {
                          if (_formKey.currentState!.validate() &&
                              !_isButtonTapped) {
                            if (!FocusScope.of(context).hasPrimaryFocus) {
                              FocusScope.of(context).unfocus();
                            }
                            submitBugReport();
                          }
                        },
                  child: Text(
                    S.of(context).review_feedback,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Future<void> onRefresh() async {}

  @override
  String? getTitle() =>
      S.of(context).nav_title(NavigationItem.navBugreport.route);

  Future<void> uploadImages() async {
    if (_isButtonTapped) {
      return;
    }
    try {
      final files = await ImagePicker().pickMultiImage(
        limit: FeedbackSubmission.maxImages,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (files.isEmpty) {
        return;
      }
      final sanitized = <Uint8List>[];
      final temporary = await getTemporaryDirectory();
      try {
        for (final file in files.take(FeedbackSubmission.maxImages)) {
          sanitized.add(
            await compute(
              FeedbackSubmission.sanitizeImage,
              await file.readAsBytes(),
            ),
          );
        }
      } finally {
        for (final picked in files) {
          final file = File(picked.path);
          if ((path.isWithin(temporary.path, file.path) ||
                  path.isWithin(Directory.systemTemp.path, file.path)) &&
              file.existsSync()) {
            await file.delete();
          }
        }
      }
      if (!mounted) {
        return;
      }
      setState(() {
        pickedFiles = sanitized;
      });
    } catch (_) {
      if (mounted) {
        await ToastMessage.error(context, S.of(context).failed_upload);
      }
    }
  }

  Future<void> submitBugReport() async {
    if (_isButtonTapped) {
      return;
    }
    setState(() => _isButtonTapped = true);
    final message =
        '${titleController.text.trim()}\n${descriptionController.text.trim()}';
    final email = emailController.text.trim();
    final images = List<Uint8List>.of(pickedFiles);
    final diagnostics = Telemetry.diagnostics;
    final category = bugDescriptions[_selectedBug]!;
    var attachDiagnostics = false;
    try {
      final approved = await showDialog<bool>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, update) => UniActionDialog(
            title: S.of(context).review_feedback,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Theme.of(context).colorScheme.onSecondaryFixed,
                      ),
                      bottom: BorderSide(
                        color: Theme.of(context).colorScheme.onSecondaryFixed,
                      ),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Text(
                        titleController.text.trim(),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(descriptionController.text.trim()),
                      if (email.isNotEmpty) Text(email),
                    ],
                  ),
                ),
                if (images.isNotEmpty)
                  Text(S.of(context).feedback_review_details),
                for (final bytes in images) Image.memory(bytes, height: 100),
                if (diagnostics.isNotEmpty)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: attachDiagnostics,
                    onChanged: (value) =>
                        update(() => attachDiagnostics = value ?? false),
                    activeColor: Theme.of(context).colorScheme.onSecondary,
                    checkColor: Theme.of(context).colorScheme.secondary,
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.onSecondary,
                    ),
                    title: Text(
                      S.of(context).feedback_include_diagnostics,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                if (attachDiagnostics) SelectableText(diagnostics),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  MaterialLocalizations.of(context).cancelButtonLabel,
                ),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(S.of(context).send),
              ),
            ],
          ),
        ),
      );

      if (approved != true || !mounted) {
        return;
      }
      final fingerprint = jsonEncode([
        _draftSalt,
        message,
        email,
        category,
        if (attachDiagnostics) diagnostics,
        for (final image in images) sha256.convert(image).toString(),
      ]);
      final reference = SentryId.fromId(
        sha256.convert(utf8.encode(fingerprint)).toString().substring(0, 32),
      );
      await FeedbackSubmission.send(
        reference: reference,
        message: message,
        category: category,
        email: email.isEmpty ? null : email,
        diagnostics: attachDiagnostics ? diagnostics : null,
        images: images,
      );
      if (!mounted) {
        return;
      }
      clearForm();
      await showDialog<void>(
        context: context,
        builder: (context) => UniActionDialog(
          title: S.of(context).success,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(S.of(context).feedback_reference),
              const SizedBox(height: 8),
              SelectableText(reference.toString()),
              const PolicyLinks(showTerms: false),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: reference.toString()),
                );
                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              child: Text(MaterialLocalizations.of(context).copyButtonLabel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(MaterialLocalizations.of(context).closeButtonLabel),
            ),
          ],
        ),
      );
    } catch (_) {
      if (mounted) {
        await ToastMessage.error(context, S.of(context).sent_error);
      }
    } finally {
      if (mounted) {
        setState(() => _isButtonTapped = false);
      }
    }
  }

  void clearForm() {
    titleController.clear();
    descriptionController.clear();
    emailController.clear();
    _draftSalt = SentryId.newId().toString();

    if (!mounted) {
      return;
    }
    setState(() {
      pickedFiles.clear();
      _selectedBug = 0;
      _isConsentGiven = false;
    });
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    emailController.dispose();
    super.dispose();
  }
}

import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/project_editor.dart';

class ProjectValidationIssue {
  final int section;
  final String field, message;
  final String? questionKey;
  final bool error;
  const ProjectValidationIssue(
    this.section,
    this.field,
    this.message, {
    this.questionKey,
    this.error = false,
  });
}

List<ProjectValidationIssue> projectValidationIssues(
  ProjectEditorDocument d,
  AppLocalizations l,
) {
  final issues = <ProjectValidationIssue>[];
  if (!d.validName)
    issues.add(
      ProjectValidationIssue(
        0,
        'name',
        l.editorNameInvalid,
        error: d.name.length > 200,
      ),
    );
  if (d.data['_cover_error'] == true) {
    issues.add(ProjectValidationIssue(0, 'cover', l.uxCoverError, error: true));
  } else if (!d.hasCover) {
    issues.add(ProjectValidationIssue(0, 'cover', l.uxMissingCover));
  }
  if (!editorHasText(d.data['description']))
    issues.add(
      ProjectValidationIssue(0, 'description', l.uxMissingDescription),
    );
  if (d.ids('topic').isEmpty)
    issues.add(ProjectValidationIssue(0, 'topics', l.uxMissingTopics));
  if (d.questions.isEmpty)
    issues.add(ProjectValidationIssue(1, 'form', l.uxMissingQuestion));
  for (final q in d.questions) {
    if (!editorHasText(q.data['question_text']))
      issues.add(
        ProjectValidationIssue(
          1,
          'question_text',
          l.uxQuestionText,
          questionKey: q.localKey,
        ),
      );
    if (ProjectQuestionType.fromCode(q.code) == null)
      issues.add(
        ProjectValidationIssue(
          1,
          'question_type',
          l.editorQuestionInvalid,
          questionKey: q.localKey,
          error: true,
        ),
      );
    if (q.choice && !q.valid && editorHasText(q.data['question_text']))
      issues.add(
        ProjectValidationIssue(
          1,
          'options',
          l.uxQuestionOptions,
          questionKey: q.localKey,
          error: true,
        ),
      );
  }
  if (d.data['is_global'] == false &&
      (d.data['countries'] as List? ?? []).isEmpty)
    issues.add(ProjectValidationIssue(2, 'countries', l.uxCountryMissing));
  if (d.data['is_private'] == true &&
      (d.serverId == null ||
          d.dirty.contains('is_private') ||
          d.dirty.contains('raw_password')) &&
      (d.data['raw_password']?.toString().trim().isEmpty ?? true))
    issues.add(ProjectValidationIssue(2, 'privacy', l.uxPasswordMissing));
  return issues;
}

/// Used on review navigation. The page eagerly builds its fields for this
/// route so ensureVisible can find even a field below the initial viewport.
class EditorFieldFocus extends StatefulWidget {
  final bool selected;
  final String? message;
  final Widget child;
  const EditorFieldFocus({
    super.key,
    required this.child,
    this.selected = false,
    this.message,
  });
  @override
  State<EditorFieldFocus> createState() => _EditorFieldFocusState();
}

class _EditorFieldFocusState extends State<EditorFieldFocus> {
  @override
  void initState() {
    super.initState();
    _locate();
  }

  @override
  void didUpdateWidget(covariant EditorFieldFocus oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.selected && widget.selected) _locate();
  }

  void _locate() {
    if (widget.selected)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted)
          Scrollable.ensureVisible(
            context,
            alignment: .15,
            duration: const Duration(milliseconds: 220),
          );
      });
  }

  @override
  Widget build(BuildContext context) => Container(
    key: widget.selected ? const ValueKey('editor-highlighted-field') : null,
    padding: widget.selected ? const EdgeInsets.all(12) : EdgeInsets.zero,
    decoration: widget.selected
        ? BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xffbb7900), width: 2),
            color: const Color(0xffffc14c).withValues(alpha: .08),
          )
        : null,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.child,
        if (widget.selected && widget.message != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              widget.message!,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    ),
  );
}

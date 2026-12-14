import '../theme/screen_insets.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/project_editor.dart';
import '../services/project_editor_controller.dart';
import '../theme/app_icons.dart';
import '../widgets/project_editor_widgets.dart';
import '../widgets/project_validation.dart';
import 'project_question_editor_screen.dart';

class ProjectFormBuilderScreen extends StatelessWidget {
  final ProjectEditorController controller;
  final ProjectValidationIssue? initialIssue;
  const ProjectFormBuilderScreen({
    super.key,
    required this.controller,
    this.initialIssue,
  });

  Future<void> _edit(BuildContext context, ProjectQuestion question) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ProjectQuestionEditorScreen(
          question: question,
          onSave: controller.save,
          onChanged: (changed) {
            controller.setQuestions([
              for (final current in controller.document.questions)
                current.localKey == changed.localKey ? changed : current,
            ]);
          },
        ),
      ),
    );
  }

  Future<void> _add(BuildContext context) async {
    final l = AppLocalizations.of(context)!;
    final type = await showModalBottomSheet<ProjectQuestionType>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .85,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const ScreenInsets.all(20),
            children: [
              Text(
                l.editorAddQuestion,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              for (final type in ProjectQuestionType.values)
                ProjectEditorTile(
                  title: projectQuestionLabel(l, type.code),
                  icon: projectQuestionIcon(type.code),
                  onTap: () => Navigator.pop(context, type),
                ),
            ],
          ),
        ),
      ),
    );
    if (type == null || !context.mounted || !controller.formEditable) return;
    final question = ProjectQuestion.empty(type);
    controller.setQuestions([...controller.document.questions, question]);
    await _edit(context, question);
  }

  void _move(int from, int to) {
    final questions = [...controller.document.questions];
    questions.insert(to, questions.removeAt(from));
    controller.setQuestions(questions);
  }

  Future<void> _action(BuildContext context, String action, int i) async {
    final questions = [...controller.document.questions];
    switch (action) {
      case 'edit':
        await _edit(context, questions[i]);
      case 'duplicate':
        questions.insert(i + 1, questions[i].copy(duplicate: true));
        controller.setQuestions(questions);
      case 'up':
        _move(i, i - 1);
      case 'down':
        _move(i, i + 1);
      case 'delete':
        final l = AppLocalizations.of(context)!;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l.delete),
            content: Text(questions[i].text),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l.delete),
              ),
            ],
          ),
        );
        if (confirmed == true && controller.formEditable) {
          controller.setQuestions(
            [...controller.document.questions]..removeAt(i),
          );
        }
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final l = AppLocalizations.of(context)!;
      final d = controller.document;
      return Scaffold(
        appBar: ProjectEditorAppBar(title: l.editorForm),
        body: SafeArea(
          top: false,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const ScreenInsets.fromLTRB(20, 14, 20, 8),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ProjectEditorSaveStatus(controller),
                      Text(l.editorFormHint),
                      const SizedBox(height: 16),
                      if (!controller.formEditable)
                        ProjectEditorNotice(
                          d.structureLocked
                              ? l.editorStructureLocked
                              : d.hasObservations
                              ? l.editorLegacyObservations
                              : l.editorNoPermission,
                        ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const ScreenInsets.symmetric(horizontal: 20),
                sliver: SliverReorderableList(
                  itemCount: d.questions.length,
                  onReorderItem: (oldIndex, newIndex) {
                    if (!controller.formEditable) return;
                    _move(oldIndex, newIndex);
                  },
                  itemBuilder: (context, i) {
                    final question = d.questions[i];
                    final tile = Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        leading: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (controller.formEditable)
                              const Icon(AppIcons.drag, size: 18),
                            const SizedBox(width: 8),
                            Icon(
                              projectQuestionIcon(question.code),
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ],
                        ),
                        title: Text(
                          question.text.isEmpty
                              ? l.editorQuestion
                              : question.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${projectQuestionLabel(l, question.code)} · '
                          '${question.mandatory ? l.editorMandatory : l.editorOptional}'
                          '${question.valid ? '' : ' · ${l.editorMissing}'}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        onTap: controller.formEditable
                            ? () => _edit(context, question)
                            : null,
                        trailing: !controller.formEditable
                            ? null
                            : PopupMenuButton<String>(
                                tooltip: l.projectOptions,
                                icon: const Icon(AppIcons.projectOptions),
                                onSelected: (value) =>
                                    _action(context, value, i),
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text(l.editorEditQuestion),
                                  ),
                                  PopupMenuItem(
                                    value: 'duplicate',
                                    child: Text(l.editorDuplicate),
                                  ),
                                  if (i > 0)
                                    PopupMenuItem(
                                      value: 'up',
                                      child: Text(l.editorMoveUp),
                                    ),
                                  if (i + 1 < d.questions.length)
                                    PopupMenuItem(
                                      value: 'down',
                                      child: Text(l.editorMoveDown),
                                    ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text(l.delete),
                                  ),
                                ],
                              ),
                      ),
                    );
                    return controller.formEditable
                        ? ReorderableDelayedDragStartListener(
                            key: ValueKey(question.localKey),
                            index: i,
                            child: tile,
                          )
                        : KeyedSubtree(
                            key: ValueKey(question.localKey),
                            child: tile,
                          );
                  },
                ),
              ),
              SliverPadding(
                padding: const ScreenInsets.all(20),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (controller.formEditable)
                        EditorFieldFocus(
                          selected:
                              initialIssue?.field == 'form' &&
                              d.questions.isEmpty,
                          message: l.uxMissingQuestion,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.primary,
                              foregroundColor: Theme.of(
                                context,
                              ).colorScheme.onPrimary,
                              minimumSize: const Size(48, 48),
                              textStyle: Theme.of(context).textTheme.labelLarge,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () => _add(context),
                            icon: const Icon(AppIcons.add),
                            label: Text(l.editorAddQuestion),
                          ),
                        ),
                      const SizedBox(height: 24),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            AppIcons.info,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l.editorReorder,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

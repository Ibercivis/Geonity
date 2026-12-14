import '../theme/screen_insets.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/project_editor.dart';
import '../theme/app_icons.dart';
import '../widgets/project_editor_widgets.dart';
import '../widgets/project_validation.dart';

class ProjectQuestionEditorScreen extends StatefulWidget {
  final ProjectQuestion question;
  final ProjectValidationIssue? initialIssue;
  final ValueChanged<ProjectQuestion> onChanged;
  final Future<void> Function() onSave;
  const ProjectQuestionEditorScreen({
    super.key,
    required this.question,
    this.initialIssue,
    required this.onChanged,
    required this.onSave,
  });
  @override
  State<ProjectQuestionEditorScreen> createState() =>
      _ProjectQuestionEditorScreenState();
}

class _ProjectQuestionEditorScreenState
    extends State<ProjectQuestionEditorScreen> {
  late final ProjectQuestion _question = widget.question.copy();
  late final _text = TextEditingController(text: _question.text);
  late final _help = TextEditingController(text: _question.help);
  bool _invalid = false;
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    _help.dispose();
    super.dispose();
  }

  void _change(VoidCallback change) {
    setState(change);
    widget.onChanged(_question.copy());
  }

  Future<void> _save() async {
    if (!_question.valid) {
      setState(() => _invalid = true);
      return;
    }
    setState(() => _saving = true);
    await widget.onSave();
    if (mounted) Navigator.pop(context);
  }

  Future<void> _type() async {
    final l = AppLocalizations.of(context)!;
    final selected = await showModalBottomSheet<ProjectQuestionType>(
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
    if (selected != null && mounted) {
      _change(() => _question.data['answer_type'] = selected.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final options = _question.choices;
    return ProjectEditorPage(
      title: l.editorEditQuestion,
      eager: widget.initialIssue != null,
      footer: FilledButton(
        onPressed: _saving ? null : _save,
        child: Text(l.save),
      ),
      children: [
        ProjectEditorTile(
          title: projectQuestionLabel(l, _question.code),
          icon: projectQuestionIcon(_question.code),
          onTap: _type,
        ),
        const SizedBox(height: 12),
        EditorFieldFocus(
          selected:
              widget.initialIssue?.field == 'question_text' &&
              !editorHasText(_question.data['question_text']),
          message: widget.initialIssue?.message,
          child: TextField(
            controller: _text,
            textCapitalization: TextCapitalization.sentences,
            maxLines: null,
            decoration: InputDecoration(labelText: '${l.editorQuestion} *'),
            onChanged: (v) => _change(
              () => _question.data['question_text'] = editorReplaceDefault(
                _question.data['question_text'],
                v,
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        TextField(
          controller: _help,
          maxLines: 3,
          decoration: InputDecoration(labelText: l.editorHelp),
          onChanged: (v) => _change(
            () => _question.data['question_help'] = editorReplaceDefault(
              _question.data['question_help'],
              v,
            ),
          ),
        ),
        const SizedBox(height: 18),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l.editorRequired),
          value: _question.mandatory,
          onChanged: (v) => _change(() => _question.data['mandatory'] = v),
        ),
        if (_question.choice) ...[
          const SizedBox(height: 18),
          EditorFieldFocus(
            selected:
                widget.initialIssue?.field == 'options' && !_question.valid,
            message: widget.initialIssue?.message,
            child: Text(
              l.editorOptions,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 10),
          for (final (i, option) in options.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              key: ValueKey(
                                '${_question.localKey}-label-$i-${options.length}',
                              ),
                              initialValue: editorDefaultText(option['label']),
                              decoration: InputDecoration(
                                labelText: l.editorOptionLabel,
                              ),
                              onChanged: (v) => _change(() {
                                options[i]['label'] = editorReplaceDefault(
                                  option['label'],
                                  v,
                                );
                                _question.data['choices'] = options;
                              }),
                            ),
                          ),
                          IconButton(
                            tooltip: l.delete,
                            icon: const Icon(AppIcons.delete),
                            onPressed: () => _change(() {
                              options.removeAt(i);
                              _question.data['choices'] = options;
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: ValueKey(
                          '${_question.localKey}-value-$i-${options.length}',
                        ),
                        initialValue: option['value']?.toString() ?? '',
                        decoration: InputDecoration(
                          labelText: l.editorOptionValue,
                        ),
                        onChanged: (v) => _change(() {
                          options[i]['value'] = v;
                          _question.data['choices'] = options;
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          OutlinedButton.icon(
            onPressed: () => _change(() {
              options.add({
                'value': '',
                'label': {'default': ''},
              });
              _question.data['choices'] = options;
            }),
            icon: const Icon(AppIcons.add),
            label: Text(l.editorAddOption),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(l.editorAllowOther),
            value: _question.data['allow_other'] == true,
            onChanged: (v) => _change(() => _question.data['allow_other'] = v),
          ),
        ],
        if (_invalid)
          ProjectEditorNotice(l.editorQuestionInvalid, warning: true),
      ],
    );
  }
}

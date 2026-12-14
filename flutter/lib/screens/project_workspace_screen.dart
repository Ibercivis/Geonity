import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
import '../models/project_detail.dart';
import '../models/project_editor.dart';
import '../services/organization_service.dart';
import '../services/project_editor_controller.dart';
import '../services/project_editor_service.dart';
import '../services/project_service.dart';
import '../theme/app_icons.dart';
import '../services/project_cover_service.dart';
import '../services/project_map_preferences.dart';
import '../widgets/project_validation.dart';
import '../widgets/project_topic_selector.dart';
import '../utils/multilingual_utils.dart';
import '../widgets/html_rich_editor.dart';
import '../widgets/project_detail_content.dart';
import '../widgets/project_editor_widgets.dart';
import 'map_screen.dart';
import 'project_form_builder_screen.dart';
import 'project_question_editor_screen.dart';

/// Entry point for both new drafts and existing projects. The original public
/// CreateProjectScreen route remains the integration point for the app.
class ProjectWorkspaceScreen extends StatefulWidget {
  final int? projectId;
  final String? localDraftId;
  final ProjectDraftStore? store;
  const ProjectWorkspaceScreen({
    super.key,
    this.projectId,
    this.localDraftId,
    this.store,
  });
  @override
  State<ProjectWorkspaceScreen> createState() => _ProjectWorkspaceScreenState();
}

class _ProjectWorkspaceScreenState extends State<ProjectWorkspaceScreen>
    with WidgetsBindingObserver {
  final _name = TextEditingController();
  ProjectDraftStore? _store;
  ProjectEditorController? _controller;
  List<ProjectEditorDocument> _drafts = [];
  bool _loading = true;
  bool _creating = false;
  bool _nameInvalid = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _name.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      final controller = _controller;
      if (controller != null) unawaited(controller.save());
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    ProjectEditorService? service;
    try {
      _store =
          widget.store ??
          ProjectDraftStore(await ProjectDraftStore.currentOwner());
      _drafts = await _store!.list();
      final saved = _drafts
          .where(
            (d) => widget.localDraftId != null
                ? d.localId == widget.localDraftId
                : widget.projectId != null && d.serverId == widget.projectId,
          )
          .firstOrNull;
      var document = saved;
      var offline = false;
      var conflict = false;
      service = ProjectEditorService();
      final id = widget.projectId ?? saved?.serverId;
      if (id != null) {
        try {
          final data = await service.load(id);
          if (data['is_creator'] != true && data['is_admin'] != true) {
            throw const ProjectEditorFailure('permission', 403);
          }
          if (saved != null && saved.dirty.isNotEmpty) {
            conflict = saved.baseUpdatedAt != data['updated_at'];
            // Always use the latest authority/status, even when restoring edits.
            for (final key in [
              'is_creator',
              'is_admin',
              'draft',
              'published_at',
              'has_observations',
              'contributions',
            ]) {
              if (data.containsKey(key)) saved.data[key] = data[key];
            }
          } else {
            final questions = await service.questions(
              data['field_form'] as int?,
            );
            // Only preserve our known raw text if its version still matches.
            if (saved?.baseUpdatedAt == data['updated_at'] && saved != null) {
              for (final key in ['description', 'post_observation_message']) {
                if (saved.data[key] is Map) data[key] = saved.data[key];
              }
            }
            document = ProjectEditorDocument(
              localId: saved?.localId ?? 'server_$id',
              serverId: id,
              data: data,
              questions: questions,
              baseUpdatedAt: data['updated_at'] as String?,
              language: saved?.language ?? 'es',
            );
          }
        } on ProjectEditorFailure catch (error) {
          if (document == null ||
              error.status == 401 ||
              error.status == 403 ||
              error.status == 404) {
            rethrow;
          }
          offline = true;
        } catch (_) {
          if (document == null) rethrow;
          offline = true;
        }
      }
      if (!mounted) {
        service.dispose();
        return;
      }
      if (document?.coverPath != null) {
        try {
          await validateProjectCover(File(document!.coverPath!));
          document.data.remove('_cover_error');
        } catch (_) {
          document!.data['_cover_error'] = true;
        }
      }
      if (!mounted) {
        service.dispose();
        return;
      }
      if (document != null) {
        _controller =
            ProjectEditorController(
                document: document,
                store: _store!,
                service: service,
              )
              ..offline = offline
              ..conflict = conflict
              ..state =
                  document.serverId != null &&
                      document.dirty.isEmpty &&
                      !offline
                  ? ProjectSaveState.synced
                  : ProjectSaveState.local;
      } else {
        service.dispose();
      }
    } catch (error) {
      service?.dispose();
      if (mounted) _loadError = error.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _create() async {
    final text = _name.text.trim();
    if (text.isEmpty || text.length > 200) {
      setState(() => _nameInvalid = true);
      return;
    }
    setState(() => _creating = true);
    final document = ProjectEditorDocument.create(
      text,
      Localizations.localeOf(context).languageCode,
    );
    try {
      await _store!.save(document);
      if (!mounted) return;
      setState(
        () => _controller = ProjectEditorController(
          document: document,
          store: _store!,
          service: ProjectEditorService(),
        )..state = ProjectSaveState.local,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.editorError)),
        );
      }
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (_loading) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_loadError != null) {
      return ProjectEditorPage(
        title: l.createNewProject,
        children: [
          ProjectEditorNotice(l.editorNoPermission, warning: true),
          const SizedBox(height: 16),
          Text(_loadError!),
          TextButton(onPressed: _load, child: Text(l.retry)),
        ],
      );
    }
    if (_controller != null) return ProjectEditorHub(controller: _controller!);
    return ProjectEditorPage(
      title: l.createNewProject,
      footer: FilledButton(
        onPressed: _creating ? null : _create,
        child: Text(l.editorCreate),
      ),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              AppIcons.observe,
              size: 46,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l.editorStart,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontSize: 27),
        ),
        const SizedBox(height: 12),
        Text(l.editorIntro, style: const TextStyle(height: 1.5)),
        const SizedBox(height: 18),
        for (final step in [
          (AppIcons.edit, l.editorStepName),
          (AppIcons.settings, l.editorStepConfigure),
          (AppIcons.confirmed, l.editorStepPublish),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Icon(
                  step.$1,
                  size: 24,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(step.$2)),
              ],
            ),
          ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('editor-project-name'),
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          maxLength: 200,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _creating ? null : _create(),
          decoration: InputDecoration(
            labelText: l.projectNameLabel,
            errorText: _nameInvalid ? l.editorNameInvalid : null,
          ),
        ),
        const SizedBox(height: 16),
        ProjectEditorNotice(l.editorDraftNotice),
        const SizedBox(height: 12),
        Text(l.editorLocalNotice, style: Theme.of(context).textTheme.bodySmall),
        if (_drafts
            .where((d) => d.serverId == null || d.dirty.isNotEmpty)
            .isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(l.editorResume, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          for (final d in _drafts.where(
            (d) => d.serverId == null || d.dirty.isNotEmpty,
          ))
            ProjectEditorTile(
              title: d.name,
              subtitle: l.editorLocal,
              icon: AppIcons.drafts,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ProjectWorkspaceScreen(localDraftId: d.localId),
                  ),
                );
                if (mounted) _load();
              },
            ),
        ],
      ],
    );
  }
}

class ProjectEditorHub extends StatelessWidget {
  final ProjectEditorController controller;
  const ProjectEditorHub({super.key, required this.controller});
  Future<void> _open(BuildContext context, Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => page),
    );
    await controller.save();
  }

  Future<void> _leave(BuildContext context) async {
    final saved = await controller.close();
    if (!context.mounted) return;
    if (saved) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.editorError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final l = AppLocalizations.of(context)!;
      final d = controller.document;
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _leave(context);
        },
        child: ProjectEditorPage(
          title: l.editProjectTitle,
          action: IconButton(
            tooltip: l.editorSaveExit,
            icon: const Icon(AppIcons.save),
            onPressed: () => _leave(context),
          ),
          footer: d.published
              ? null
              : LayoutBuilder(
                  builder: (context, c) {
                    final test = Tooltip(
                      message: l.editorTestingBlocked,
                      child: OutlinedButton.icon(
                        onPressed: null,
                        icon: const Icon(AppIcons.science),
                        label: Text(l.editorTest),
                      ),
                    );
                    final review = FilledButton.icon(
                      onPressed: () => _open(
                        context,
                        ProjectReviewScreen(controller: controller),
                      ),
                      icon: const Icon(AppIcons.checklist),
                      label: Text(l.editorReview),
                    );
                    return c.maxWidth < 350 ||
                            MediaQuery.textScalerOf(context).scale(1) > 1.3
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [test, const SizedBox(height: 8), review],
                          )
                        : Row(
                            children: [
                              Expanded(child: test),
                              const SizedBox(width: 10),
                              Expanded(child: review),
                            ],
                          );
                  },
                ),
          children: [
            Text(
              d.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                label: Text(d.published ? l.projectPublished : l.uxDraft),
              ),
            ),
            const SizedBox(height: 10),
            ProjectEditorSaveStatus(controller),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(AppIcons.info, size: 19),
                label: Text(l.uxLocalDetails),
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(l.uxLocalDetails),
                    scrollable: true,
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (d.serverId == null) ...[
                          Text(l.editorLocalNotice),
                          const SizedBox(height: 12),
                        ],
                        Text(l.editorTestingBlocked),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l.close),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (!controller.editable)
              ProjectEditorNotice(
                controller.conflict ? l.editorConflict : l.editorNoPermission,
                warning: true,
              ),
            if (controller.conflict)
              OutlinedButton(
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(l.editorReload),
                      content: Text(l.editorReloadHint),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(l.cancel),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(l.confirm),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true)
                    await controller.reloadKeepingLocalCopy();
                },
                child: Text(l.editorReload),
              ),
            const SizedBox(height: 8),
            ProjectEditorTile(
              title: l.editorInfo,
              subtitle: l.editorInfoHint,
              icon: AppIcons.edit,
              onTap: () => _open(
                context,
                ProjectInformationScreen(controller: controller),
              ),
            ),
            ProjectEditorTile(
              title: l.editorForm,
              subtitle: l.editorFormHint,
              icon: AppIcons.form,
              onTap: () => _open(
                context,
                ProjectFormBuilderScreen(controller: controller),
              ),
            ),
            ProjectEditorTile(
              title: l.navOrganizations,
              subtitle: l.uxOrganizationHint,
              icon: AppIcons.organizations,
              onTap: () => _open(
                context,
                ProjectOrganizationsPickerScreen(controller: controller),
              ),
            ),
            ProjectEditorTile(
              title: l.editorSettings,
              subtitle: l.editorSettingsHint,
              icon: AppIcons.settings,
              onTap: () =>
                  _open(context, ProjectSettingsScreen(controller: controller)),
            ),
            ProjectEditorTile(
              title: l.editorMap,
              subtitle: l.editorMapHint,
              icon: AppIcons.map,
              onTap: () => _open(
                context,
                ProjectMapSettingsScreen(controller: controller),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class ProjectInformationScreen extends StatefulWidget {
  final ProjectEditorController controller;
  final ProjectValidationIssue? initialIssue;
  final ProjectService? service;
  const ProjectInformationScreen({
    super.key,
    required this.controller,
    this.initialIssue,
    this.service,
  });
  @override
  State<ProjectInformationScreen> createState() =>
      _ProjectInformationScreenState();
}

class _ProjectInformationScreenState extends State<ProjectInformationScreen> {
  late final _name = TextEditingController(
    text: widget.controller.document.name,
  );
  List<Map<String, dynamic>> _topics = [];
  bool _picking = false;
  @override
  void initState() {
    super.initState();
    _loadTopics();
  }

  Future<void> _loadTopics() async {
    final topics = await (widget.service ?? ProjectService()).getTopics();
    if (mounted) setState(() => _topics = topics);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Widget focus(String field, Widget child) {
    final issue = projectValidationIssues(
      widget.controller.document,
      AppLocalizations.of(context)!,
    ).where((i) => i.field == field).firstOrNull;
    return EditorFieldFocus(
      selected: widget.initialIssue?.field == field && issue != null,
      message: issue?.message,
      child: child,
    );
  }

  Future<void> _cover() async {
    setState(() => _picking = true);
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (image != null) await widget.controller.setCover(File(image.path));
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.uxCoverError)),
        );
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _removeCover() async {
    final l = AppLocalizations.of(context)!;
    final c = widget.controller;
    final d = c.document;
    if (d.coverPath == null) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(l.editorCoverRemoveBlocked),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.close),
            ),
          ],
        ),
      );
      return;
    }
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.uxRemoveCoverQuestion),
        content:
            (d.data['cover'] is List && (d.data['cover'] as List).isNotEmpty)
            ? Text(l.uxDiscardCoverChange)
            : null,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l.uxRemoveCover),
          ),
        ],
      ),
    );
    if (yes == true) {
      d.coverPath = null;
      d.data.remove('_cover_error');
      d.dirty.remove('cover');
      c.changed();
    }
  }

  Future<void> _selectTopics() async {
    final c = widget.controller;
    final ids = await showModalBottomSheet<Set<int>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ProjectTopicSelector(
        topics: _topics,
        selected: c.document.ids('topic').toSet(),
      ),
    );
    if (ids != null) c.update('topic', ids.toList());
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.controller,
    builder: (context, _) {
      final c = widget.controller;
      final d = c.document;
      final l = AppLocalizations.of(context)!;
      final cs = Theme.of(context).colorScheme;
      final cover = ProjectDetail(
        id: 0,
        data: d.data,
        authenticated: true,
      ).coverUrl;
      final selected = d.ids('topic');
      final labels = <int, String>{
        for (final t in d.data['topic'] is List ? d.data['topic'] : const [])
          if (t is Map && t['id'] is int) t['id']: localizedText(t['topic']),
        for (final t in _topics)
          if (t['id'] is int) t['id']: localizedText(t['topic']),
      };
      return ProjectEditorPage(
        title: l.editorInfo,
        eager: widget.initialIssue != null,
        footer: FilledButton(
          onPressed: !c.editable || c.state == ProjectSaveState.saving
              ? null
              : () async {
                  await c.save();
                  if (context.mounted)
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          c.state == ProjectSaveState.synced
                              ? l.editorSynced
                              : c.state == ProjectSaveState.error
                              ? l.editorError
                              : l.editorLocal,
                        ),
                      ),
                    );
                },
          child: Text(
            c.state == ProjectSaveState.saving ? l.editorSaving : l.save,
          ),
        ),
        children: [
          ProjectEditorSaveStatus(c),
          const SizedBox(height: 12),
          focus(
            'name',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.projectNameLabel,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const ValueKey('project-info-name'),
                  controller: _name,
                  maxLength: 200,
                  enabled: c.editable,
                  decoration: InputDecoration(
                    errorText: d.validName ? null : l.editorNameInvalid,
                  ),
                  onChanged: (v) => c.update('name', v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          focus(
            'cover',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.coverImageLabel,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 10),
                if (d.data['_cover_error'] == true)
                  ProjectEditorNotice(l.uxCoverError, warning: true)
                else if (d.coverPath != null || cover.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: AspectRatio(
                      aspectRatio: 1.8,
                      child: d.coverPath != null
                          ? Image.file(
                              File(d.coverPath!),
                              key: ValueKey(d.coverPath),
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => ProjectEditorNotice(
                                l.uxCoverError,
                                warning: true,
                              ),
                            )
                          : CachedNetworkImage(
                              imageUrl: cover,
                              fit: BoxFit.cover,
                              errorWidget: (_, _, _) =>
                                  ProjectEditorNotice(l.projectLoadError),
                            ),
                    ),
                  ),
                Wrap(
                  spacing: 10,
                  children: [
                    TextButton.icon(
                      onPressed: !c.editable || _picking ? null : _cover,
                      icon: const Icon(AppIcons.addPhoto),
                      label: Text(
                        _picking
                            ? l.uxCoverPickerBusy
                            : d.coverPath != null || cover.isNotEmpty
                            ? l.uxChangeCover
                            : l.fieldAddImage,
                      ),
                    ),
                    if (d.coverPath != null || cover.isNotEmpty)
                      TextButton.icon(
                        onPressed: !c.editable || _picking
                            ? null
                            : _removeCover,
                        style: TextButton.styleFrom(foregroundColor: cs.error),
                        icon: const Icon(AppIcons.delete),
                        label: Text(l.uxRemoveCover),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          focus(
            'description',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.editorDescription,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ProjectDescription(
                          key: ValueKey(d.data['description'].toString()),
                          html: editorDefaultText(d.data['description']),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: !c.editable || !c.descriptionEditable
                                ? null
                                : () => Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (_) => _ProjectRichTextScreen(
                                        controller: c,
                                        field: 'description',
                                        title: l.editorEditDescription,
                                      ),
                                    ),
                                  ),
                            icon: const Icon(AppIcons.edit),
                            label: Text(l.editorEditDescription),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!c.descriptionEditable)
                  ProjectEditorNotice(l.editorRawUnavailable),
              ],
            ),
          ),
          const SizedBox(height: 18),
          focus(
            'topics',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.exploreThemes,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final id in selected)
                      InputChip(
                        label: Text(labels[id] ?? '#' + id.toString()),
                        onDeleted: !c.editable
                            ? null
                            : () =>
                                  c.update('topic', [...selected]..remove(id)),
                      ),
                  ],
                ),
                OutlinedButton.icon(
                  onPressed: !c.editable
                      ? null
                      : () async {
                          if (_topics.isEmpty) await _loadTopics();
                          if (mounted) _selectTopics();
                        },
                  icon: const Icon(AppIcons.add),
                  label: Text(l.uxSelectTopics),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _ProjectRichTextScreen extends StatefulWidget {
  final ProjectEditorController controller;
  final String field;
  final String title;
  const _ProjectRichTextScreen({
    required this.controller,
    required this.field,
    required this.title,
  });
  @override
  State<_ProjectRichTextScreen> createState() => _ProjectRichTextScreenState();
}

class _ProjectRichTextScreenState extends State<_ProjectRichTextScreen> {
  final _editor = GlobalKey<HtmlRichEditorState>();
  late final _initial = editorDefaultText(
    widget.controller.document.data[widget.field],
  );
  void _changed(String html) => widget.controller.update(
    widget.field,
    editorReplaceDefault(widget.controller.document.data[widget.field], html),
  );
  @override
  Widget build(BuildContext context) => ProjectEditorPage(
    title: widget.title,
    footer: FilledButton(
      onPressed: () async {
        _changed(_editor.currentState?.getHtml() ?? _initial);
        await widget.controller.save();
        if (context.mounted) Navigator.pop(context);
      },
      child: Text(AppLocalizations.of(context)!.save),
    ),
    children: [
      HtmlRichEditor(
        key: _editor,
        initialValue: _initial,
        minHeight: 240,
        onChanged: _changed,
      ),
    ],
  );
}

class ProjectSettingsScreen extends StatelessWidget {
  final ProjectEditorController controller;
  final ProjectValidationIssue? initialIssue;
  const ProjectSettingsScreen({
    super.key,
    required this.controller,
    this.initialIssue,
  });
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final l = AppLocalizations.of(context)!;
      final d = controller.document;
      final cs = Theme.of(context).colorScheme;
      Widget toggle(String key, String title, String subtitle, IconData icon) =>
          SwitchListTile.adaptive(
            contentPadding: const EdgeInsets.symmetric(vertical: 6),
            secondary: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: cs.primary, size: 24),
            ),
            title: Text(title, style: Theme.of(context).textTheme.titleMedium),
            subtitle: Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            value: d.data[key] == true,
            onChanged: controller.editable
                ? (v) => controller.update(key, v)
                : null,
          );
      Widget focus(String field, Widget child) => EditorFieldFocus(
        selected: initialIssue?.field == field,
        message: initialIssue?.field == field ? initialIssue?.message : null,
        child: child,
      );
      return ProjectEditorPage(
        title: l.editorSettings,
        eager: initialIssue != null,
        children: [
          ProjectEditorSaveStatus(controller),
          const SizedBox(height: 12),
          Text(
            l.uxPrivacyParticipation,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          focus(
            'privacy',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                toggle(
                  'is_private',
                  l.privateProject,
                  l.privateProjectSubtitle,
                  AppIcons.privateProject,
                ),
                if (d.data['is_private'] == true) ...[
                  TextFormField(
                    key: const ValueKey('editor-private-password'),
                    obscureText: true,
                    enabled: controller.editable,
                    decoration: InputDecoration(
                      labelText: l.loginPasswordLabel,
                    ),
                    onChanged: (v) => controller.update('raw_password', v),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.editorPasswordPending,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 24),
          focus(
            'countries',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                toggle(
                  'is_global',
                  l.badgeGlobal,
                  l.uxGlobalHint,
                  AppIcons.globe,
                ),
                if (d.data['is_global'] == false) ...[
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final code in d.data['countries'] as List? ?? [])
                        InputChip(
                          label: Text(code.toString()),
                          onDeleted: !controller.editable
                              ? null
                              : () => controller.update(
                                  'countries',
                                  [...d.data['countries'] as List]
                                    ..remove(code),
                                ),
                        ),
                    ],
                  ),
                  OutlinedButton.icon(
                    onPressed: !controller.editable
                        ? null
                        : () => showCountryPicker(
                            context: context,
                            onSelect: (country) {
                              controller.update(
                                'countries',
                                {
                                  ...(d.data['countries'] as List? ?? []),
                                  country.countryCode,
                                }.toList(),
                              );
                            },
                          ),
                    icon: const Icon(AppIcons.location),
                    label: Text(l.profileCountry),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 24),
          ProjectEditorTile(
            title: l.confirmationMessageTitle,
            subtitle: editorHasText(d.data['post_observation_message'])
                ? l.uxCustomConfirmation
                : l.uxDefaultConfirmation,
            icon: AppIcons.notifications,
            onTap: !controller.editable
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          _ProjectMessageSettingsScreen(controller: controller),
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          ExpansionTile(
            initiallyExpanded: false,
            tilePadding: const EdgeInsets.symmetric(horizontal: 12),
            leading: const Icon(AppIcons.settings),
            title: Text(
              l.editorAdvanced,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            collapsedBackgroundColor: cs.primaryContainer.withValues(
              alpha: .45,
            ),
            collapsedShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            children: [
              toggle(
                'public_map',
                l.publicMap,
                l.uxPublicMapHint,
                AppIcons.map,
              ),
              toggle(
                'private_data',
                l.privateDatabase,
                l.uxPrivateDataHint,
                AppIcons.database,
              ),
              toggle(
                'fuzzy',
                l.fuzzyGeoposition,
                l.fuzzyGeopositionSubtitle,
                AppIcons.location,
              ),
              toggle(
                'ended',
                l.projectEnded,
                l.projectEndedSubtitle,
                AppIcons.confirmed,
              ),
              toggle(
                'email_on_observation',
                l.emailOnObservation,
                l.emailOnObservationSubtitle,
                AppIcons.email,
              ),
            ],
          ),
        ],
      );
    },
  );
}

class _ProjectMessageSettingsScreen extends StatelessWidget {
  final ProjectEditorController controller;
  const _ProjectMessageSettingsScreen({required this.controller});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final l = AppLocalizations.of(context)!;
      return ProjectEditorPage(
        title: l.confirmationMessageTitle,
        children: [
          ProjectEditorSaveStatus(controller),
          SwitchListTile.adaptive(
            title: Text(l.showPostMessageLabel),
            contentPadding: EdgeInsets.zero,
            value: controller.document.data['show_post_message'] == true,
            onChanged: controller.editable
                ? (v) => controller.update('show_post_message', v)
                : null,
          ),
          ProjectDescription(
            html: editorDefaultText(
              controller.document.data['post_observation_message'],
            ),
          ),
          if (!controller.messageEditable)
            ProjectEditorNotice(l.editorRawUnavailable),
          OutlinedButton.icon(
            onPressed: !controller.editable || !controller.messageEditable
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => _ProjectRichTextScreen(
                        controller: controller,
                        field: 'post_observation_message',
                        title: l.confirmationMessageTitle,
                      ),
                    ),
                  ),
            icon: const Icon(AppIcons.edit),
            label: Text(l.edit),
          ),
        ],
      );
    },
  );
}

class ProjectOrganizationsPickerScreen extends StatefulWidget {
  final ProjectEditorController controller;
  final OrganizationService? service;
  const ProjectOrganizationsPickerScreen({
    super.key,
    required this.controller,
    this.service,
  });
  @override
  State<ProjectOrganizationsPickerScreen> createState() =>
      _ProjectOrganizationsPickerScreenState();
}

class _ProjectOrganizationsPickerScreenState
    extends State<ProjectOrganizationsPickerScreen> {
  late final _service = widget.service ?? OrganizationService();
  late var _organizations = _service.getMyOrganizations(throwOnError: true);
  final _search = TextEditingController();
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.controller,
    builder: (context, _) {
      final l = AppLocalizations.of(context)!;
      final c = widget.controller;
      final d = c.document;
      final selected = d.data.containsKey('organizations_write')
          ? d.ids('organizations_write')
          : d.ids('organizations');
      void remove(int id) {
        final ids = [...selected]..remove(id);
        if (ids.isEmpty && d.serverId != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l.editorOrgRemoveBlocked)));
          return;
        }
        c.update('organizations_write', ids);
      }

      return ProjectEditorPage(
        title: l.navOrganizations,
        children: [
          ProjectEditorSaveStatus(c),
          Text(l.uxOrganizationHint),
          const SizedBox(height: 22),
          Text(
            l.uxSelectedOrganizations,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (selected.isEmpty)
            Text(
              l.editorOptional,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          for (final id in selected)
            ProjectEditorTile(
              title:
                  (d.data['organizations'] as List? ?? [])
                      .whereType<Map>()
                      .where((o) => o['id'] == id)
                      .map(
                        (o) => (o['principalName'] ?? o['name'] ?? '#$id')
                            .toString(),
                      )
                      .firstOrNull ??
                  (d.data['_organization_labels'] as Map? ?? {})[id.toString()]
                      ?.toString() ??
                  '#$id',
              icon: AppIcons.organizations,
              trailing: IconButton(
                tooltip: l.delete,
                onPressed: !c.editable ? null : () => remove(id),
                icon: const Icon(AppIcons.close),
              ),
            ),
          const SizedBox(height: 22),
          Text(
            l.uxAddOrganization,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l.uxOrganizationSearch,
              prefixIcon: const Icon(AppIcons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l.cancel,
                      icon: const Icon(AppIcons.close),
                      onPressed: () => setState(_search.clear),
                    ),
            ),
          ),
          const SizedBox(height: 14),
          FutureBuilder(
            future: _organizations,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done)
                return const Center(child: CircularProgressIndicator());
              if (snap.hasError)
                return Column(
                  children: [
                    ProjectEditorNotice(l.projectLoadError),
                    TextButton(
                      onPressed: () => setState(() {
                        _organizations = _service.getMyOrganizations(
                          throwOnError: true,
                        );
                      }),
                      child: Text(l.retry),
                    ),
                  ],
                );
              final all = snap.data ?? [];
              final available = all
                  .where(
                    (o) =>
                        !selected.contains(o.id) &&
                        o.name.toLowerCase().contains(
                          _search.text.trim().toLowerCase(),
                        ),
                  )
                  .toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final org in available)
                    ProjectEditorTile(
                      title: org.name,
                      icon: AppIcons.organizations,
                      trailing: const Icon(AppIcons.add),
                      onTap: !c.editable
                          ? null
                          : () {
                              d.data['_organization_labels'] = {
                                ...d.data['_organization_labels'] as Map? ?? {},
                                org.id.toString(): org.name,
                              };
                              c.update('organizations_write', [
                                ...selected,
                                org.id,
                              ]);
                            },
                    ),
                  if (available.isEmpty)
                    ProjectEditorNotice(
                      all.isEmpty ? l.uxOrganizationEmpty : l.exploreNoResults,
                    ),
                ],
              );
            },
          ),
        ],
      );
    },
  );
}

class ProjectMapSettingsScreen extends StatefulWidget {
  final ProjectEditorController controller;
  const ProjectMapSettingsScreen({super.key, required this.controller});
  @override
  State<ProjectMapSettingsScreen> createState() =>
      _ProjectMapSettingsScreenState();
}

class _ProjectMapSettingsScreenState extends State<ProjectMapSettingsScreen> {
  bool _satellite = false, _saving = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = widget.controller.document;
    final satellite = d.serverId == null
        ? d.data['_base_satellite'] == true
        : await ProjectMapPreferences.satellite(d.serverId!);
    if (mounted) setState(() => _satellite = satellite);
  }

  Future<void> _select(bool value) async {
    setState(() => _saving = true);
    try {
      final d = widget.controller.document;
      if (d.serverId != null) {
        await ProjectMapPreferences.setSatellite(d.serverId!, value);
      } else {
        d.data['_base_satellite'] = value;
        widget.controller.changed();
        await widget.controller.save();
      }
      if (mounted) setState(() => _satellite = value);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.editorError)),
        );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final d = widget.controller.document;
    return ProjectEditorPage(
      title: l.editorMap,
      children: [
        ProjectEditorNotice(l.editorDefaultMap, icon: AppIcons.map),
        const SizedBox(height: 22),
        Text(l.uxBaseMap, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(
              value: false,
              icon: const Icon(AppIcons.map),
              label: Text(l.uxStreetMap),
            ),
            ButtonSegment(
              value: true,
              icon: const Icon(AppIcons.satellite),
              label: Text(l.uxSatellite),
            ),
          ],
          selected: {_satellite},
          onSelectionChanged: _saving || !widget.controller.editable
              ? null
              : (v) => _select(v.single),
        ),
        const SizedBox(height: 12),
        Text(l.uxBaseMapLocal, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: d.serverId == null
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => MapScreen(
                      projectId: d.serverId!,
                      projectName: d.name,
                      isPrivate: d.data['is_private'] == true,
                      isMember: d.canManage,
                      isFinished: true,
                    ),
                  ),
                ),
          icon: const Icon(AppIcons.map),
          label: Text(l.editorViewMap),
        ),
        if (d.serverId == null) Text(l.editorMapPending),
        const SizedBox(height: 24),
        ProjectEditorNotice(l.editorMapDesktop, icon: AppIcons.settings),
      ],
    );
  }
}

class ProjectEditorLanguagesScreen extends StatelessWidget {
  final ProjectEditorController controller;
  const ProjectEditorLanguagesScreen({super.key, required this.controller});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final l = AppLocalizations.of(context)!;
      final d = controller.document;
      final languages = <String>{
        ...editorMap(d.data['description']).keys,
        ...editorMap(d.data['post_observation_message']).keys,
        for (final question in d.questions)
          ...editorMap(question.data['question_text']).keys,
      }..remove('default');
      return ProjectEditorPage(
        title: l.editorLanguages,
        children: [
          if (d.serverId == null)
            DropdownButtonFormField<String>(
              initialValue: ['es', 'en', 'it', 'pt'].contains(d.language)
                  ? d.language
                  : 'es',
              decoration: InputDecoration(labelText: l.editorPrimaryLanguage),
              items: [
                DropdownMenuItem(value: 'es', child: Text(l.languageSpanish)),
                DropdownMenuItem(value: 'en', child: Text(l.languageEnglish)),
                DropdownMenuItem(value: 'it', child: Text(l.languageItalian)),
                DropdownMenuItem(
                  value: 'pt',
                  child: Text(l.languagePortuguese),
                ),
              ],
              onChanged: !controller.editable
                  ? null
                  : (value) {
                      d.language = value!;
                      controller.changed();
                    },
            ),
          const SizedBox(height: 18),
          ProjectEditorNotice(
            l.editorTranslationsHint,
            icon: AppIcons.translate,
          ),
          const SizedBox(height: 18),
          Text(
            l.editorUnknownTranslations,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Wrap(
            spacing: 8,
            children: [for (final code in languages) Chip(label: Text(code))],
          ),
        ],
      );
    },
  );
}

class ProjectReviewScreen extends StatelessWidget {
  final ProjectEditorController controller;
  const ProjectReviewScreen({super.key, required this.controller});
  Future<void> _open(
    BuildContext context,
    int section,
    ProjectValidationIssue? issue,
  ) async {
    Widget page;
    if (issue?.questionKey != null && controller.formEditable) {
      final q = controller.document.questions
          .where((q) => q.localKey == issue!.questionKey)
          .firstOrNull;
      page = q == null
          ? ProjectFormBuilderScreen(controller: controller)
          : ProjectQuestionEditorScreen(
              question: q,
              initialIssue: issue,
              onSave: controller.save,
              onChanged: (changed) => controller.setQuestions([
                for (final item in controller.document.questions)
                  item.localKey == changed.localKey ? changed : item,
              ]),
            );
    } else {
      page = switch (section) {
        0 => ProjectInformationScreen(
          controller: controller,
          initialIssue: issue,
        ),
        1 => ProjectFormBuilderScreen(
          controller: controller,
          initialIssue: issue,
        ),
        2 => ProjectSettingsScreen(controller: controller, initialIssue: issue),
        _ => ProjectMapSettingsScreen(controller: controller),
      };
    }
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => page),
    );
    await controller.save();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final l = AppLocalizations.of(context)!;
      final cs = Theme.of(context).colorScheme;
      final issues = projectValidationIssues(controller.document, l);
      final titles = [
        l.editorInfo,
        l.editorForm,
        l.editorSettings,
        l.editorMap,
      ];
      final green = Theme.of(context).brightness == Brightness.dark
          ? const Color(0xff96e4b0)
          : const Color(0xff23743c);
      final amber = Theme.of(context).brightness == Brightness.dark
          ? const Color(0xffffd78a)
          : const Color(0xff956000);
      final red = Theme.of(context).brightness == Brightness.dark
          ? const Color(0xffffb4ab)
          : const Color(0xffb42318);
      return ProjectEditorPage(
        title: l.editorReview,
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: null,
              icon: const Icon(AppIcons.checklist),
              label: Text(l.editorPublish),
            ),
            const SizedBox(height: 6),
            Text(
              l.uxServerDependencies,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        children: [
          ProjectEditorSaveStatus(controller),
          Text(l.editorReviewHint),
          const SizedBox(height: 18),
          for (var i = 0; i < titles.length; i++)
            Builder(
              builder: (context) {
                final sectionIssues = issues
                    .where((issue) => issue.section == i)
                    .toList();
                final error = sectionIssues.any((issue) => issue.error);
                final optional = i == 3;
                return Column(
                  children: [
                    ProjectEditorTile(
                      title: titles[i],
                      tone: optional
                          ? cs.onSurfaceVariant
                          : sectionIssues.isEmpty
                          ? green
                          : error
                          ? red
                          : amber,
                      icon: optional
                          ? AppIcons.map
                          : sectionIssues.isEmpty
                          ? AppIcons.confirmed
                          : AppIcons.warning,
                      subtitle: optional
                          ? l.uxDefaultMapReady
                          : sectionIssues.isEmpty
                          ? l.editorReady
                          : sectionIssues
                                .map((issue) {
                                  final name = issue.questionKey == null
                                      ? ''
                                      : controller.document.questions
                                                .where(
                                                  (q) =>
                                                      q.localKey ==
                                                      issue.questionKey,
                                                )
                                                .firstOrNull
                                                ?.text ??
                                            '';
                                  return name.isEmpty
                                      ? issue.message
                                      : '$name: ${issue.message}';
                                })
                                .join('\n'),
                      onTap: () => _open(context, i, sectionIssues.firstOrNull),
                    ),
                    if (sectionIssues.length > 1)
                      for (final issue in sectionIssues)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            icon: Icon(
                              AppIcons.next,
                              color: issue.error ? red : amber,
                            ),
                            label: Text(issue.message),
                            onPressed: () => _open(context, i, issue),
                          ),
                        ),
                  ],
                );
              },
            ),
          const SizedBox(height: 18),
          Text(
            l.uxServerDependencies,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          ProjectEditorNotice(l.editorBackendPublish),
        ],
      );
    },
  );
}

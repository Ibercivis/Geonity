import '../theme/screen_insets.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/project_editor.dart';
import '../screens/create_project_screen.dart';
import '../services/project_editor_service.dart';
import '../services/screen_routes.dart';
import '../theme/app_icons.dart';
import 'project_editor_widgets.dart';
import '../models/project.dart';
import 'managed_project_actions.dart';

/// Local drafts remain discoverable in Mi espacio, even before the API accepts
/// them. They never enter Home/Explore catalogs or count as observations.
class LocalProjectDrafts extends StatefulWidget {
  final ProjectDraftStore? store;
  const LocalProjectDrafts({super.key, this.store});
  @override
  State<LocalProjectDrafts> createState() => _LocalProjectDraftsState();
}

class _LocalProjectDraftsState extends State<LocalProjectDrafts>
    with RouteAware {
  late Future<List<ProjectEditorDocument>> _drafts = _load();
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) screenRouteObserver.subscribe(this, route);
  }

  @override
  void didPopNext() {
    if (mounted)
      setState(() {
        _drafts = _load();
      });
  }

  @override
  void dispose() {
    screenRouteObserver.unsubscribe(this);
    super.dispose();
  }

  Future<List<ProjectEditorDocument>> _load() async {
    try {
      final store =
          widget.store ??
          ProjectDraftStore(await ProjectDraftStore.currentOwner());
      return (await store.list())
          .where((d) => d.serverId == null || d.dirty.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _delete(ProjectEditorDocument draft) async {
    if (draft.serverId != null) return;
    final l = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.editorDeleteLocalDraft),
        content: Text(l.editorDeleteLocalDraftHint(draft.name)),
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
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final store =
          widget.store ??
          ProjectDraftStore(await ProjectDraftStore.currentOwner());
      await store.remove(draft.localId);
      if (mounted)
        setState(() {
          _drafts = _load();
        });
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l.editorError)));
    }
  }

  Future<void> _open(ProjectEditorDocument draft) async {
    await Navigator.push(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => CreateProjectScreen(localDraftId: draft.localId),
      ),
    );
    if (mounted)
      setState(() {
        _drafts = _load();
      });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _drafts,
    builder: (context, snapshot) {
      final drafts = snapshot.data ?? [];
      if (drafts.isEmpty) return const SizedBox.shrink();
      final l = AppLocalizations.of(context)!;
      return Padding(
        padding: const ScreenInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.editorResume,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            for (final draft in drafts)
              ProjectEditorTile(
                title: draft.name,
                subtitle: l.editorLocal,
                icon: AppIcons.drafts,
                trailing: draft.serverId != null
                    ? ManagedProjectActions(
                        project: Project.fromJson({
                          ...draft.data,
                          'id': draft.serverId,
                        }),
                        onEdit: () => _open(draft),
                        onChanged: () async {
                          if (mounted)
                            setState(() {
                              _drafts = _load();
                            });
                        },
                      )
                    : PopupMenuButton<String>(
                        key: ValueKey('local-draft-menu-${draft.localId}'),
                        tooltip: l.projectOptions,
                        icon: const Icon(AppIcons.projectOptions),
                        onSelected: (action) async {
                          if (action == 'edit') await _open(draft);
                          if (action == 'delete') await _delete(draft);
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text(l.projectEditAction),
                          ),
                          PopupMenuItem<String>(
                            enabled: false,
                            child: Text(l.editorShareLocalUnavailable),
                          ),
                          if (draft.serverId == null) ...[
                            const PopupMenuDivider(),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text(
                                l.editorDeleteLocalDraft,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                onTap: () => _open(draft),
              ),
            const SizedBox(height: 12),
          ],
        ),
      );
    },
  );
}

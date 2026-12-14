import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';
import '../models/project.dart';
import '../models/project_detail.dart';
import '../screens/create_project_organizations_screen.dart';
import '../services/project_service.dart';
import '../services/project_links.dart';
import '../services/offline_service.dart';
import '../services/project_editor_service.dart';
import '../theme/app_icons.dart';

/// Server-backed management actions. Sharing a URL never grants a role.
class ManagedProjectActions extends StatefulWidget {
  final Project project;
  final Future<void> Function() onEdit, onChanged;
  final ProjectService? service;
  const ManagedProjectActions({
    super.key,
    required this.project,
    required this.onEdit,
    required this.onChanged,
    this.service,
  });
  @override
  State<ManagedProjectActions> createState() => _ManagedProjectActionsState();
}

class _ManagedProjectActionsState extends State<ManagedProjectActions> {
  bool _busy = false;
  bool _checking = false;
  late final _service = widget.service ?? ProjectService();

  void _message(String text) {
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _act(String action) async {
    if (_busy) return;
    final p = widget.project;
    final l = AppLocalizations.of(context)!;
    if (action == 'edit') {
      await widget.onEdit();
      return;
    }
    if (action == 'copy') {
      await Clipboard.setData(
        ClipboardData(text: ProjectLinks.shareUrl(p.id).toString()),
      );
      _message(l.editorLinkCopied);
      return;
    }
    if (action == 'share') {
      final box = context.findRenderObject() as RenderBox?;
      try {
        await Share.share(
          '${p.name}\n${ProjectLinks.shareUrl(p.id)}',
          subject: p.name,
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        );
      } catch (_) {
        _message(l.editorError);
      }
      return;
    }
    setState(() {
      _busy = true;
      _checking = true;
    });
    try {
      final data = await _service.getProjectDetail(p.id);
      if (!mounted) return;
      setState(() => _checking = false);
      if (data == null) {
        _message(l.projectLoadError);
        return;
      }
      final detail = ProjectDetail(id: p.id, data: data, authenticated: true);
      if (!detail.canManage || (action == 'delete' && !detail.canDelete)) {
        _message(l.editorNoPermission);
        return;
      }
      if (action == 'admins') {
        final creator = data['creator'];
        final admins = data['administrators'];
        await Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => CreateProjectOrganizationsScreen(
              projectId: p.id,
              creator: creator is Map
                  ? Map<String, dynamic>.from(creator)
                  : creator is int
                  ? {'id': creator}
                  : null,
              administrators: admins is List
                  ? [
                      for (final a in admins)
                        if (a is Map)
                          Map<String, dynamic>.from(a)
                        else if (a is int)
                          {'id': a},
                    ]
                  : null,
            ),
          ),
        );
        await widget.onChanged();
        return;
      }
      if (action != 'delete') return;
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.projectDeleteNamed(detail.name)),
          content: Text(l.projectDeleteConsequences),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              child: Text(l.delete),
            ),
          ],
        ),
      );
      if (yes != true || !mounted) return;
      setState(() => _checking = true);
      final deleted = await _service.deleteProject(p.id);
      if (!mounted) return;
      _message(deleted ? l.projectDeleted : l.projectDeleteError);
      if (!deleted) return;
      // A successful server deletion must not leave a resumable local copy.
      try {
        await OfflineService().removeProjectOffline(p.id);
      } catch (_) {
        /* Offline storage may not be available on this platform. */
      }
      await (await SharedPreferences.getInstance()).remove(
        'project_detail_offline_flags_${p.id}',
      );
      try {
        final store = ProjectDraftStore(await ProjectDraftStore.currentOwner());
        for (final d in await store.list()) {
          if (d.serverId == p.id) await store.remove(d.localId);
        }
      } catch (_) {
        /* Server deletion remains authoritative. */
      }
      await widget.onChanged();
    } catch (_) {
      _message(l.projectLoadError);
    } finally {
      if (mounted)
        setState(() {
          _busy = false;
          _checking = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return PopupMenuButton<String>(
      key: ValueKey('managed-project-menu-${widget.project.id}'),
      tooltip: l.projectOptions,
      enabled: !_busy,
      icon: _checking
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(AppIcons.projectOptions),
      onSelected: _act,
      itemBuilder: (context) => [
        PopupMenuItem(value: 'edit', child: Text(l.projectEditAction)),
        PopupMenuItem(value: 'share', child: Text(l.editorShareProjectLink)),
        PopupMenuItem(value: 'copy', child: Text(l.editorCopyProjectLink)),
        PopupMenuItem(value: 'admins', child: Text(l.editorManageAdmins)),
        if (widget.project.isCreator) ...[
          const PopupMenuDivider(),
          PopupMenuItem(
            value: 'delete',
            child: Text(
              l.projectDeleteAction,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ],
    );
  }
}

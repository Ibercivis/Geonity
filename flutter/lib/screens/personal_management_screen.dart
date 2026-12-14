import '../theme/screen_insets.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/project.dart';
import '../theme/app_icons.dart';
import '../widgets/local_project_drafts.dart';
import '../widgets/mobile_navigation.dart';
import '../widgets/personal_project_row.dart';
import '../widgets/managed_project_actions.dart';

/// Management stays inside the approved personal-space destination.
class PersonalManagementPanel extends StatefulWidget {
  final List<Project> projects;
  final List<Project> drafts;
  final bool loading;
  final bool hasError;
  final bool rolesKnown;
  final VoidCallback onCreate;
  final Future<void> Function() onRefresh;
  final Future<void> Function(Project) onOpen;
  final Future<void> Function(Project) onOpenDraft;
  const PersonalManagementPanel({
    super.key,
    required this.projects,
    required this.drafts,
    this.loading = false,
    this.hasError = false,
    this.rolesKnown = true,
    required this.onCreate,
    required this.onRefresh,
    required this.onOpen,
    required this.onOpenDraft,
  });
  @override
  State<PersonalManagementPanel> createState() =>
      _PersonalManagementPanelState();
}

class _PersonalManagementPanelState extends State<PersonalManagementPanel> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  bool _drafts = false;
  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final all = <int, Project>{
      for (final p in widget.projects)
        if (!widget.rolesKnown || p.isCreator || p.isAdmin) p.id: p,
      for (final p in widget.drafts)
        if (widget.rolesKnown && (p.isCreator || p.isAdmin)) p.id: p,
    };
    final created = all.values.where((p) => p.isCreator).length;
    final administered = all.values
        .where((p) => p.isAdmin && !p.isCreator)
        .length;
    final query = _search.text.trim().toLowerCase();
    final selected = all.values.where((p) => p.isDraft == _drafts).toList();
    final results = selected
        .where(
          (p) =>
              query.isEmpty ||
              p.name.toLowerCase().contains(query) ||
              (p.description ?? '').toLowerCase().contains(query) ||
              (p.organization ?? '').toLowerCase().contains(query),
        )
        .toList();
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: CustomScrollView(
        key: const PageStorageKey('personal-management'),
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const ScreenInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.rolesKnown && !widget.hasError)
                    Text(
                      '${l10n.spaceCreated}: $created · ${l10n.spaceManaged}: $administered',
                      key: const ValueKey('space-role-summary'),
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    key: const ValueKey('space-new-project'),
                    onPressed: widget.onCreate,
                    icon: const Icon(AppIcons.add, size: 21),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    label: Text(l10n.spaceNewProject),
                  ),
                  const SizedBox(height: 18),
                  PersonalSpaceTabs(
                    value: _drafts,
                    left: l10n.myProjects,
                    right: l10n.drafts,
                    onChanged: (value) => setState(() => _drafts = value),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const ValueKey('space-management-search'),
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: l10n.spaceSearchManaged,
                      prefixIcon: const Icon(AppIcons.search),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l10n.cancel,
                              onPressed: () => setState(_search.clear),
                              icon: const Icon(AppIcons.close),
                            ),
                    ),
                  ),
                  if (widget.loading)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: LinearProgressIndicator(),
                    ),
                ],
              ),
            ),
          ),
          if (_drafts) const SliverToBoxAdapter(child: LocalProjectDrafts()),
          if (widget.hasError)
            SliverToBoxAdapter(
              child: Padding(
                padding: const ScreenInsets.all(24),
                child: Column(
                  children: [
                    Text(l10n.projectLoadError),
                    TextButton(
                      onPressed: widget.onRefresh,
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            )
          else if (results.isEmpty && !widget.loading)
            SliverToBoxAdapter(
              child: Padding(
                padding: const ScreenInsets.fromLTRB(24, 18, 24, 24),
                child: Column(
                  children: [
                    Icon(
                      _drafts ? AppIcons.drafts : AppIcons.projects,
                      size: 32,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      query.isNotEmpty
                          ? l10n.spaceNoManagedMatches
                          : _drafts
                          ? l10n.noDraftsTitle
                          : l10n.noMyProjectsTitle,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const ScreenInsets.symmetric(horizontal: 20),
              sliver: SliverList.builder(
                itemCount: results.length,
                itemBuilder: (_, index) {
                  final p = results[index];
                  return PersonalProjectRow(
                    project: p,
                    management: true,
                    metadataAvailable: widget.rolesKnown,
                    trailing: !widget.rolesKnown
                        ? null
                        : ManagedProjectActions(
                            project: p,
                            onEdit: () => widget.onOpenDraft(p),
                            onChanged: widget.onRefresh,
                          ),
                    onOpen: () => _drafts && (p.isCreator || p.isAdmin)
                        ? widget.onOpenDraft(p)
                        : widget.onOpen(p),
                  );
                },
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ],
      ),
    );
  }
}

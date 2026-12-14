import '../theme/screen_insets.dart';
import '../theme/app_icons.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../services/observation_service.dart';
import '../services/personal_activity_service.dart';
import '../widgets/personal_project_row.dart';
import '../models/project.dart';
import 'project_detail_screen.dart';
import 'map_screen.dart';

Future<void> _openPersonalProject(
  BuildContext context,
  Project project,
  PersonalActivityService activity,
) async {
  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) =>
          ProjectDetailScreen(projectId: project.id, originSection: 2),
    ),
  );
  if (result == true) await activity.refresh();
}

class PersonalActivityPanel extends StatelessWidget {
  final PersonalActivityService activity;
  final VoidCallback onExplore;
  const PersonalActivityPanel({
    super.key,
    required this.activity,
    required this.onExplore,
  });

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: activity,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context)!;
      final cs = Theme.of(context).colorScheme;
      if (activity.loading && !activity.loaded) {
        return const Center(child: CircularProgressIndicator());
      }
      if (activity.hasError) {
        return Center(
          child: Padding(
            padding: const ScreenInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(AppIcons.cloudOffline, size: 40),
                const SizedBox(height: 12),
                Text(l10n.noConnectionMessage, textAlign: TextAlign.center),
                TextButton.icon(
                  onPressed: activity.refresh,
                  icon: const Icon(AppIcons.refresh),
                  label: Text(l10n.retry),
                ),
              ],
            ),
          ),
        );
      }
      void projects({bool favorites = false}) => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              PersonalProjectsScreen(activity: activity, favorites: favorites),
        ),
      );
      void observations() => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PersonalObservationsScreen(activity: activity),
        ),
      );
      Widget summary(
        String id,
        IconData icon,
        String title,
        int count,
        VoidCallback onTap,
      ) => Expanded(
        child: Card(
          key: ValueKey(id),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: cs.primary),
                  const SizedBox(height: 10),
                  Text(
                    '$count',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(title, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ),
      );
      Widget heading(String title, String action, VoidCallback onTap) =>
          Padding(
            padding: const EdgeInsets.only(top: 28, bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(fontSize: 20),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: onTap,
                  child: Text(action, style: const TextStyle(fontSize: 12)),
                ),
              ],
            ),
          );
      Widget empty(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: TextStyle(color: cs.onSurfaceVariant)),
            TextButton.icon(
              onPressed: onExplore,
              icon: const Icon(AppIcons.search),
              label: Text(l10n.navExplore),
            ),
          ],
        ),
      );
      return RefreshIndicator(
        onRefresh: activity.refresh,
        child: CustomScrollView(
          key: const PageStorageKey('personal-participation'),
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const ScreenInsets.fromLTRB(20, 16, 20, 0),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      summary(
                        'space-summary-observations',
                        AppIcons.observations,
                        l10n.spaceMyObservations,
                        activity.observationCount,
                        observations,
                      ),
                      const SizedBox(width: 12),
                      summary(
                        'space-summary-projects',
                        AppIcons.participatedProjects,
                        l10n.spaceParticipatedSummary,
                        activity.participating.length,
                        () => projects(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const ScreenInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverList.list(
                children: [
                  heading(
                    l10n.spaceParticipating,
                    l10n.spaceSeeAll,
                    () => projects(),
                  ),
                  if (activity.participating.isEmpty)
                    empty(l10n.spaceNoParticipation)
                  else
                    ...activity.participating
                        .take(4)
                        .map(
                          (project) => PersonalProjectRow(
                            project: project,
                            metadataAvailable: !activity.missingProjectMetadata
                                .contains(project.id),
                            onOpen: () => _openPersonalProject(
                              context,
                              project,
                              activity,
                            ),
                          ),
                        ),
                  heading(
                    l10n.spaceMyObservations,
                    l10n.spaceSeeAllObservations,
                    observations,
                  ),
                  if (activity.recent.isEmpty)
                    empty(l10n.spaceNoObservations)
                  else
                    ...activity.recent
                        .take(3)
                        .map(
                          (item) => PersonalObservationTile(observation: item),
                        ),
                  const SizedBox(height: 24),
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      leading: Icon(AppIcons.favorite, color: cs.primary),
                      title: Text(l10n.spaceLiked),
                      subtitle: Text(
                        l10n.spaceSavedCount(activity.liked.length),
                      ),
                      trailing: const Icon(AppIcons.next),
                      onTap: () => projects(favorites: true),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class PersonalProjectsScreen extends StatelessWidget {
  final PersonalActivityService activity;
  final bool favorites;
  const PersonalProjectsScreen({
    super.key,
    required this.activity,
    this.favorites = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(favorites ? l10n.spaceLiked : l10n.spaceParticipating),
      ),
      body: AnimatedBuilder(
        animation: activity,
        builder: (context, _) {
          final projects = favorites ? activity.liked : activity.participating;
          if (activity.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (activity.hasError) {
            return Center(
              child: TextButton(
                onPressed: activity.refresh,
                child: Text(l10n.retry),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: activity.refresh,
            child: projects.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const ScreenInsets.all(24),
                    children: [
                      Text(
                        favorites
                            ? l10n.spaceNoFavorites
                            : l10n.spaceNoParticipation,
                      ),
                    ],
                  )
                : ListView.builder(
                    key: PageStorageKey('personal-projects-$favorites'),
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const ScreenInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    itemCount: projects.length,
                    itemBuilder: (_, index) => PersonalProjectRow(
                      project: projects[index],
                      metadataAvailable:
                          favorites ||
                          !activity.missingProjectMetadata.contains(
                            projects[index].id,
                          ),
                      onOpen: () => _openPersonalProject(
                        context,
                        projects[index],
                        activity,
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class PersonalObservationsScreen extends StatelessWidget {
  final PersonalActivityService activity;
  const PersonalObservationsScreen({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.spaceMyObservations)),
      body: AnimatedBuilder(
        animation: activity,
        builder: (context, _) {
          if (activity.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (activity.hasError) {
            return Center(
              child: TextButton(
                onPressed: activity.refresh,
                child: Text(l10n.retry),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: activity.refresh,
            child: ListView.builder(
              key: const PageStorageKey('personal-observations'),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const ScreenInsets.all(16),
              itemCount: activity.recent.length + 1,
              itemBuilder: (_, index) {
                if (index < activity.recent.length) {
                  return PersonalObservationTile(
                    observation: activity.recent[index],
                  );
                }
                if (activity.recent.isEmpty) {
                  return Padding(
                    padding: const ScreenInsets.all(16),
                    child: Text(l10n.spaceNoObservations),
                  );
                }
                if (activity.next == null) return const SizedBox(height: 24);
                return Padding(
                  padding: const ScreenInsets.all(16),
                  child: activity.loadingMore
                      ? const Center(child: CircularProgressIndicator())
                      : OutlinedButton(
                          onPressed: activity.loadMore,
                          child: Text(
                            activity.moreError
                                ? l10n.retry
                                : l10n.spaceLoadMore,
                          ),
                        ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// Reuses the existing project-map route and its permission/finished-project checks.
class PersonalObservationTile extends StatelessWidget {
  final Map<String, dynamic> observation;
  const PersonalObservationTile({super.key, required this.observation});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final id = personalObservationProjectId(observation);
    final title = personalObservationProjectName(observation);
    final date = DateTime.tryParse(
      '${observation['timestamp'] ?? observation['created_at'] ?? observation['updated_at'] ?? ''}',
    )?.toLocal();
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          AppIcons.observations,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(
          title.isEmpty
              ? (id == null
                    ? l10n.profileObservationDefault
                    : l10n.spaceProjectReference(id))
              : title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: date == null
            ? Text(l10n.spaceNoObservationDate)
            : Text(MaterialLocalizations.of(context).formatMediumDate(date)),
        trailing: id == null ? null : const Icon(AppIcons.next),
        onTap: id == null
            ? null
            : () async {
                try {
                  final project = await ObservationService().getProject(id);
                  if (!context.mounted) return;
                  if (project == null) throw StateError('Project unavailable');
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MapScreen(
                        projectId: project.id,
                        projectName: project.name,
                        isPrivate: project.isPrivate,
                        isMember: project.isMember,
                        isFinished: project.isFinished,
                      ),
                    ),
                  );
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.projectLoadError)),
                    );
                  }
                }
              },
      ),
    );
  }
}

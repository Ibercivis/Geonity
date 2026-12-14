import '../theme/screen_insets.dart';
import '../utils/thumbnail_decode.dart';
import '../theme/app_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/home_projects.dart';
import '../models/project.dart';
import 'brand_wash.dart';
import 'home_getting_started.dart';
import 'topic_action.dart';

/// Home-only composition. Other project cards, tabs and forms are unchanged.
class HomeProjectsView extends StatelessWidget {
  final HomeProjectSelection selection;
  final ScrollController? scrollController;
  final Map<int, String> categories;
  final Map<int, String> projectCategories;
  final ValueChanged<Project> onOpen;
  final ValueChanged<Project> onAddObservation;
  final VoidCallback onExplore;
  final VoidCallback onAllContinuing;
  final VoidCallback onRetry;
  final bool participationUnavailable;
  final bool showGettingStarted;
  final VoidCallback? onHideGettingStarted;
  final int? startingProjectId;
  const HomeProjectsView({
    super.key,
    required this.selection,
    this.scrollController,
    required this.categories,
    this.projectCategories = const {},
    required this.onOpen,
    required this.onAddObservation,
    required this.onExplore,
    required this.onAllContinuing,
    required this.onRetry,
    this.participationUnavailable = false,
    this.showGettingStarted = false,
    this.onHideGettingStarted,
    this.startingProjectId,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final continuing = selection.continuing.take(2).toList();
    return CustomScrollView(
      primary: false,
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: BrandWash(
            enabled: continuing.isNotEmpty,
            child: Padding(
              padding: const ScreenInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (participationUnavailable)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.homeParticipationUnavailable),
                              TextButton(
                                onPressed: onRetry,
                                child: Text(l10n.retry),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (continuing.isNotEmpty) ...[
                    _SectionHeading(
                      title: l10n.homeContinueTitle,
                      subtitle: l10n.homeCollaboratedSubtitle,
                      onSeeAll: onAllContinuing,
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        double? statisticsHeight;
                        if (continuing.length == 2) {
                          for (final entry in continuing) {
                            final measure =
                                TextPainter(
                                  text: TextSpan(
                                    text: l10n.homePersonalObservationCount(
                                      entry.observationCount,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      height: 1.4,
                                    ),
                                  ),
                                  textDirection: Directionality.of(context),
                                  textScaler: MediaQuery.textScalerOf(context),
                                )..layout(
                                  maxWidth:
                                      (constraints.maxWidth - 12) / 2 - 24,
                                );
                            if (statisticsHeight == null ||
                                measure.height > statisticsHeight) {
                              statisticsHeight = measure.height;
                            }
                            measure.dispose();
                          }
                        }
                        Widget card(HomeParticipation entry) => HomeResumeCard(
                          entry: entry,
                          wide: continuing.length == 1,
                          paired: continuing.length == 2,
                          statisticsHeight: statisticsHeight,
                          busy: startingProjectId == entry.project.id,
                          enabled: startingProjectId == null,
                          onOpen: () => onOpen(entry.project),
                          onAdd: () => onAddObservation(entry.project),
                        );
                        if (continuing.length == 1) {
                          return card(continuing.single);
                        }
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < continuing.length; i++) ...[
                                if (i > 0) const SizedBox(width: 12),
                                Expanded(child: card(continuing[i])),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const ScreenInsets.fromLTRB(20, 0, 20, 28),
          sliver: SliverList.list(
            children: [
              _SectionHeading(
                title: l10n.homeDiscoverTitle,
                subtitle: l10n.homeDiscoverSubtitle,
                onSeeAll: onExplore,
              ),
              if (showGettingStarted && !selection.hasParticipated)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: HomeGettingStarted(onHide: onHideGettingStarted),
                ),
              if (selection.discover.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(AppIcons.discover, size: 32, color: cs.primary),
                        const SizedBox(height: 12),
                        Text(
                          l10n.homeNoDiscoverProjects,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: onExplore,
                          child: Text(l10n.navExplore),
                        ),
                        TextButton(onPressed: onRetry, child: Text(l10n.retry)),
                      ],
                    ),
                  ),
                )
              else
                ...selection.discover.map(
                  (project) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: HomeDiscoveryItem(
                      project: project,
                      topics: {
                        for (final id in project.topics)
                          if (categories[id] case final String label) id: label,
                      },
                      category:
                          projectCategories[project.id] ??
                          _category(project, categories),
                      onOpen: () => onOpen(project),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

String? _category(Project project, Map<int, String> categories) {
  for (final id in project.topics) {
    if (categories.containsKey(id)) return categories[id];
  }
  return null;
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onSeeAll;
  const _SectionHeading({
    required this.title,
    required this.subtitle,
    required this.onSeeAll,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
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
              onPressed: onSeeAll,
              child: Text(AppLocalizations.of(context)!.spaceSeeAll),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 13,
            height: 1.4,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

class HomeResumeCard extends StatelessWidget {
  final HomeParticipation entry;
  final VoidCallback onOpen;
  final VoidCallback onAdd;
  final bool busy;
  final bool enabled;
  final bool wide;
  final bool paired;
  final double? statisticsHeight;
  const HomeResumeCard({
    super.key,
    required this.entry,
    required this.onOpen,
    required this.onAdd,
    this.busy = false,
    this.enabled = true,
    this.wide = false,
    this.paired = false,
    this.statisticsHeight,
  });
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final titleStyle = TextStyle(
      fontSize: 15,
      height: 1.25,
      fontWeight: FontWeight.w600,
      color: cs.onSurface,
    );
    final titleMeasure = TextPainter(
      text: TextSpan(text: 'Ag\nAg', style: titleStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final titleHeight = titleMeasure.height;
    titleMeasure.dispose();
    return Card(
      child: InkWell(
        key: ValueKey('home-resume-${entry.project.id}'),
        onTap: onOpen,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: wide ? 2.5 : 1.6,
                  child: _ProjectCover(project: entry.project),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: titleHeight,
                child: Text(
                  entry.project.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle,
                ),
              ),
              if (paired) const Spacer(),
              const SizedBox(height: 6),
              SizedBox(
                height: statisticsHeight,
                child: Semantics(
                  label: l10n.homePersonalObservationCount(
                    entry.observationCount,
                  ),
                  child: ExcludeSemantics(
                    child: Text(
                      l10n.homePersonalObservationCount(entry.observationCount),
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              FilledButton(
                key: ValueKey('home-add-observation-${entry.project.id}'),
                onPressed: enabled && !busy ? onAdd : null,
                style: FilledButton.styleFrom(
                  backgroundColor: cs.primaryContainer,
                  foregroundColor: cs.onPrimaryContainer,
                  minimumSize: const Size(48, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 12,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Opacity(
                      opacity: busy ? 0 : 1,
                      child: Row(
                        children: [
                          const Icon(AppIcons.addObservation, size: 18),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              l10n.homeAddObservation,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (busy)
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeDiscoveryItem extends StatelessWidget {
  final Map<int, String> topics;
  final Project project;
  final String? category;
  final VoidCallback onOpen;
  const HomeDiscoveryItem({
    super.key,
    required this.project,
    this.category,
    this.topics = const {},
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final description = (project.description ?? '')
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final secondary = description.isEmpty ? project.organization : description;
    return Card(
      child: InkWell(
        key: ValueKey('home-discover-item-${project.id}'),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 68,
                  height: 68,
                  child: _ProjectCover(project: project),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (secondary?.isNotEmpty == true)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          secondary!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    if (category != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: topics.isEmpty
                            ? TopicPill(category!)
                            : Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  TopicAction(
                                    id: topics.keys.first,
                                    label: topics.values.first,
                                    child: TopicPill(topics.values.first),
                                  ),
                                  if (topics.length > 1)
                                    TopicOverflow(
                                      topics: topics.entries.skip(1).toList(),
                                      child: TopicPill('+${topics.length - 1}'),
                                    ),
                                ],
                              ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Icon(
                  AppIcons.next,
                  size: 20,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectCover extends StatelessWidget {
  final Project project;
  const _ProjectCover({required this.project});
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: project.coverImage == null || project.coverImage!.trim().isEmpty
          ? const Icon(AppIcons.image, size: 30)
          : CachedNetworkImage(
              memCacheWidth: thumbnailDecodeWidth(
                context,
                MediaQuery.sizeOf(context).width,
              ),
              imageUrl: project.coverImage!,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              placeholder: (_, _) =>
                  const Center(child: Icon(AppIcons.image, size: 30)),
              errorWidget: (_, _, _) =>
                  const Icon(AppIcons.brokenImage, size: 30),
            ),
    ),
  );
}

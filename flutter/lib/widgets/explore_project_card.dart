import '../utils/thumbnail_decode.dart';
import '../theme/app_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/explore_projects.dart';
import '../models/project.dart';
import 'topic_action.dart';

/// Local Explore variant: no changes to Home, management or project details.
class ExploreProjectCard extends StatelessWidget {
  final ExploreProject entry;
  final Project? favoriteOverride;
  final String? category;
  final Map<int, String> topics;
  final bool participated;
  final bool visual;
  final bool stretch;
  final bool busy;
  final VoidCallback onOpen;
  final VoidCallback onFavorite;
  const ExploreProjectCard({
    super.key,
    required this.entry,
    this.favoriteOverride,
    this.category,
    this.topics = const {},
    this.participated = false,
    this.visual = false,
    this.stretch = false,
    this.busy = false,
    required this.onOpen,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final p = favoriteOverride ?? entry.project;
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final description = explorePlainText(p.description ?? '');
    final titleStyle = DefaultTextStyle.of(context).style
        .merge(Theme.of(context).textTheme.titleMedium)
        .copyWith(height: 1.25);
    final titleMeasure = TextPainter(
      text: TextSpan(text: 'Ag\nAg', style: titleStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final titleHeight = titleMeasure.height;
    titleMeasure.dispose();
    Widget cover() => ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: ColoredBox(
        color: cs.surfaceContainerHighest,
        child: p.coverImage == null || p.coverImage!.trim().isEmpty
            ? const Center(child: Icon(AppIcons.image, size: 28))
            : CachedNetworkImage(
                memCacheWidth: thumbnailDecodeWidth(
                  context,
                  MediaQuery.sizeOf(context).width,
                ),
                imageUrl: p.coverImage!,
                fit: BoxFit.cover,
                placeholder: (_, _) =>
                    const Center(child: Icon(AppIcons.image)),
                errorWidget: (_, _, _) =>
                    const Center(child: Icon(AppIcons.brokenImage)),
              ),
      ),
    );
    Widget tag(String label, {IconData? icon}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            if (icon != null)
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(icon, size: 13, color: cs.onSurfaceVariant),
                ),
              ),
            TextSpan(text: label),
          ],
        ),
        style: TextStyle(fontSize: 11, height: 1.3, color: cs.onSurfaceVariant),
      ),
    );

    final favoriteAction = p.isLiked
        ? l10n.exploreRemoveFavorite
        : l10n.exploreAddFavorite;
    final metrics = Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        Tooltip(
          message: l10n.homeObservationCount(p.contributions),
          child: Semantics(
            label: l10n.homeObservationCount(p.contributions),
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    AppIcons.observations,
                    size: 17,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      '${p.contributions}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Tooltip(
          message: favoriteAction,
          child: Semantics(
            label: '${l10n.exploreLikesCount(p.totalLikes)}. $favoriteAction',
            toggled: p.isLiked,
            child: TextButton.icon(
              key: ValueKey(
                'explore-favorite-${visual ? 'visual' : 'list'}-${p.id}',
              ),
              onPressed: busy ? null : onFavorite,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 10,
                ),
                foregroundColor: p.isLiked ? cs.primary : cs.onSurfaceVariant,
                textStyle: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontSize: 12),
              ),
              icon: busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      p.isLiked ? AppIcons.favoriteSelected : AppIcons.favorite,
                      size: 19,
                    ),
              label: ExcludeSemantics(
                child: Text(
                  '${p.totalLikes}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ),
      ],
    );
    final title = Text(
      p.name,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: titleStyle,
    );
    final body = <Widget>[
      if (visual) SizedBox(height: titleHeight, child: title) else title,
      if (description.isNotEmpty) ...[
        const SizedBox(height: 5),
        Text(
          description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            height: 1.35,
            color: cs.onSurfaceVariant,
          ),
        ),
      ],
      if (category != null && category!.isNotEmpty) ...[
        const SizedBox(height: 7),
        Align(
          alignment: Alignment.centerLeft,
          child: topics.isEmpty
              ? TopicPill(category!)
              : Wrap(
                  spacing: 7,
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
      if (p.isPrivate || p.isFinished || participated) ...[
        const SizedBox(height: 7),
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: [
            if (p.isPrivate)
              tag(l10n.badgePrivate, icon: AppIcons.privateProject),
            if (p.isFinished) tag(l10n.badgeFinished),
            if (participated)
              tag(l10n.exploreParticipated, icon: AppIcons.confirmed),
          ],
        ),
      ],
    ];
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('explore-card-${visual ? 'visual' : 'list'}-${p.id}'),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: visual
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AspectRatio(
                      aspectRatio: 1.45,
                      child: ExcludeSemantics(child: cover()),
                    ),
                    const SizedBox(height: 10),
                    ...body,
                    if (stretch) const Spacer(),
                    const SizedBox(height: 5),
                    metrics,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: SizedBox(width: 68, height: 68, child: cover()),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [...body, const SizedBox(height: 3), metrics],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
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

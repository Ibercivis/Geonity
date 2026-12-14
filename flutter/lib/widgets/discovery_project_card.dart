import '../utils/thumbnail_decode.dart';
import '../theme/app_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/project.dart';

/// Photo-first project tile shared by the home carousels and project grids.
class DiscoveryProjectCard extends StatelessWidget {
  static const imageAspectRatio = 1.05;
  final Project project;
  final String? categoryLabel;
  final bool offlineBadge;
  final bool draftBadge;
  final bool showFavorite;
  final VoidCallback onTap;
  final VoidCallback onLike;
  final VoidCallback onMap;
  final VoidCallback? onContinueDraft;

  const DiscoveryProjectCard({
    super.key,
    required this.project,
    this.categoryLabel,
    required this.offlineBadge,
    this.draftBadge = false,
    this.showFavorite = true,
    required this.onTap,
    required this.onLike,
    required this.onMap,
    this.onContinueDraft,
  });

  static double heightFor(
    double width,
    double textScale, {
    bool editableDraft = false,
  }) =>
      width / imageAspectRatio +
      112 * textScale +
      (editableDraft ? 52 * textScale : 0);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final label = draftBadge
        ? l10n.drafts
        : project.isFinished
        ? l10n.badgeFinished
        : project.isPrivate
        ? l10n.badgePrivate
        : categoryLabel ?? (project.isGlobal ? l10n.badgeGlobal : null);
    final hints = <(IconData, String)>[
      if (offlineBadge) (AppIcons.offline, l10n.projectAvailableOffline),
      if (project.fuzzy) (AppIcons.location, l10n.badgeFuzzy),
    ];
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        onLongPress: onMap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: imageAspectRatio,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(
                      color: cs.surfaceContainerHighest,
                      child: project.coverImage != null
                          ? CachedNetworkImage(
                              memCacheWidth: thumbnailDecodeWidth(
                                context,
                                MediaQuery.sizeOf(context).width,
                              ),
                              imageUrl: project.coverImage!,
                              fit: BoxFit.cover,
                              errorWidget: (_, _, _) => Icon(
                                AppIcons.image,
                                color: cs.onSurfaceVariant,
                                size: 40,
                              ),
                            )
                          : Icon(
                              AppIcons.image,
                              color: cs.onSurfaceVariant,
                              size: 40,
                            ),
                    ),
                    if (label != null)
                      Positioned(
                        top: 10,
                        left: 10,
                        right: showFavorite ? 48 : 10,
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .96),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF222222),
                                fontSize: 11,
                                height: 1.15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (showFavorite)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Semantics(
                          toggled: project.isLiked,
                          child: IconButton(
                            key: ValueKey('project-favorite-${project.id}'),
                            tooltip: project.isLiked
                                ? l10n.projectUnlike
                                : l10n.projectLike,
                            onPressed: onLike,
                            icon: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              child: Stack(
                                key: ValueKey(project.isLiked),
                                alignment: Alignment.center,
                                children: [
                                  Icon(
                                    AppIcons.favoriteSelected,
                                    size: 23,
                                    color: project.isLiked
                                        ? cs.primary
                                        : Colors.black45,
                                  ),
                                  const Icon(
                                    AppIcons.favorite,
                                    size: 23,
                                    color: Colors.white,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black38,
                                        blurRadius: 3,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (hints.isNotEmpty)
                      Positioned(
                        bottom: 8,
                        left: 8,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: hints
                              .map(
                                (hint) => Padding(
                                  padding: const EdgeInsets.only(right: 4),
                                  child: Tooltip(
                                    message: hint.$2,
                                    child: Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: .95,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        hint.$1,
                                        size: 15,
                                        color: const Color(0xFF222222),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                project.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
            ),
            if (project.organization?.isNotEmpty == true)
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 3, 2, 0),
                child: Text(
                  project.organization!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.3,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
            Row(
              children: [
                Flexible(
                  child: TextButton.icon(
                    onPressed: onMap,
                    style: TextButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      minimumSize: const Size(48, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      foregroundColor: cs.onSurfaceVariant,
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                    icon: const Icon(AppIcons.observations, size: 17),
                    label: Text(
                      '${project.contributions}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Icon(
                  project.isLiked
                      ? AppIcons.favoriteSelected
                      : AppIcons.favorite,
                  size: 17,
                  color: project.isLiked ? cs.primary : cs.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    '${project.totalLikes}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            if (onContinueDraft != null)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onContinueDraft,
                  icon: const Icon(AppIcons.edit, size: 16),
                  label: Text(l10n.continueLabel),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

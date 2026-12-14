import '../utils/thumbnail_decode.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/project.dart';
import '../theme/app_icons.dart';

/// Compact personal/history/management row, independent from catalog cards.
class PersonalProjectRow extends StatelessWidget {
  final Project project;
  final bool management;
  final bool metadataAvailable;
  final VoidCallback onOpen;
  final Widget? trailing;
  const PersonalProjectRow({
    super.key,
    required this.project,
    this.management = false,
    this.metadataAvailable = true,
    required this.onOpen,
    this.trailing,
  });
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    Widget badge(String label, {IconData? icon}) => Container(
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
    Widget metric(
      IconData icon,
      int value,
      String label, {
      bool selected = false,
    }) => Tooltip(
      message: label,
      child: Semantics(
        label: label,
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? cs.primary : cs.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  '$value',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('personal-project-${project.id}'),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: SizedBox(
                    width: 60,
                    height: 60,
                    child: ColoredBox(
                      color: cs.surfaceContainerHighest,
                      child:
                          project.coverImage == null ||
                              project.coverImage!.isEmpty
                          ? Icon(AppIcons.image, color: cs.onSurfaceVariant)
                          : CachedNetworkImage(
                              memCacheWidth: thumbnailDecodeWidth(context, 60),
                              imageUrl: project.coverImage!,
                              fit: BoxFit.cover,
                              placeholder: (_, _) => Icon(
                                AppIcons.image,
                                color: cs.onSurfaceVariant,
                              ),
                              errorWidget: (_, _, _) => Icon(
                                AppIcons.brokenImage,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.name.trim().isEmpty
                          ? l10n.spaceProjectReference(project.id)
                          : project.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(height: 1.25),
                    ),
                    if (metadataAvailable &&
                        (management ||
                            project.isFinished ||
                            project.isPrivate)) ...[
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 5,
                        runSpacing: 5,
                        children: [
                          if (management)
                            badge(
                              project.isDraft
                                  ? l10n.editorServerDraft
                                  : project.isFinished
                                  ? l10n.badgeFinished
                                  : l10n.spacePublished,
                            )
                          else if (project.isFinished)
                            badge(l10n.badgeFinished),
                          if (project.isPrivate)
                            badge(
                              l10n.badgePrivate,
                              icon: AppIcons.privateProject,
                            ),
                        ],
                      ),
                    ],
                    if (metadataAvailable) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 15,
                        runSpacing: 5,
                        children: [
                          metric(
                            AppIcons.observations,
                            project.contributions,
                            l10n.homeObservationCount(project.contributions),
                          ),
                          metric(
                            project.isLiked
                                ? AppIcons.favoriteSelected
                                : AppIcons.favorite,
                            project.totalLikes,
                            l10n.exploreLikesCount(project.totalLikes),
                            selected: project.isLiked,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing ??
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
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

import '../utils/thumbnail_decode.dart';
import '../theme/app_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/project.dart';

/// Wider, descriptive cards for finding a project, rather than resuming one.
class ProjectDiscoveryCard extends StatelessWidget {
  final Project project;
  final String? categoryLabel;
  final VoidCallback onOpen;

  const ProjectDiscoveryCard({
    super.key,
    required this.project,
    this.categoryLabel,
    required this.onOpen,
  });

  static double heightFor(double width, double scale) =>
      width * 9 / 16 + (scale > 1.3 ? 196 : 174) * scale;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final description = (project.description ?? '')
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final label = project.isFinished
        ? l10n.badgeFinished
        : project.isPrivate
        ? l10n.badgePrivate
        : categoryLabel;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: cs.surfaceContainerHighest,
                    child: project.coverImage == null
                        ? Icon(
                            AppIcons.image,
                            color: cs.onSurfaceVariant,
                            size: 40,
                          )
                        : CachedNetworkImage(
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
                          ),
                  ),
                  if (label != null)
                    Positioned(
                      top: 12,
                      left: 12,
                      right: 12,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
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
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    if (project.organization?.isNotEmpty == true)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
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
                    if (description.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: onOpen,
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              alignment: Alignment.centerLeft,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(child: Text(l10n.discoverProjectCta)),
                                const SizedBox(width: 6),
                                const Icon(AppIcons.forward, size: 16),
                              ],
                            ),
                          ),
                        ),
                        Semantics(
                          key: ValueKey('discover-observations-${project.id}'),
                          label:
                              '${l10n.profileObservations}: ${project.contributions}',
                          child: ExcludeSemantics(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  AppIcons.observations,
                                  size: 18,
                                  color: cs.onSurfaceVariant,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${project.contributions}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

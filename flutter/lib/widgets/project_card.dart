import '../theme/screen_insets.dart';
import '../utils/thumbnail_decode.dart';
import '../theme/app_icons.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/project.dart';
import '../screens/project_detail_screen.dart';
import '../services/offline_service.dart';

class ProjectCard extends StatefulWidget {
  final Project project;
  final EdgeInsets? margin;
  final VoidCallback? onProjectDeleted;
  final bool compact;
  const ProjectCard({
    super.key,
    required this.project,
    this.margin,
    this.onProjectDeleted,
    this.compact = false,
  });
  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  bool _isOffline = false;
  @override
  void initState() {
    super.initState();
    _refreshOffline();
  }

  Future<void> _refreshOffline() async {
    try {
      final offline = await OfflineService().isProjectOffline(
        widget.project.id,
      );
      if (mounted) setState(() => _isOffline = offline);
    } catch (error) {
      // A storage failure must not prevent opening an otherwise usable project.
      debugPrint('Offline project badge unavailable: $error');
    }
  }

  Future<void> _open() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProjectDetailScreen(projectId: widget.project.id),
      ),
    );
    if (!mounted) return;
    if (result == true) widget.onProjectDeleted?.call();
    _refreshOffline();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final project = widget.project;
    final description = project.description
        ?.replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return Card(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin:
          widget.margin ??
          const ScreenInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: _open,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: ColoredBox(
                    color: cs.surfaceContainerHighest,
                    child: project.coverImage == null
                        ? Icon(AppIcons.image, color: cs.onSurfaceVariant)
                        : CachedNetworkImage(
                            memCacheWidth: thumbnailDecodeWidth(context, 72),
                            imageUrl: project.coverImage!,
                            fit: BoxFit.cover,
                            errorWidget: (_, _, _) => Icon(
                              AppIcons.image,
                              color: cs.onSurfaceVariant,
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
                      project.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(fontSize: 14),
                    ),
                    if (project.isFinished)
                      Text(
                        AppLocalizations.of(context)!.badgeFinished,
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    if (!widget.compact && description?.isNotEmpty == true)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              AppIcons.observations,
                              size: 16,
                              color: cs.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${project.contributions}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              project.isLiked
                                  ? AppIcons.favoriteSelected
                                  : AppIcons.favorite,
                              size: 16,
                              color: project.isLiked
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${project.totalLikes}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        if (_isOffline)
                          Tooltip(
                            message: AppLocalizations.of(
                              context,
                            )!.projectAvailableOffline,
                            child: Icon(
                              AppIcons.offline,
                              size: 16,
                              color: cs.primary,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(AppIcons.next, color: cs.onSurfaceVariant, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

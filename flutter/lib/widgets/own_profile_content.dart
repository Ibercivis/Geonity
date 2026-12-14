import '../theme/screen_insets.dart';
import '../utils/thumbnail_decode.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_icons.dart';
import '../utils/image_utils.dart';
import 'project_editor_widgets.dart';

String cleanProfileText(dynamic value) {
  final text = value?.toString().trim() ?? '';
  return ['null', 'undefined'].contains(text.toLowerCase()) ? '' : text;
}

class OwnProfileContent extends StatelessWidget {
  final Map<String, dynamic> data;
  final int? observations;
  final int? createdProjects;
  final VoidCallback onBack, onEdit, onSettings, onSpace, onCommunity;
  const OwnProfileContent({
    super.key,
    required this.data,
    this.observations,
    this.createdProjects,
    required this.onBack,
    required this.onEdit,
    required this.onSettings,
    required this.onSpace,
    required this.onCommunity,
  });
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final username = cleanProfileText(data['username']);
    final name = [
      cleanProfileText(data['first_name']),
      cleanProfileText(data['last_name']),
    ].where((v) => v.isNotEmpty).join(' ');
    final bio = cleanProfileText(data['biography']);
    final cover = getImageUrl(cleanProfileText(data['cover']));
    final display = name.isNotEmpty
        ? name
        : username.isNotEmpty
        ? username
        : l.myProfile;
    Widget control(IconData icon, String label, VoidCallback action) => Padding(
      padding: const EdgeInsets.only(left: 6),
      child: IconButton.filledTonal(
        tooltip: label,
        onPressed: action,
        style: IconButton.styleFrom(
          backgroundColor: cs.surface,
          foregroundColor: cs.primary,
          minimumSize: const Size(48, 48),
        ),
        icon: Icon(icon),
      ),
    );
    Widget statistic(int? count, String label, IconData icon) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.primaryContainer.withValues(alpha: .55),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: cs.primary, size: 27),
            const SizedBox(height: 10),
            Text(
              count?.toString() ?? '—',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: SizedBox(
            height:
                (cover.isEmpty ? 168 : 260) + MediaQuery.paddingOf(context).top,
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  bottom: 32,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                    child: ColoredBox(
                      color: cs.primaryContainer,
                      child: cover.isEmpty
                          ? const SizedBox.expand()
                          : CachedNetworkImage(
                              memCacheWidth: thumbnailDecodeWidth(
                                context,
                                MediaQuery.sizeOf(context).width,
                              ),
                              imageUrl: cover,
                              fit: BoxFit.cover,
                              errorWidget: (_, _, _) => const SizedBox.expand(),
                            ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 8 * ScreenInsets.horizontalScale,
                  right: 12 * ScreenInsets.horizontalScale,
                  child: SafeArea(
                    bottom: false,
                    child: Row(
                      children: [
                        control(
                          AppIcons.back,
                          MaterialLocalizations.of(context).backButtonTooltip,
                          onBack,
                        ),
                        const Spacer(),
                        control(AppIcons.settings, l.settings, onSettings),
                        control(AppIcons.edit, l.edit, onEdit),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 20 * ScreenInsets.horizontalScale,
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: cs.surface,
                      border: Border.all(color: cs.surface, width: 5),
                    ),
                    child: CircleAvatar(
                      backgroundColor: cs.primaryContainer,
                      child: Text(
                        display.characters.first.toUpperCase(),
                        style: Theme.of(
                          context,
                        ).textTheme.headlineLarge?.copyWith(color: cs.primary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const ScreenInsets.fromLTRB(20, 12, 20, 28),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  display,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                if (username.isNotEmpty && username != display)
                  Text(
                    '@${username.replaceFirst(RegExp(r'^@'), '')}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                if (bio.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(bio),
                  ),
                const SizedBox(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    statistic(
                      observations,
                      l.spaceMyObservations,
                      AppIcons.observe,
                    ),
                    const SizedBox(width: 12),
                    statistic(
                      createdProjects,
                      l.uxCreatedProjects,
                      AppIcons.space,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                ProjectEditorTile(
                  title: l.mySpace,
                  subtitle: l.uxSpaceHint,
                  icon: AppIcons.space,
                  onTap: onSpace,
                ),
                const Divider(height: 28),
                Text(
                  l.uxAccount,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ProjectEditorTile(
                  title: l.uxAccountSettings,
                  subtitle: l.uxAccountHint,
                  icon: AppIcons.settings,
                  onTap: onSettings,
                ),
                const Divider(height: 28),
                Text(
                  l.uxCommunity,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ProjectEditorTile(
                  title: l.telegramCommunity,
                  subtitle: l.uxCommunityHint,
                  icon: AppIcons.participation,
                  onTap: onCommunity,
                  trailing: const Icon(AppIcons.externalLink),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

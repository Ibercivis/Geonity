import '../theme/screen_insets.dart';
import '../utils/thumbnail_decode.dart';
import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import '../l10n/app_localizations.dart';
import '../models/category.dart';
import '../models/organization.dart';
import '../models/project_detail.dart';
import '../theme/app_icons.dart';
import 'topic_action.dart';
import '../screens/topic_explore_screen.dart';

/// Content of the shared project detail: role-dependent actions stay in the host.
class ProjectDetailContent extends StatefulWidget {
  final ProjectDetail project;
  final List<Category> categories;
  final List<Organization> organizations;
  final bool liked;
  final bool liking;
  final VoidCallback onBack;
  final VoidCallback onShare;
  final VoidCallback? onOptions;
  final VoidCallback onLike;
  final VoidCallback onMap;
  final ValueChanged<Organization> onOrganization;

  const ProjectDetailContent({
    super.key,
    required this.project,
    required this.categories,
    required this.organizations,
    required this.liked,
    this.liking = false,
    required this.onBack,
    required this.onShare,
    this.onOptions,
    required this.onLike,
    required this.onMap,
    required this.onOrganization,
  });

  @override
  State<ProjectDetailContent> createState() => _ProjectDetailContentState();
}

class _ProjectDetailContentState extends State<ProjectDetailContent> {
  // Once per project per app session. No user or server data is changed.
  static final _introduced = <int>{};
  final _scroll = ScrollController(keepScrollOffset: false);
  late bool _compact;
  double _actionHeight = 240;
  double _pinAt = 240;
  bool _pinned = false;
  ProjectDetail get project => widget.project;
  List<Category> get categories => widget.categories;
  List<Organization> get organizations => widget.organizations;
  bool get liked => widget.liked;
  bool get liking => widget.liking;
  VoidCallback get onBack => widget.onBack;
  VoidCallback get onShare => widget.onShare;
  VoidCallback? get onOptions => widget.onOptions;
  VoidCallback get onLike => widget.onLike;
  VoidCallback get onMap => widget.onMap;
  ValueChanged<Organization> get onOrganization => widget.onOrganization;

  @override
  void initState() {
    super.initState();
    _compact =
        !project.statusKnown ||
        project.isFinished ||
        project.isDraft ||
        !_introduced.add(project.id);
    _scroll.addListener(() {
      final pin = _scroll.offset >= _pinAt;
      final collapse = !_compact && _scroll.offset > 48;
      if (pin != _pinned || collapse) {
        setState(() {
          _pinned = pin;
          if (collapse) _compact = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final viewport = MediaQuery.sizeOf(context);
    final coverHeight = (viewport.height * .29).clamp(
      MediaQuery.paddingOf(context).top + 116,
      300.0,
    );
    _pinAt = coverHeight - 28 - MediaQuery.paddingOf(context).top - 64;
    final observations = project.count('contributions');
    final likes = project.count('total_likes');
    final compact =
        _compact ||
        MediaQuery.sizeOf(context).height < 600 ||
        MediaQuery.textScalerOf(context).scale(1) > 1.5;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _pinned || project.coverUrl.isEmpty
          ? (theme.brightness == Brightness.dark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark)
          : SystemUiOverlayStyle.light,
      child: Stack(
        children: [
          Positioned.fill(child: ColoredBox(color: colors.surface)),
          SingleChildScrollView(
            controller: _scroll,
            child: Stack(
              children: [
                SizedBox(
                  key: const ValueKey('project-cover'),
                  height: coverHeight,
                  width: double.infinity,
                  child: project.coverUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: project.coverUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, _) => _imagePlaceholder(context),
                          errorWidget: (_, _, _) => _imagePlaceholder(context),
                        )
                      : _imagePlaceholder(context),
                ),
                Padding(
                  padding: EdgeInsets.only(top: coverHeight - 28),
                  child: Container(
                    key: const ValueKey('project-editorial-surface'),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(30),
                      ),
                    ),
                    padding: ScreenInsets.fromLTRB(
                      20,
                      20,
                      20,
                      _actionHeight + 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (!project.statusKnown)
                              _StatusPill(
                                label: l10n.projectCachedStatus,
                                icon: AppIcons.cloudOffline,
                              )
                            else if (project.isDraft)
                              _StatusPill(
                                label: l10n.drafts,
                                icon: AppIcons.drafts,
                              )
                            else if (project.isFinished)
                              _StatusPill(
                                label: l10n.badgeFinished,
                                icon: AppIcons.archive,
                              )
                            else
                              _StatusPill(
                                label: l10n.projectStatusActive,
                                icon: AppIcons.activeProject,
                                positive: true,
                              ),
                            if (project.isPrivate)
                              _StatusPill(
                                label: l10n.badgePrivate,
                                icon: AppIcons.privateProject,
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          project.name.isEmpty
                              ? l10n.spaceProjectReference(project.id)
                              : project.name,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontSize: 26,
                            height: 1.15,
                          ),
                        ),
                        if (observations != null || likes != null) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 24,
                            runSpacing: 0,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (observations != null)
                                Tooltip(
                                  message: l10n.homeObservationCount(
                                    observations,
                                  ),
                                  child: Semantics(
                                    label: l10n.homeObservationCount(
                                      observations,
                                    ),
                                    excludeSemantics: true,
                                    child: SizedBox(
                                      height: 48,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            AppIcons.observations,
                                            size: 23,
                                            color: colors.onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              '$observations',
                                              style:
                                                  theme.textTheme.titleMedium,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              if (likes != null)
                                Semantics(
                                  label: l10n.exploreLikesCount(likes),
                                  toggled: liked,
                                  child: TextButton.icon(
                                    onPressed: liking ? null : onLike,
                                    icon: liking
                                        ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Icon(
                                            liked
                                                ? AppIcons.favoriteSelected
                                                : AppIcons.favorite,
                                            size: 24,
                                          ),
                                    label: Text(
                                      '$likes',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      foregroundColor: liked
                                          ? colors.primary
                                          : colors.onSurfaceVariant,
                                      minimumSize: const Size(48, 48),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                        if (organizations.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          for (final organization in organizations.take(2))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: ProjectOrganizationRow(
                                organization: organization,
                                onTap: () => onOrganization(organization),
                              ),
                            ),
                          if (organizations.length > 2)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => _showOrganizations(context),
                                child: Text(l10n.spaceSeeAllObservations),
                              ),
                            ),
                        ] else if (project.creatorName.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          Text(
                            l10n.projectCreatedBy(project.creatorName),
                            style: theme.textTheme.titleSmall,
                          ),
                        ],

                        if (project.description.trim().isNotEmpty) ...[
                          const SizedBox(height: 12),
                          ProjectDescription(html: project.description),
                        ],
                        if (categories.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              for (final (index, category)
                                  in categories.take(2).indexed) ...[
                                if (index > 0) const SizedBox(width: 8),
                                Flexible(
                                  child: Tooltip(
                                    message: category.name,
                                    child: TopicAction(
                                      id: category.id,
                                      label: category.name,
                                      child: _CategoryPill(
                                        label: category.name,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                              if (categories.length > 2)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: TextButton(
                                    onPressed: () => _showCategories(context),
                                    style: _pillStyle(context),
                                    child: _CategoryPill(
                                      label: '+${categories.length - 2}',
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 18),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              color: _pinned ? colors.surface : Colors.transparent,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const ScreenInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      _CoverAction(
                        icon: AppIcons.back,
                        label: MaterialLocalizations.of(
                          context,
                        ).backButtonTooltip,
                        onPressed: onBack,
                      ),
                      if (_pinned) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            project.name,
                            key: const ValueKey('project-pinned-title'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ] else
                        const Spacer(),
                      _CoverAction(
                        icon: AppIcons.share,
                        label: l10n.projectShareAction,
                        onPressed: onShare,
                      ),
                      if (onOptions != null) ...[
                        const SizedBox(width: 8),
                        _CoverAction(
                          icon: AppIcons.projectOptions,
                          label: l10n.projectOptions,
                          onPressed: onOptions!,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16 * ScreenInsets.horizontalScale,
            right: 16 * ScreenInsets.horizontalScale,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _MeasureContent(
                  onSize: (size) {
                    final height =
                        size.height + MediaQuery.paddingOf(context).bottom + 12;
                    if (mounted && _actionHeight != height) {
                      setState(() => _actionHeight = height);
                    }
                  },
                  child: Material(
                    elevation: 3,
                    shadowColor: colors.shadow.withValues(alpha: .2),
                    borderRadius: BorderRadius.circular(18),
                    clipBehavior: Clip.antiAlias,
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      alignment: Alignment.bottomCenter,
                      child: ProjectMapAction(
                        project: project,
                        onPressed: onMap,
                        compact: compact,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: Center(
      child: Icon(
        AppIcons.image,
        size: 40,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );

  void _showCategories(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .4,
      minChildSize: .25,
      maxChildSize: .85,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const ScreenInsets.all(20),
        children: [
          Text(
            AppLocalizations.of(context)!.exploreThemes,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          for (final category in categories)
            ListTile(
              leading: Icon(AppIcons.category(category.id)),
              title: Text(category.name),
              onTap: () {
                Navigator.of(context).pop();
                openTopicExplorer(this.context, category.id);
              },
            ),
        ],
      ),
    ),
  );

  void _showOrganizations(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .5,
      minChildSize: .25,
      maxChildSize: .9,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const ScreenInsets.all(20),
        children: [
          Text(
            AppLocalizations.of(context)!.projectAllOrganizations,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          for (final organization in organizations)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ProjectOrganizationRow(
                organization: organization,
                onTap: () {
                  Navigator.pop(context);
                  onOrganization(organization);
                },
              ),
            ),
        ],
      ),
    ),
  );
}

class _CoverAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  const _CoverAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    shape: const CircleBorder(),
    elevation: 1,
    child: IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: 24),
      tooltip: label,
      constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
    ),
  );
}

class _StatusPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool positive;
  const _StatusPill({
    required this.label,
    required this.icon,
    this.positive = false,
  });
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = positive
        ? (dark ? const Color(0xFF96E4B0) : const Color(0xFF23743C))
        : colors.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: positive
            ? (dark ? const Color(0xFF183E29) : const Color(0xFFDEF1DF))
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (positive)
            Container(
              key: const ValueKey('project-active-dot'),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: foreground,
                shape: BoxShape.circle,
              ),
            )
          else
            Icon(icon, size: 17, color: foreground),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

ButtonStyle _pillStyle(BuildContext context) => TextButton.styleFrom(
  foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
  minimumSize: const Size(48, 48),
  padding: EdgeInsets.zero,
  shape: const StadiumBorder(),
);

class _CategoryPill extends StatelessWidget {
  final String label;
  const _CategoryPill({required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    ),
  );
}

class ProjectOrganizationRow extends StatelessWidget {
  final Organization organization;
  final VoidCallback onTap;
  const ProjectOrganizationRow({
    super.key,
    required this.organization,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: SizedBox(
          width: 40,
          height: 40,
          child: organization.logo?.isNotEmpty == true
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    memCacheWidth: thumbnailDecodeWidth(context, 40),
                    imageUrl: organization.logo!,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => Icon(
                      AppIcons.organizations,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                )
              : Icon(
                  AppIcons.organizations,
                  color: colors.onSurfaceVariant,
                  size: 28,
                ),
        ),
        title: Text(
          AppLocalizations.of(context)!.projectOrganizations,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          organization.name,
          style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
        ),
        trailing: const Icon(AppIcons.next, size: 20),
        onTap: onTap,
      ),
    );
  }
}

class ProjectMapAction extends StatelessWidget {
  final ProjectDetail project;
  final VoidCallback onPressed;
  final bool compact;
  const ProjectMapAction({
    super.key,
    required this.project,
    required this.onPressed,
    this.compact = false,
  });
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final active =
        project.statusKnown && !project.isFinished && !project.isDraft;
    final title = !project.statusKnown
        ? l10n.projectCachedStatus
        : project.isDraft
        ? l10n.drafts
        : active
        ? l10n.projectMapTitle
        : l10n.projectClosedTitle;
    final description = !project.statusKnown
        ? l10n.projectCachedDescription
        : project.isDraft
        ? l10n.projectDraftDescription
        : active
        ? l10n.projectMapDescription
        : l10n.projectClosedDescription;
    return Container(
      padding: EdgeInsets.all(compact ? 10 : 16),
      decoration: BoxDecoration(
        color: active
            ? colors.primaryContainer.withValues(alpha: .65)
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!compact) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  active ? AppIcons.map : AppIcons.archive,
                  size: 28,
                  color: active ? colors.primary : colors.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          if (active)
            ElevatedButton.icon(
              onPressed: onPressed,
              icon: const Icon(AppIcons.map, size: 22),
              label: Text(l10n.projectMapButton, textAlign: TextAlign.center),
            )
          else
            OutlinedButton.icon(
              onPressed: onPressed,
              icon: const Icon(AppIcons.map, size: 22),
              label: Text(
                l10n.projectClosedButton,
                textAlign: TextAlign.center,
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.onSurface,
              ),
            ),
        ],
      ),
    );
  }
}

/// Keep the creator's HTML intact. Only the visible height changes when collapsed.
class ProjectDescription extends StatefulWidget {
  final String html;
  const ProjectDescription({super.key, required this.html});
  @override
  State<ProjectDescription> createState() => _ProjectDescriptionState();
}

class _ProjectDescriptionState extends State<ProjectDescription> {
  double? _height;
  bool _expanded = false;
  @override
  void didUpdateWidget(covariant ProjectDescription oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.html != widget.html) {
      _height = null;
      _expanded = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Native line metrics round leading; font-size arithmetic can falsely flag
    // three fully visible lines as overflow (e.g. 69px versus 67.5px).
    final line = TextPainter(
      text: TextSpan(
        text: ' ',
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(fontSize: 15, height: 1.5),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final collapsedHeight = line.computeLineMetrics().first.height * 3;
    line.dispose();
    final overflowing = _height != null && _height! > collapsedHeight + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => ClipRect(
            child: SizedBox(
              height: _expanded
                  ? (_height ?? collapsedHeight)
                  : math.min(_height ?? collapsedHeight, collapsedHeight),
              child: OverflowBox(
                alignment: Alignment.topLeft,
                minHeight: 0,
                maxHeight: double.infinity,
                child: SizedBox(
                  width: constraints.maxWidth,
                  child: _MeasureContent(
                    onSize: (size) {
                      if (mounted && _height != size.height) {
                        setState(() => _height = size.height);
                      }
                    },
                    child: HtmlWidget(
                      widget.html,
                      textStyle: const TextStyle(fontSize: 15, height: 1.5),
                      customStylesBuilder: (element) => element.localName == 'p'
                          ? {
                              'margin': element.nextElementSibling == null
                                  ? '0'
                                  : '0 0 6px 0',
                            }
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (overflowing)
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(48, 48),
            ),
            onPressed: () => setState(() => _expanded = !_expanded),
            child: Text(
              _expanded
                  ? AppLocalizations.of(context)!.projectReadLess
                  : AppLocalizations.of(context)!.projectReadMore,
            ),
          ),
      ],
    );
  }
}

class _MeasureContent extends SingleChildRenderObjectWidget {
  final ValueChanged<Size> onSize;
  const _MeasureContent({required this.onSize, required super.child});
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _MeasureContentRender(onSize);
  @override
  void updateRenderObject(
    BuildContext context,
    covariant _MeasureContentRender renderObject,
  ) => renderObject.onSize = onSize;
}

class _MeasureContentRender extends RenderProxyBox {
  ValueChanged<Size> onSize;
  Size? _lastSize;
  _MeasureContentRender(this.onSize);
  @override
  void performLayout() {
    super.performLayout();
    if (_lastSize == size) return;
    _lastSize = size;
    final measuredSize = size;
    WidgetsBinding.instance.addPostFrameCallback((_) => onSize(measuredSize));
  }
}

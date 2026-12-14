import '../theme/screen_insets.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../l10n/app_localizations.dart';
import '../models/organization.dart';
import '../models/project.dart';
import '../theme/app_icons.dart';
import '../theme/observation_surfaces.dart';
import 'project_card.dart';
import 'project_detail_content.dart' show ProjectDescription;

/// Explicit constraints + contain prevent panoramic logos from covering titles.
class OrganizationLogo extends StatelessWidget {
  final String? url;
  final double size;
  const OrganizationLogo({super.key, this.url, this.size = 64});
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * .16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      shape: BoxShape.circle,
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    child: url == null || url!.isEmpty
        ? Icon(
            AppIcons.organizations,
            size: size * .42,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          )
        : CachedNetworkImage(
            imageUrl: url!,
            fit: BoxFit.contain,
            memCacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                .ceil(),
            errorWidget: (_, _, _) =>
                Icon(AppIcons.organizations, size: size * .42),
          ),
  );
}

class OrganizationDirectoryTile extends StatelessWidget {
  final Organization organization;
  final String types;
  final VoidCallback onTap;
  const OrganizationDirectoryTile({
    super.key,
    required this.organization,
    required this.types,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            OrganizationLogo(url: organization.logo, size: 56),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    organization.name,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (types.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      types,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              AppIcons.forward,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
      ),
    ),
  );
}

class OrganizationProfileContent extends StatefulWidget {
  final Organization organization;
  final List<Project> projects;
  final String types;
  final int? memberCount;
  final Map<int, String> members;
  final String? role;
  final String? website;
  final String? email;
  final VoidCallback onBack;
  final VoidCallback? onOptions;
  final ValueChanged<Uri> onLink;
  const OrganizationProfileContent({
    super.key,
    required this.organization,
    required this.projects,
    required this.types,
    required this.onBack,
    required this.onLink,
    this.memberCount,
    this.members = const {},
    this.role,
    this.website,
    this.email,
    this.onOptions,
  });
  @override
  State<OrganizationProfileContent> createState() =>
      _OrganizationProfileContentState();
}

class _OrganizationProfileContentState
    extends State<OrganizationProfileContent> {
  final _scroll = ScrollController(keepScrollOffset: false);
  bool _pinned = false;
  double _coverHeight = 220;
  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final value = _scroll.offset > _coverHeight - 72;
      if (value != _pinned) setState(() => _pinned = value);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Widget _control(IconData icon, String label, VoidCallback action) => Material(
    color: Theme.of(context).colorScheme.surface,
    shape: const CircleBorder(),
    elevation: 1,
    child: IconButton(
      onPressed: action,
      tooltip: label,
      icon: Icon(icon),
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    ),
  );

  void _showMembers() {
    final title = AppLocalizations.of(context)!.organizationMembers;
    final entries = widget.members.entries.toList();
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SizedBox(
        height: MediaQuery.sizeOf(context).height * .65,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const CloseButton(),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: entries.length,
                itemBuilder: (_, index) => ListTile(
                  key: ValueKey('organization-member-${entries[index].key}'),
                  leading: const CircleAvatar(child: Icon(AppIcons.user)),
                  title: Text(entries[index].value),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final org = widget.organization;
    _coverHeight = (MediaQuery.sizeOf(context).height * .24).clamp(
      180.0,
      220.0,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _pinned && Theme.of(context).brightness == Brightness.light
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          children: [
            ColoredBox(
              color: ObservationSurfaces.background(context),
              child: SingleChildScrollView(
                controller: _scroll,
                child: Stack(
                  children: [
                    Container(
                      key: const ValueKey('organization-cover'),
                      height: _coverHeight,
                      width: double.infinity,
                      color: const Color(0xFF061128),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (org.cover != null)
                            CachedNetworkImage(
                              imageUrl: org.cover!,
                              fit: BoxFit.cover,
                              errorWidget: (_, _, _) => const SizedBox.shrink(),
                            ),
                          // Keep status icons legible even on white covers.
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0x99061128), Colors.transparent],
                                stops: [0, .55],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: _coverHeight - 24),
                      child: Container(
                        key: const ValueKey('organization-editorial-surface'),
                        constraints: BoxConstraints(
                          minHeight: math.max(
                            0,
                            constraints.maxHeight - _coverHeight + 24,
                          ),
                        ),
                        padding: const ScreenInsets.fromLTRB(20, 68, 20, 28),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(28),
                          ),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                org.name,
                                key: const ValueKey('organization-name'),
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              if (widget.types.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    widget.types,
                                    style: TextStyle(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              if (widget.role != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    widget.role!,
                                    style: TextStyle(color: colors.primary),
                                  ),
                                ),
                              if (org.description?.isNotEmpty == true) ...[
                                const SizedBox(height: 16),
                                ProjectDescription(html: org.description!),
                              ],
                              const SizedBox(height: 18),
                              IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: _stat(
                                        'organization-project-count',
                                        widget.projects.length,
                                        l.projectsLabel,
                                      ),
                                    ),
                                    if (widget.memberCount != null) ...[
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Semantics(
                                          button: widget.members.isNotEmpty,
                                          label: l.organizationMembers,
                                          child: InkWell(
                                            key: const ValueKey(
                                              'organization-members-open',
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            onTap: widget.members.isEmpty
                                                ? null
                                                : _showMembers,
                                            child: _stat(
                                              'organization-member-count',
                                              widget.memberCount!,
                                              l.orgMemberCountLabel(
                                                widget.memberCount!,
                                              ),
                                              expandable:
                                                  widget.members.isNotEmpty,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              _contact(),
                              const SizedBox(height: 24),
                              Text(
                                l.projectsLabel,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 12),
                              if (widget.projects.isEmpty)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      AppIcons.projects,
                                      size: 18,
                                      color: colors.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        l.orgProjectsEmpty,
                                        style: TextStyle(
                                          color: colors.onSurfaceVariant,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              for (final project in widget.projects)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: ProjectCard(
                                    project: project,
                                    margin: EdgeInsets.zero,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: _coverHeight - 64,
                      left: 20 * ScreenInsets.horizontalScale,
                      child: OrganizationLogo(
                        key: const ValueKey('organization-logo'),
                        url: org.logo,
                        size: 96,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ColoredBox(
                color: _pinned ? colors.surface : Colors.transparent,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const ScreenInsets.fromLTRB(12, 8, 12, 8),
                    child: Row(
                      children: [
                        _control(
                          AppIcons.back,
                          MaterialLocalizations.of(context).backButtonTooltip,
                          widget.onBack,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _pinned
                              ? Text(
                                  org.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                )
                              : const SizedBox(),
                        ),
                        if (widget.onOptions != null)
                          _control(
                            AppIcons.projectOptions,
                            l.optionsLabel,
                            widget.onOptions!,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(
    String key,
    int count,
    String label, {
    bool expandable = false,
  }) => Container(
    key: ValueKey(key),
    constraints: const BoxConstraints(minHeight: 76),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
    decoration: BoxDecoration(
      color: ObservationSurfaces.background(context),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '$count',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (expandable) ...[
              const SizedBox(width: 4),
              Icon(
                AppIcons.expand,
                size: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ],
        ),
      ],
    ),
  );

  Widget _contact() {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final website = Uri.tryParse(widget.website?.trim() ?? '');
    final hasWebsite =
        website != null &&
        ['http', 'https'].contains(website.scheme) &&
        website.host.isNotEmpty;
    final email = widget.email?.trim() ?? '';
    final hasEmail = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);
    if (!hasWebsite && !hasEmail) return const SizedBox.shrink();
    return Padding(
      key: const ValueKey('organization-contact'),
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.orgContactTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Material(
            color: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: colors.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                if (hasWebsite)
                  _contactRow(
                    'organization-website',
                    AppIcons.link,
                    l.orgWebsiteLabel,
                    website.toString().replaceFirst(RegExp(r'^https?://'), ''),
                    website,
                  ),
                if (hasWebsite && hasEmail)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14),
                    child: Divider(),
                  ),
                if (hasEmail)
                  _contactRow(
                    'organization-email',
                    AppIcons.email,
                    l.orgEmailLabel,
                    email,
                    Uri(scheme: 'mailto', path: email),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactRow(
    String key,
    IconData icon,
    String label,
    String text,
    Uri uri,
  ) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      key: ValueKey(key),
      onTap: () => widget.onLink(uri),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 20, color: colors.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    text,
                    textDirection: TextDirection.ltr,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: colors.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(AppIcons.externalLink, size: 18, color: colors.primary),
          ],
        ),
      ),
    );
  }
}

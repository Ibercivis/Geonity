import '../theme/screen_insets.dart';
import '../theme/app_icons.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/category.dart';
import '../models/project.dart';
import '../models/project_country.dart';
import '../models/explore_projects.dart';
import '../services/explore_projects_service.dart';
import '../widgets/explore_project_card.dart';
import '../widgets/brand_wash.dart';

/// Embedded below the corporate header; catalog data stays in the host.
class ExploreProjectsPanel extends StatefulWidget {
  final ExploreCatalog? catalog;
  final List<Category> categories;
  final List<ProjectCountry> countries;
  final Set<int> contributedIds;
  final List<Project> participation;
  final bool loading;
  final bool error;
  final Future<void> Function() onRefresh;
  final Future<void> Function(Project) onOpen;
  final Future<bool?> Function(Project) onFavorite;
  final VoidCallback onOrganizations;
  final ExploreProjectsService? service;
  final int? initialTopicId;
  const ExploreProjectsPanel({
    super.key,
    this.catalog,
    this.categories = const [],
    this.countries = const [],
    this.contributedIds = const {},
    this.participation = const [],
    this.loading = false,
    this.error = false,
    required this.onRefresh,
    required this.onOpen,
    required this.onFavorite,
    required this.onOrganizations,
    this.service,
    this.initialTopicId,
  });
  @override
  State<ExploreProjectsPanel> createState() => _ExploreProjectsPanelState();
}

class _ExploreHeading extends StatelessWidget {
  final VoidCallback onOrganizations;
  const _ExploreHeading({required this.onOrganizations});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final l10n = AppLocalizations.of(context)!;
      final title = Text(
        l10n.exploreTitle,
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(fontSize: 22),
      );
      final organizations = TextButton.icon(
        key: const ValueKey('explore-organizations'),
        onPressed: onOrganizations,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 7),
          textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          minimumSize: const Size(48, 48),
        ),
        icon: const Icon(AppIcons.organizations, size: 16),
        label: Text(l10n.navOrganizations),
      );
      if (constraints.maxWidth >= 340 &&
          MediaQuery.textScalerOf(context).scale(1) <= 1.3) {
        return Row(
          children: [
            Expanded(child: title),
            const SizedBox(width: 6),
            organizations,
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [title, organizations],
      );
    },
  );
}

class _DiscoverySelector extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const _DiscoverySelector({required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final tab in [false, true])
              Expanded(
                child: Semantics(
                  selected: tab == value,
                  child: TextButton(
                    key: ValueKey('explore-discovery-tab-$tab'),
                    onPressed: () => onChanged(tab),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      backgroundColor: tab == value
                          ? cs.surface
                          : Colors.transparent,
                      foregroundColor: tab == value
                          ? cs.primary
                          : cs.onSurfaceVariant,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 12,
                      ),
                      textStyle: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(
                            fontSize: 13,
                            fontWeight: tab == value
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                    ),
                    child: Text(
                      tab ? l10n.exploreNew : l10n.exploreRecommended,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ExploreProjectsPanelState extends State<ExploreProjectsPanel> {
  final _search = TextEditingController();
  final _scroll = ScrollController(keepScrollOffset: false);
  final _filterScroll = ScrollController();
  ExploreFilters _filters = ExploreFilters();
  ExploreCatalog? _catalog;
  List<ExploreProject>? _results;
  Timer? _debounce;
  bool _debouncing = false;
  bool _newProjects = false;
  bool _loadingMore = false;
  bool _pageError = false;
  int _visible = 12;
  int _generation = 0;
  final _favorites = <int, Project>{};
  final _pendingFavorites = <int>{};

  @override
  void initState() {
    super.initState();
    _catalog = widget.catalog;
    if (widget.initialTopicId case final int id when id > 0) {
      _filters.topics = {id};
    }
  }

  @override
  void didUpdateWidget(covariant ExploreProjectsPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.catalog, widget.catalog)) {
      _generation++;
      _catalog = widget.catalog;
      _results = null;
      _pageError = false;
      _loadingMore = false;
      _favorites.clear();
    }
    if (!identical(oldWidget.categories, widget.categories)) _results = null;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    _scroll.dispose();
    _filterScroll.dispose();
    super.dispose();
  }

  Map<int, String> get _categoryLabels => {
    for (final entry in _catalog?.projects ?? <ExploreProject>[])
      ...entry.categories,
    for (final category in widget.categories)
      if (category.name.trim().isNotEmpty) category.id: category.name,
  };

  List<ProjectCountry> get _countries {
    final available = {
      for (final country in widget.countries)
        if (country.code != 'global') country.code: country,
    };
    for (final entry in _catalog?.projects ?? <ExploreProject>[]) {
      for (final code in entry.project.countries) {
        if (code != 'global') {
          available.putIfAbsent(
            code,
            () => ProjectCountry.fromJson({'country': code}),
          );
        }
      }
    }
    return available.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }

  void _update(VoidCallback change) => setState(() {
    change();
    _results = null;
    _visible = 12;
    _pageError = false;
  });

  void _searchChanged(String value) {
    _debounce?.cancel();
    setState(() => _debouncing = true);
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _update(() {
        _filters.search = value;
        _debouncing = false;
      });
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _search.clear();
    _update(() {
      _filters.search = '';
      _debouncing = false;
    });
  }

  Future<void> _favorite(ExploreProject entry) async {
    final p = _favorites[entry.project.id] ?? entry.project;
    if (!_pendingFavorites.add(p.id)) return;
    setState(() {});
    try {
      final success = await widget.onFavorite(p);
      if (!mounted) return;
      if (success == true) {
        setState(
          () => _favorites[p.id] = p.copyWith(
            isLiked: !p.isLiked,
            totalLikes: (p.totalLikes + (p.isLiked ? -1 : 1)).clamp(0, 1 << 31),
          ),
        );
      } else if (success == false) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.exploreFavoriteError),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.exploreFavoriteError),
          ),
        );
      }
    } finally {
      _pendingFavorites.remove(p.id);
      if (mounted) setState(() {});
    }
  }

  Future<void> _more(int filteredLength) async {
    if (_visible < filteredLength) {
      setState(() => _visible += 12);
      return;
    }
    final next = _catalog?.next;
    if (next == null || _loadingMore) return;
    final generation = _generation;
    setState(() {
      _loadingMore = true;
      _pageError = false;
    });
    try {
      final page = await (widget.service ?? ExploreProjectsService()).nextPage(
        next,
      );
      if (!mounted || generation != _generation) return;
      if (page.next == next) throw const FormatException('Repeated next link');
      setState(() {
        _catalog = _catalog!.append(page);
        _results = null;
        _visible += 12;
      });
    } catch (_) {
      if (mounted && generation == _generation) {
        setState(() => _pageError = true);
      }
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _loadingMore = false);
      }
    }
  }

  String _statusLabel(AppLocalizations l10n, ExploreStatus value) =>
      switch (value) {
        ExploreStatus.active => l10n.exploreActive,
        ExploreStatus.finished => l10n.badgeFinished,
        ExploreStatus.all => l10n.exploreAll,
      };

  String _orderLabel(AppLocalizations l10n, ExploreOrder value) =>
      switch (value) {
        ExploreOrder.recommended =>
          _search.text.trim().isEmpty
              ? l10n.exploreRecommended
              : l10n.exploreRelevance,
        ExploreOrder.newest => l10n.exploreNewest,
        ExploreOrder.oldest => l10n.exploreOldest,
        ExploreOrder.observations => l10n.exploreMostObservations,
        ExploreOrder.name => l10n.exploreNameOrder,
        ExploreOrder.relevance => l10n.exploreRelevance,
      };

  void _options<T>(
    String title,
    List<T> values,
    T current,
    String Function(T) label,
    void Function(T) select,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const ScreenInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (final value in values)
                        ListTile(
                          title: Text(label(value)),
                          trailing: value == current
                              ? const Icon(AppIcons.check)
                              : null,
                          onTap: () {
                            _update(() => select(value));
                            Navigator.pop(sheetContext);
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _categoriesSheet() {
    final l10n = AppLocalizations.of(context)!;
    final labels = _categoryLabels.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final selected = {..._filters.topics};
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (_, change) => SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * .75,
            child: Padding(
              padding: const ScreenInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.filterByCategory,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView(
                      children: [
                        for (final category in labels)
                          CheckboxListTile(
                            title: Text(category.value),
                            value: selected.contains(category.key),
                            onChanged: (value) => change(() {
                              value == true
                                  ? selected.add(category.key)
                                  : selected.remove(category.key);
                            }),
                          ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => change(selected.clear),
                    child: Text(l10n.exploreClearFilters),
                  ),
                  FilledButton(
                    onPressed: () {
                      _update(() => _filters.topics = selected);
                      Navigator.pop(sheetContext);
                    },
                    child: Text(l10n.exploreApply),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _locationSheet() {
    final l10n = AppLocalizations.of(context)!;
    var location = _filters.location;
    var country = _filters.country;
    var includeGlobal = _filters.includeGlobal;
    final countries = _countries;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (_, change) => SafeArea(
          child: Padding(
            padding: ScreenInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.viewInsetsOf(sheetContext).bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.exploreWhere,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  for (final value in ExploreLocation.values)
                    ListTile(
                      title: Text(switch (value) {
                        ExploreLocation.anywhere => l10n.exploreAnywhere,
                        ExploreLocation.global => l10n.exploreGlobalProjects,
                        ExploreLocation.country => l10n.exploreSpecificCountry,
                      }),
                      trailing: value == location
                          ? const Icon(AppIcons.check)
                          : null,
                      onTap: () => change(() {
                        location = value;
                      }),
                    ),
                  if (location == ExploreLocation.country) ...[
                    DropdownButtonFormField<String>(
                      icon: const Icon(AppIcons.expand),
                      initialValue: countries.any((c) => c.code == country)
                          ? country
                          : null,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.profileCountry,
                      ),
                      items: [
                        for (final item in countries)
                          DropdownMenuItem(
                            value: item.code,
                            child: Text(
                              item.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) => change(() {
                        country = value;
                      }),
                    ),
                    CheckboxListTile(
                      title: Text(l10n.exploreIncludeGlobal),
                      value: includeGlobal,
                      onChanged: (value) => change(() {
                        includeGlobal = value ?? false;
                      }),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed:
                        location == ExploreLocation.country && country == null
                        ? null
                        : () {
                            _update(() {
                              _filters.location = location;
                              _filters.country = country;
                              _filters.includeGlobal = includeGlobal;
                            });
                            Navigator.pop(sheetContext);
                          },
                    child: Text(l10n.exploreApply),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _filtersView(AppLocalizations l10n, bool enabled) {
    final status = enabled ? _filters.status : ExploreStatus.all;
    final cs = Theme.of(context).colorScheme;
    Widget control({
      required String label,
      required IconData icon,
      required bool active,
      required VoidCallback? onPressed,
    }) => ActionChip(
      avatar: Icon(
        icon,
        size: 18,
        color: active ? cs.onPrimaryContainer : cs.onSurfaceVariant,
      ),
      label: Text(label),
      onPressed: onPressed,
      backgroundColor: active ? cs.primaryContainer : cs.surfaceContainerLow,
      side: BorderSide(
        color: active ? cs.primary.withValues(alpha: .24) : cs.outlineVariant,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
        color: active ? cs.onPrimaryContainer : cs.onSurface,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: SingleChildScrollView(
            controller: _filterScroll,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: 7, right: 12),
            child: Row(
              children: [
                control(
                  icon: AppIcons.categories,
                  active: _filters.topics.isNotEmpty,
                  label: l10n.exploreThemes,
                  onPressed: enabled ? _categoriesSheet : null,
                ),
                const SizedBox(width: 8),
                control(
                  icon: AppIcons.confirmed,
                  active: status != ExploreStatus.all,
                  label: '${l10n.exploreStatus}: ${_statusLabel(l10n, status)}',
                  onPressed: enabled
                      ? () => _options(
                          l10n.exploreStatus,
                          ExploreStatus.values,
                          _filters.status,
                          (value) => _statusLabel(l10n, value),
                          (value) => _filters.status = value,
                        )
                      : null,
                ),
                const SizedBox(width: 8),
                control(
                  icon: AppIcons.whereParticipate,
                  active: _filters.location != ExploreLocation.anywhere,
                  label: l10n.exploreWhere,
                  onPressed: enabled ? _locationSheet : null,
                ),
                const SizedBox(width: 8),
                control(
                  icon: AppIcons.sort,
                  active: _filters.order != ExploreOrder.recommended,
                  label: l10n.exploreSort,
                  onPressed: enabled
                      ? () => _options(
                          l10n.exploreSort,
                          ExploreOrder.values
                              .where(
                                (v) =>
                                    v != ExploreOrder.relevance ||
                                    _search.text.trim().isNotEmpty,
                              )
                              .toList(),
                          _filters.order,
                          (value) => _orderLabel(l10n, value),
                          (value) => _filters.order = value,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
        if (_filters.hasSelections)
          Wrap(
            spacing: 7,
            runSpacing: 4,
            children: [
              for (final id in _filters.topics)
                InputChip(
                  deleteIcon: const Icon(AppIcons.close, size: 18),
                  label: Text(_categoryLabels[id] ?? '$id'),
                  onDeleted: () => _update(() => _filters.topics.remove(id)),
                ),
              if (_filters.status != ExploreStatus.active)
                InputChip(
                  deleteIcon: const Icon(AppIcons.close, size: 18),
                  label: Text(_statusLabel(l10n, _filters.status)),
                  onDeleted: () =>
                      _update(() => _filters.status = ExploreStatus.active),
                ),
              if (_filters.location != ExploreLocation.anywhere)
                InputChip(
                  deleteIcon: const Icon(AppIcons.close, size: 18),
                  label: Text(
                    _filters.location == ExploreLocation.global
                        ? l10n.exploreGlobalProjects
                        : '${_countries.where((c) => c.code == _filters.country).firstOrNull?.name ?? _filters.country}${_filters.includeGlobal ? ' + ${l10n.badgeGlobal}' : ''}',
                  ),
                  onDeleted: () => _update(() {
                    _filters.location = ExploreLocation.anywhere;
                    _filters.includeGlobal = false;
                  }),
                ),
              if (_filters.order != ExploreOrder.recommended)
                InputChip(
                  deleteIcon: const Icon(AppIcons.close, size: 18),
                  label: Text(_orderLabel(l10n, _filters.order)),
                  onDeleted: () =>
                      _update(() => _filters.order = ExploreOrder.recommended),
                ),
              TextButton(
                onPressed: () => _update(() {
                  final query = _filters.search;
                  _filters = ExploreFilters()..search = query;
                }),
                child: Text(l10n.exploreClearFilters),
              ),
            ],
          ),
      ],
    );
  }

  Widget _card(
    ExploreProject entry,
    Map<int, String> categories, {
    bool visual = false,
    bool stretch = false,
  }) => ExploreProjectCard(
    entry: entry,
    favoriteOverride: _favorites[entry.project.id],
    category: entry.categoryLabel(categories),
    topics: {
      for (final id in entry.project.topics)
        if ((categories[id] ?? entry.categories[id]) case final String label)
          id: label,
    },
    visual: visual,
    stretch: stretch,
    participated: widget.contributedIds.contains(entry.project.id),
    busy: _pendingFavorites.contains(entry.project.id),
    onOpen: () => widget.onOpen(entry.project),
    onFavorite: () => _favorite(entry),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final catalog = _catalog;
    final categories = _categoryLabels;
    final complete = catalog?.complete ?? false;
    final results = catalog == null
        ? <ExploreProject>[]
        : (_results ??= _filters.apply(catalog, categories));
    final showDiscovery =
        complete && _search.text.trim().isEmpty && !_filters.hasSelections;
    var discovery = <ExploreProject>[];
    if (showDiscovery) {
      discovery = results.where((entry) => !entry.project.isFinished).toList();
      if (_newProjects) {
        discovery =
            discovery.where((entry) => entry.publishedAt != null).toList()
              ..sort((a, b) => b.publishedAt!.compareTo(a.publishedAt!));
      } else {
        discovery = exploreRecommended(
          discovery,
          contributedIds: widget.contributedIds,
          participation: [
            ...?_catalog?.projects.map((e) => e.project),
            ...widget.participation,
          ],
        );
      }
      discovery = discovery.take(2).toList();
    }
    Widget padded(Widget child) => Padding(
      padding: const ScreenInsets.symmetric(horizontal: 20),
      child: child,
    );
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: CustomScrollView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: BrandWash(
              child: padded(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 14),
                    _ExploreHeading(onOrganizations: widget.onOrganizations),
                    const SizedBox(height: 14),
                    Material(
                      elevation: 3,
                      shadowColor: Theme.of(
                        context,
                      ).colorScheme.shadow.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(16),
                      child: TextField(
                        controller: _search,
                        onChanged: _searchChanged,
                        enabled: complete,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => FocusScope.of(context).unfocus(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        key: const ValueKey('explore-search'),
                        decoration: InputDecoration(
                          hintText: l10n.exploreSearchCompact,
                          hintStyle: TextStyle(
                            fontSize: 16,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                          filled: true,
                          fillColor: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerLow,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 19,
                          ),
                          prefixIcon: Icon(
                            AppIcons.search,
                            size: 24,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              width: 1.4,
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: .35),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              width: 2,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          suffixIcon: _search.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: l10n.cancel,
                                  onPressed: _clearSearch,
                                  icon: const Icon(AppIcons.close),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _filtersView(l10n, complete),
                    if (_debouncing || widget.loading)
                      const LinearProgressIndicator(),
                    if (widget.error && catalog != null) ...[
                      Text(l10n.projectLoadError),
                      TextButton(
                        onPressed: widget.onRefresh,
                        child: Text(l10n.retry),
                      ),
                    ],
                    if (catalog != null && !complete)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          l10n.exploreIncompleteCatalog,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    if (showDiscovery) ...[
                      const SizedBox(height: 22),
                      Text(
                        l10n.exploreForDiscovery,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      _DiscoverySelector(
                        value: _newProjects,
                        onChanged: (value) =>
                            setState(() => _newProjects = value),
                      ),
                      const SizedBox(height: 14),
                      if (discovery.isEmpty)
                        Text(l10n.exploreNoDiscovery)
                      else if (discovery.length == 1)
                        _card(discovery.single, categories, visual: true)
                      else
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _card(
                                  discovery[0],
                                  categories,
                                  visual: true,
                                  stretch: true,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _card(
                                  discovery[1],
                                  categories,
                                  visual: true,
                                  stretch: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    const SizedBox(height: 26),
                    Text(
                      _search.text.trim().isEmpty
                          ? l10n.exploreAllProjects
                          : l10n.searchResults,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      l10n.exploreCatalogSubtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (catalog != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Text(
                          complete
                              ? l10n.exploreResultsCount(results.length)
                              : l10n.exploreLoadedCount(results.length),
                        ),
                      ),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),
          ),
          if (catalog == null)
            SliverToBoxAdapter(
              child: padded(
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: widget.loading
                      ? const Center(child: CircularProgressIndicator())
                      : Column(
                          children: [
                            Text(l10n.projectLoadError),
                            TextButton(
                              onPressed: widget.onRefresh,
                              child: Text(l10n.retry),
                            ),
                          ],
                        ),
                ),
              ),
            )
          else if (results.isEmpty)
            SliverToBoxAdapter(
              child: padded(
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    l10n.exploreNoResults,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const ScreenInsets.symmetric(horizontal: 20),
              sliver: SliverList.builder(
                itemCount: results.length < _visible
                    ? results.length
                    : _visible,
                itemBuilder: (_, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RepaintBoundary(
                    child: _card(results[index], categories),
                  ),
                ),
              ),
            ),
          if (catalog != null &&
              (_visible < results.length || catalog.next != null))
            SliverToBoxAdapter(
              child: padded(
                Column(
                  children: [
                    if (_pageError) Text(l10n.projectLoadError),
                    TextButton(
                      onPressed: _loadingMore
                          ? null
                          : () => _more(results.length),
                      child: Text(
                        _loadingMore
                            ? l10n.exploreLoading
                            : _pageError
                            ? l10n.retry
                            : l10n.spaceLoadMore,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

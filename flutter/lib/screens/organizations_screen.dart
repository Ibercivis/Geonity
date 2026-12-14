import '../theme/screen_insets.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/organization.dart';
import '../services/organization_service.dart';
import '../services/auth_service.dart';
import '../theme/app_icons.dart';
import '../theme/observation_surfaces.dart';
import '../utils/multilingual_utils.dart';
import '../widgets/organization_content.dart';
import 'organization_detail_screen.dart';
import 'create_organization_screen.dart';
import 'login_screen.dart';

class OrganizationsPage extends StatefulWidget {
  final bool embedded;
  final VoidCallback? onRequireLogin;
  final OrganizationService? organizationService;
  final Future<bool> Function()? isSignedIn;
  final ValueChanged<Organization>? onOpen;
  const OrganizationsPage({
    super.key,
    this.embedded = false,
    this.onRequireLogin,
    this.organizationService,
    this.isSignedIn,
    this.onOpen,
  });
  @override
  State<OrganizationsPage> createState() => _OrganizationsPageState();
}

class _OrganizationsPageState extends State<OrganizationsPage> {
  late final _service = widget.organizationService ?? OrganizationService();
  final _search = TextEditingController();
  List<Organization> _organizations = [];
  Set<int> _mine = {};
  Map<int, String> _types = {};
  int? _type;
  bool _onlyMine = false;
  bool _loading = true;
  bool _failed = false;
  bool _mineFailed = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (mounted)
      setState(() {
        _loading = true;
        _failed = false;
      });
    try {
      final signedIn =
          await (widget.isSignedIn?.call() ?? AuthService().isLoggedIn());
      var mineFailed = false;
      final results = await Future.wait([
        _service.getOrganizations(throwOnError: true),
        _service.getOrganizationTypes(),
        signedIn
            ? _service.getMyOrganizations(throwOnError: true).catchError((_) {
                mineFailed = true;
                return <Organization>[];
              })
            : Future.value(<Organization>[]),
      ]);
      if (!mounted) return;
      final public = results[0] as List<Organization>;
      final mine = results[2] as List<Organization>;
      setState(() {
        _organizations = {
          for (final org in [...public, ...mine]) org.id: org,
        }.values.toList();
        _mine = mine.map((org) => org.id).toSet();
        _types = {
          for (final row in results[1] as List<Map<String, dynamic>>)
            if (row['id'] is int)
              row['id'] as int: localizedText(row['type'] ?? row['name']),
        };
        if (!_types.containsKey(_type)) _type = null;
        if (_mine.isEmpty) _onlyMine = false;
        _mineFailed = mineFailed;
        _loading = false;
      });
    } catch (_) {
      if (mounted)
        setState(() {
          _loading = false;
          _failed = true;
        });
    }
  }

  Future<void> _create() async {
    final signedIn =
        await (widget.isSignedIn?.call() ?? AuthService().isLoggedIn());
    if (!mounted) return;
    if (!signedIn) {
      if (widget.onRequireLogin != null) {
        widget.onRequireLogin!();
        return;
      }
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateOrganizationScreen()),
    );
    if (mounted) _load();
  }

  void _open(Organization org) {
    if (widget.onOpen != null) {
      widget.onOpen!(org);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrganizationDetailScreen(organizationId: org.id),
      ),
    ).then((_) {
      if (mounted) _load();
    });
  }

  String _typeLabel(Organization org) => org.typeNames.isNotEmpty
      ? org.typeNames.join(' · ')
      : org.typeIds.map((id) => _types[id]).whereType<String>().join(' · ');

  Future<void> _showTypes() async {
    final l = AppLocalizations.of(context)!;
    final selected = await showModalBottomSheet<(int?,)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const ScreenInsets.fromLTRB(20, 0, 20, 12),
                child: Text(
                  l.organizationType,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (final entry in [
                        MapEntry<int?, String>(null, l.orgTypesAll),
                        ..._types.entries,
                      ])
                        ListTile(
                          selected: _type == entry.key,
                          title: Text(entry.value),
                          trailing: _type == entry.key
                              ? const Icon(AppIcons.confirmed)
                              : null,
                          onTap: () => Navigator.pop(context, (entry.key,)),
                        ),
                      if (_types.isEmpty)
                        ListTile(
                          leading: const Icon(AppIcons.refresh),
                          title: Text(l.orgTypesUnavailable),
                          onTap: () {
                            Navigator.pop(context);
                            _load();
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
    if (mounted && selected != null) setState(() => _type = selected.$1);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final query = _search.text.trim().toLowerCase();
    final filtered = _organizations
        .where(
          (org) =>
              (_type == null || org.typeIds.contains(_type)) &&
              '${org.name} ${_typeLabel(org)}'.toLowerCase().contains(query),
        )
        .toList();
    final visible = _onlyMine
        ? filtered.where((org) => _mine.contains(org.id)).toList()
        : filtered;
    return Scaffold(
      backgroundColor: ObservationSurfaces.background(context),
      appBar: widget.embedded ? null : AppBar(title: Text(l.navOrganizations)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const ScreenInsets.all(16),
          children: [
            Text(
              l.orgPageSubtitle,
              style: TextStyle(color: colors.onSurfaceVariant, height: 1.45),
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: _create,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.primary,
                  backgroundColor: colors.surface,
                  side: BorderSide(color: colors.primary),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                ),
                icon: const Icon(AppIcons.add, size: 18),
                label: Text(l.createOrganizationTitle),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: l.orgSearchHint,
                      prefixIcon: const Icon(AppIcons.search),
                      filled: true,
                      fillColor: colors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: colors.outlineVariant),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: colors.primary, width: 2),
                      ),
                      suffixIcon: query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l.cancel,
                              icon: const Icon(AppIcons.close),
                              onPressed: () => setState(_search.clear),
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.outlined(
                  key: const ValueKey('organization-type-filter'),
                  tooltip: l.organizationType,
                  onPressed: _loading ? null : _showTypes,
                  style: IconButton.styleFrom(
                    backgroundColor: colors.surface,
                    foregroundColor: _type == null
                        ? colors.onSurfaceVariant
                        : colors.primary,
                    side: BorderSide(
                      color: _type == null
                          ? colors.outlineVariant
                          : colors.primary,
                    ),
                    minimumSize: const Size(54, 54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: Badge(
                    isLabelVisible: _type != null,
                    backgroundColor: colors.primary,
                    label: const Text('1'),
                    child: const Icon(AppIcons.organizationFilters),
                  ),
                ),
              ],
            ),
            if (_type != null) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: InputChip(
                  key: const ValueKey('organization-active-type'),
                  avatar: Icon(
                    AppIcons.categories,
                    size: 18,
                    color: colors.primary,
                  ),
                  label: Text(_types[_type] ?? ''),
                  backgroundColor: colors.primaryContainer,
                  labelStyle: TextStyle(color: colors.onPrimaryContainer),
                  deleteButtonTooltipMessage: l.exploreClearFilters,
                  onDeleted: () => setState(() => _type = null),
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (_mine.isNotEmpty) ...[
              SegmentedButton<bool>(
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: colors.primary,
                  selectedForegroundColor: colors.onPrimary,
                  backgroundColor: colors.surfaceContainerHighest,
                  foregroundColor: colors.onSurfaceVariant,
                  side: BorderSide.none,
                ),
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text('${l.orgAllShort} (${_organizations.length})'),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text('${l.orgMineTitle} (${_mine.length})'),
                  ),
                ],
                selected: {_onlyMine},
                showSelectedIcon: false,
                onSelectionChanged: (value) =>
                    setState(() => _onlyMine = value.first),
              ),
              const SizedBox(height: 16),
            ],
            if (_mineFailed)
              TextButton.icon(
                onPressed: _load,
                icon: const Icon(AppIcons.refresh),
                label: Text('${l.orgMineTitle}: ${l.retry}'),
              ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_failed)
              Center(
                child: TextButton.icon(
                  onPressed: _load,
                  icon: const Icon(AppIcons.refresh),
                  label: Text(l.retry),
                ),
              )
            else if (visible.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l.orgNoResults, textAlign: TextAlign.center),
              )
            else
              for (final org in visible)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OrganizationDirectoryTile(
                    organization: org,
                    types: _typeLabel(org),
                    onTap: () => _open(org),
                  ),
                ),
            SizedBox(height: MediaQuery.paddingOf(context).bottom + 12),
          ],
        ),
      ),
    );
  }
}

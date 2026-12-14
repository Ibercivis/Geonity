import '../theme/screen_insets.dart';
import '../theme/app_icons.dart';
import '../services/screen_routes.dart';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/observation_service.dart';
import '../services/offline_service.dart';
import '../services/project_service.dart';
import '../services/project_links.dart';
import '../services/category_service.dart';
import '../models/category.dart';
import '../models/organization.dart';
import '../models/project_detail.dart';
import '../config/app_config.dart';
import '../utils/multilingual_utils.dart';
import '../widgets/project_detail_content.dart';
import '../widgets/splash/startup_content_ready.dart';
import 'map_screen.dart';
import 'create_project_screen.dart';
import 'create_project_organizations_screen.dart';
import 'organization_detail_screen.dart';
import 'login_screen.dart';

class ProjectDetailScreen extends StatefulWidget {
  final int projectId;
  final int originSection;
  final ProjectService? projectService;
  final CategoryService? categoryService;

  const ProjectDetailScreen({
    super.key,
    required this.projectId,
    this.originSection = 1,
    this.projectService,
    this.categoryService,
  });

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen>
    with RouteAware {
  int _presentation = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) screenRouteObserver.subscribe(this, route);
  }

  @override
  void didPopNext() => setState(() => _presentation++);

  late final _projectService = widget.projectService ?? ProjectService();
  late final _categoryService = widget.categoryService ?? CategoryService();
  final _observationService = ObservationService();
  final _offlineService = OfflineService();
  final _authService = AuthService();
  Map<String, dynamic>? _projectData;
  List<Category> _categories = [];
  bool _isLoading = true;
  bool _categoriesLoading = true;
  bool _isLiked = false;
  bool _isOffline = false;
  bool _isDownloadingOffline = false;
  bool _isDownloadingCsv = false;
  bool _signedIn = false;
  bool _cached = false;
  bool _liking = false;
  bool _accessPrompted = false;
  bool _checkingAccess = false;
  bool _deleting = false;

  ProjectDetail get _detail => ProjectDetail(
    id: widget.projectId,
    data: _projectData ?? {},
    authenticated: _signedIn,
    cached: _cached,
  );
  String get _offlineFlagsKey =>
      'project_detail_offline_flags_${widget.projectId}';

  @override
  void initState() {
    super.initState();
    ProjectLinks.registerDetail(this, widget.projectId);
    _loadCategories();
    _loadProjectDetail();
    _checkOfflineStatus();
  }

  @override
  void dispose() {
    screenRouteObserver.unsubscribe(this);
    ProjectLinks.unregisterDetail(this);
    super.dispose();
  }

  Future<void> _checkOfflineStatus() async {
    try {
      final offline = await _offlineService.isProjectOffline(widget.projectId);
      if (mounted) setState(() => _isOffline = offline);
      if (offline && _projectData != null && !_cached) {
        await _saveOfflineFlags();
      }
    } catch (error) {
      debugPrint('Offline status unavailable: $error');
    }
  }

  Future<void> _saveOfflineFlags() async {
    if (_cached || _projectData == null) return;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _offlineFlagsKey,
      jsonEncode({
        'ended': _detail.isFinished,
        'draft': _detail.isDraft,
        'is_private': _detail.isPrivate,
      }),
    );
  }

  Future<void> _downloadCsv() async {
    if (!_detail.canDownloadData || _isDownloadingCsv) return;
    setState(() => _isDownloadingCsv = true);
    try {
      final token = await _authService.getToken();
      final response = await http
          .get(
            Uri.parse(
              '${AppConfig.apiUrl}/project/${widget.projectId}/download_observations/',
            ),
            headers: {if (token != null) 'Authorization': 'Token $token'},
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final dir = await getTemporaryDirectory();
        final projectName =
            (_detail.name.isEmpty
                    ? 'project_${widget.projectId}'
                    : _detail.name)
                .replaceAll(RegExp(r'[^\w\s-]'), '')
                .replaceAll(RegExp(r'\s+'), '_');
        final now = DateTime.now();
        final date =
            '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        final file = File(
          '${dir.path}/${projectName}_${date}_observations.csv',
        );
        await file.writeAsBytes(response.bodyBytes);
        if (!mounted) return;
        final shareBox = context.findRenderObject() as RenderBox?;
        await Share.shareXFiles(
          [XFile(file.path)],
          text: AppLocalizations.of(context)!.projectObservationsShare,
          sharePositionOrigin: shareBox == null
              ? null
              : shareBox.localToGlobal(Offset.zero) & shareBox.size,
        );
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(
                  context,
                )!.downloadErrorCode(response.statusCode.toString()),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error downloading CSV: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.csvDownloadError),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDownloadingCsv = false);
    }
  }

  /// Downloads the project + field form to SQLite and Mapbox tile cache.
  Future<void> _makeOffline() async {
    if (_projectData == null ||
        !_detail.canDownloadOffline ||
        _isDownloadingOffline) {
      return;
    }

    setState(() => _isDownloadingOffline = true);

    try {
      // 1. Get field form id
      final fieldFormId = await _observationService.getFieldFormIdFromProject(
        widget.projectId,
      );
      if (fieldFormId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.noFieldFormError),
              backgroundColor: Colors.orange,
            ),
          );
        }
        if (mounted) setState(() => _isDownloadingOffline = false);
        return;
      }

      // 2. Get field form questions
      final fields = await _observationService.getFieldFormQuestions(
        fieldFormId,
      );

      // 3. Compute ~50km² bounding box around user's current position
      double minLat, maxLat, minLng, maxLng;
      try {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low,
        ).timeout(const Duration(seconds: 10));
        // ±0.032° ≈ ±3.5km → ~7km × 7km ≈ 49km²
        const delta = 0.032;
        minLat = pos.latitude - delta;
        maxLat = pos.latitude + delta;
        minLng = pos.longitude - delta;
        maxLng = pos.longitude + delta;
      } catch (_) {
        // Fallback: centre of Spain
        minLat = 40.38;
        maxLat = 40.44;
        minLng = -3.73;
        maxLng = -3.67;
      }

      // 4. Save project data to SQLite
      final name = localizedText(_projectData!['name']);
      final description = localizedText(_projectData!['description']);
      final coverData = _projectData!['cover'];
      String? coverUrl;
      if (coverData is List && coverData.isNotEmpty) {
        coverUrl = _getImageUrl(coverData[0]['image']);
      }

      await _offlineService.saveProjectOffline(
        projectId: widget.projectId,
        name: name,
        description: description,
        coverUrl: coverUrl,
        fieldFormId: fieldFormId,
        fields: fields,
        postObservationMessage:
            localizedText(_projectData!['post_observation_message']).isNotEmpty
            ? localizedText(_projectData!['post_observation_message'])
            : null,
      );
      // Older SQLite rows have no state flags. Preserve known flags for this
      // detail without changing the shared offline schema or storing credentials.
      await _saveOfflineFlags();

      // 5. Download Mapbox tiles (best-effort, shows progress)
      await _offlineService.downloadMapTiles(
        minLat: minLat,
        minLng: minLng,
        maxLat: maxLat,
        maxLng: maxLng,
      );

      if (!mounted) return;
      setState(() {
        _isOffline = true;
        _isDownloadingOffline = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.projectAvailableOffline,
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error making project offline: $e');
      if (!mounted) return;
      setState(() => _isDownloadingOffline = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.offlineDownloadError(e.toString()),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _removeOffline() async {
    await _offlineService.removeProjectOffline(widget.projectId);
    await _offlineService.removeMapTiles(widget.projectId);
    await (await SharedPreferences.getInstance()).remove(_offlineFlagsKey);
    if (mounted) setState(() => _isOffline = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.offlineDataDeleted),
        ),
      );
    }
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _categoryService.getCategories();
      if (mounted) setState(() => _categories = categories);
    } finally {
      if (mounted) setState(() => _categoriesLoading = false);
    }
  }

  Future<void> _loadProjectDetail() async {
    final signedIn = await _authService.isLoggedIn();
    final data = await _projectService.getProjectDetail(widget.projectId);
    if (data != null) {
      if (mounted) {
        setState(() {
          _projectData = data;
          _signedIn = signedIn;
          _cached = false;
          _isLiked = data['is_liked_by_user'] ?? false;
          _isLoading = false;
        });
        if (_isOffline) await _saveOfflineFlags();
        if (_detail.isPrivate && !_detail.canAccess && !_accessPrompted) {
          _accessPrompted = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _requestAccess();
          });
        }
      }
      return;
    }
    // API returned null (offline or server error) — fall back to SQLite cache
    final row = await _offlineService.getOfflineProject(widget.projectId);
    final preferences = await SharedPreferences.getInstance();
    Map<String, dynamic> flags = {};
    try {
      final savedFlags = jsonDecode(
        preferences.getString(_offlineFlagsKey) ?? '{}',
      );
      if (savedFlags is Map<String, dynamic>) flags = savedFlags;
    } catch (_) {
      /* Legacy cached projects have unknown status. */
    }
    if (mounted) {
      setState(() {
        _signedIn = signedIn;
        _cached = row != null;
        if (row != null) {
          final coverUrl = row['cover_url'] as String?;
          _projectData = {
            ...flags,
            'name': row['name'],
            'description': row['description'],
            'cover': (coverUrl != null && coverUrl.isNotEmpty)
                ? [
                    {'image': coverUrl},
                  ]
                : null,
            'is_liked_by_user': false,
            'organizations': [],
            'is_creator': false,
            'is_admin': false,
          };
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleLike() async {
    if (_cached || _liking) return;
    if (!_signedIn) {
      await _signIn();
      return;
    }
    setState(() => _liking = true);
    final success = await _projectService.toggleLike(widget.projectId);
    if (!mounted) return;
    setState(() => _liking = false);
    if (success) {
      setState(() {
        _isLiked = !_isLiked;
        if (_projectData != null) {
          final currentLikes = _projectData!['total_likes'] ?? 0;
          _projectData!['total_likes'] = _isLiked
              ? currentLikes + 1
              : (currentLikes > 0 ? currentLikes - 1 : 0);
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.exploreFavoriteError),
        ),
      );
    }
  }

  String _getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return '';
    if (imagePath.startsWith('http')) return imagePath;
    final cleanPath = imagePath.startsWith('/') ? imagePath : '/$imagePath';
    return '${AppConfig.baseUrl}$cleanPath';
  }

  List<Category> _getTopics() {
    if (_projectData == null || _categories.isEmpty) return [];
    final topicIds = _projectData!['topic'] as List?;
    if (topicIds == null) return [];

    // Map topic IDs to category names
    final topicNames = <Category>[];
    for (var id in topicIds) {
      final topicId = id is Map ? id['id'] : id;
      final category = _categories.firstWhere(
        (cat) => cat.id == topicId,
        orElse: () => Category(id: 0, name: '', icon: ''),
      );
      if (category.id != 0) {
        topicNames.add(category);
      }
    }
    return topicNames;
  }

  Future<void> _signIn() async {
    await ProjectLinks.remember(widget.projectId);
    if (!mounted) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
    if (mounted) await _loadProjectDetail();
  }

  Future<bool> _requestAccess() async {
    if (_detail.canAccess) return true;
    if (_checkingAccess) return false;
    final l10n = AppLocalizations.of(context)!;
    if (!_signedIn) {
      final signIn = await showDialog<bool>(
        context: context,
        builder: (context) => StartupContentReady(
          ready: true,
          child: AlertDialog(
            title: Text(l10n.privateProject),
            content: Text(l10n.spaceLoginDescription),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.loginTitle),
              ),
            ],
          ),
        ),
      );
      if (signIn == true && mounted) await _signIn();
      return false;
    }
    final controller = TextEditingController();
    var hidden = true;
    final password = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => StartupContentReady(
        ready: true,
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(l10n.privateProject),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.projectPrivateAccessDescription),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  obscureText: hidden,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: l10n.loginPasswordLabel,
                    suffixIcon: IconButton(
                      tooltip: l10n.loginPasswordLabel,
                      onPressed: () => setDialogState(() => hidden = !hidden),
                      icon: Icon(
                        hidden
                            ? AppIcons.passwordVisible
                            : AppIcons.passwordHidden,
                      ),
                    ),
                  ),
                  onSubmitted: (value) => Navigator.pop(context, value),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, controller.text),
                child: Text(l10n.accept),
              ),
            ],
          ),
        ),
      ),
    );
    // The dialog's reverse transition may still reference its TextField.
    Future<void>.delayed(const Duration(milliseconds: 300), controller.dispose);
    if (password == null || !mounted) return false;
    setState(() => _checkingAccess = true);
    final valid = await _projectService.validatePassword(
      widget.projectId,
      password,
    );
    if (!mounted) return false;
    setState(() => _checkingAccess = false);
    if (!valid) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.projectPasswordWrong)));
      return false;
    }
    // Membership is granted by the existing server endpoint, not by a link flag.
    await _loadProjectDetail();
    return mounted && _detail.canAccess;
  }

  Future<void> _openMap() async {
    if (_checkingAccess || _deleting) return;
    if (!_detail.statusKnown) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.projectCachedDescription),
        ),
      );
      await _loadProjectDetail();
      return;
    }
    if (!_detail.canAccess && !await _requestAccess()) return;
    if (!mounted || !_detail.canAccess) return;
    final project = _detail;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MapScreen(
          projectId: widget.projectId,
          projectName: project.name,
          postObservationMessage:
              localizedText(_projectData?['post_observation_message']).isEmpty
              ? null
              : localizedText(_projectData?['post_observation_message']),
          showPostMessage: project.data['show_post_message'] as bool? ?? true,
          isPrivate: project.isPrivate,
          isMember: project.canAccess,
          isFinished: project.isFinished || project.isDraft,
        ),
      ),
    );
    if (mounted && !_cached) await _loadProjectDetail();
  }

  Future<void> _shareProject() async {
    final box = context.findRenderObject() as RenderBox?;
    await Share.share(
      '${_detail.name}\n${ProjectLinks.shareUrl(widget.projectId)}',
      subject: _detail.name,
      sharePositionOrigin: box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size,
    );
  }

  Future<void> _editProject() async {
    if (!_detail.canManage) return;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateProjectScreen(projectId: widget.projectId),
      ),
    );
    if (result == true && mounted) await _loadProjectDetail();
  }

  Future<void> _inviteAdministrators() async {
    if (!_detail.canManage) return;
    final creator = _projectData?['creator'];
    final admins = _projectData?['administrators'];
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateProjectOrganizationsScreen(
          projectId: widget.projectId,
          creator: creator is Map
              ? Map<String, dynamic>.from(creator)
              : creator is int
              ? {'id': creator}
              : null,
          administrators: admins is List
              ? admins
                    .map(
                      (admin) => admin is Map
                          ? Map<String, dynamic>.from(admin)
                          : <String, dynamic>{'id': admin},
                    )
                    .toList()
              : null,
        ),
      ),
    );
    if (result == true && mounted) await _loadProjectDetail();
  }

  Future<void> _confirmDelete() async {
    if (!_detail.canDelete || _deleting) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.projectDeleteNamed(_detail.name)),
        content: Text(l10n.projectDeleteConsequences),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || !_detail.canDelete) return;
    setState(() => _deleting = true);
    final success = await _projectService.deleteProject(widget.projectId);
    if (!mounted) return;
    setState(() => _deleting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? l10n.projectDeleted : l10n.projectDeleteError),
      ),
    );
    if (success) {
      // Do not leave an offline copy of a project explicitly deleted here.
      await _offlineService.removeProjectOffline(widget.projectId);
      await (await SharedPreferences.getInstance()).remove(_offlineFlagsKey);
      if (mounted) Navigator.pop(context, true);
    }
  }

  Future<void> _toggleOffline() async {
    if (!_isOffline) {
      await _makeOffline();
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.projectOfflineDeleteTitle),
        content: Text(l10n.projectOfflineDeleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (remove == true) await _removeOffline();
  }

  bool get _hasOptions =>
      _detail.canManage ||
      _detail.canDownloadData ||
      _detail.canDownloadOffline ||
      _isOffline;

  Future<void> _showOptions() async {
    final l10n = AppLocalizations.of(context)!;
    final action = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .85,
          ),
          child: SingleChildScrollView(
            padding: const ScreenInsets.fromLTRB(8, 8, 8, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text(
                    l10n.projectOptions,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: IconButton(
                    tooltip: l10n.close,
                    icon: const Icon(AppIcons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                if (_detail.canManage) ...[
                  _option(
                    context,
                    'edit',
                    AppIcons.edit,
                    l10n.projectEditAction,
                  ),
                  _option(
                    context,
                    'invite',
                    AppIcons.inviteUsers,
                    l10n.projectInviteAction,
                  ),
                ],
                if (_detail.canDownloadData)
                  _option(
                    context,
                    'data',
                    AppIcons.download,
                    l10n.projectDataDownload,
                    busy: _isDownloadingCsv,
                  ),
                if (_isOffline || _detail.canDownloadOffline)
                  _option(
                    context,
                    'offline',
                    AppIcons.projectOfflineDownload,
                    _isOffline
                        ? l10n.removeOfflineTooltip
                        : l10n.projectOfflineDownload,
                    busy: _isDownloadingOffline,
                  ),
                if (_detail.canDelete) ...[
                  const Divider(height: 24, indent: 16, endIndent: 16),
                  _option(
                    context,
                    'delete',
                    AppIcons.delete,
                    l10n.projectDeleteAction,
                    destructive: true,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'edit':
        await _editProject();
      case 'invite':
        await _inviteAdministrators();
      case 'data':
        await _downloadCsv();
      case 'offline':
        await _toggleOffline();
      case 'delete':
        await _confirmDelete();
    }
  }

  Widget _option(
    BuildContext context,
    String value,
    IconData icon,
    String label, {
    bool busy = false,
    bool destructive = false,
  }) => ListTile(
    leading: busy
        ? const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(icon),
    title: Text(label),
    enabled: !busy,
    textColor: destructive ? Theme.of(context).colorScheme.error : null,
    iconColor: destructive ? Theme.of(context).colorScheme.error : null,
    onTap: busy ? null : () => Navigator.pop(context, value),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final organizationData = _projectData?['organizations'];
    final organizations = organizationData is List
        ? organizationData
              .whereType<Map>()
              .map(
                (org) => Organization.fromJson(Map<String, dynamic>.from(org)),
              )
              .where((org) => org.id > 0 && org.name.trim().isNotEmpty)
              .toList()
        : <Organization>[];
    return StartupContentReady(
      ready: !_isLoading && !_categoriesLoading,
      imageUrls: [_detail.coverUrl],
      child: Scaffold(
        body: Column(
          children: [
            if (_isDownloadingOffline ||
                _isDownloadingCsv ||
                _deleting ||
                _checkingAccess)
              const LinearProgressIndicator(minHeight: 3),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _projectData == null
                  ? Center(
                      child: Padding(
                        padding: const ScreenInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(l10n.projectLoadError),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _loadProjectDetail,
                              child: Text(l10n.retry),
                            ),
                            TextButton(
                              onPressed: () => Navigator.maybePop(context),
                              child: Text(
                                MaterialLocalizations.of(
                                  context,
                                ).backButtonTooltip,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : AbsorbPointer(
                      absorbing: _deleting,
                      child: ProjectDetailContent(
                        key: ValueKey(
                          'detail-${widget.projectId}-$_presentation',
                        ),
                        project: _detail,
                        categories: _getTopics(),
                        organizations: organizations,
                        liked: _isLiked,
                        liking: _liking,
                        onBack: () => Navigator.maybePop(context),
                        onShare: _shareProject,
                        onOptions: _hasOptions ? _showOptions : null,
                        onLike: _toggleLike,
                        onMap: _openMap,
                        onOrganization: (organization) => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OrganizationDetailScreen(
                              organizationId: organization.id,
                            ),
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
}

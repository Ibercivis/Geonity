import '../theme/screen_insets.dart';
import '../theme/app_icons.dart';
import '../services/screen_routes.dart';
import 'dart:async';
import '../services/welcome_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/category.dart';
import '../models/project.dart';
import '../models/project_country.dart';
import '../models/invitation.dart';
import '../services/project_service.dart';
import '../services/auth_service.dart';
import '../services/personal_activity_service.dart';
import 'personal_activity_screen.dart';
import 'personal_management_screen.dart';
import 'explore_projects_screen.dart';
import '../models/explore_projects.dart';
import 'login_screen.dart';
import '../services/category_service.dart';
import '../services/organization_service.dart';
import '../services/invitation_service.dart';
import '../services/connection_helper.dart';
import '../services/offline_service.dart';
import '../services/changelog_service.dart';
import 'changelog_screen.dart';
import '../utils/multilingual_utils.dart';
import '../widgets/home_projects.dart';
import '../widgets/splash/startup_content_ready.dart';
import '../models/home_projects.dart';
import '../services/home_projects_service.dart';
import '../services/observation_service.dart';
import '../widgets/connection_error_screen.dart';
import '../widgets/brand_header.dart';
import '../widgets/mobile_navigation.dart';
import 'project_detail_screen.dart';
import 'organizations_screen.dart';
import 'map_screen.dart';
import 'create_project_screen.dart';
import 'profile_screen.dart';
import 'topic_explore_screen.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  final int initialSection;
  final bool openInvitations;
  const HomeScreen({
    super.key,
    this.initialSection = 0,
    this.openInvitations = false,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _selectedIndex;
  final GlobalKey<_HomePageState> _homePageKey = GlobalKey<_HomePageState>();

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialSection.clamp(0, 2);
  }

  void _onItemTapped(int index) {
    FocusScope.of(context).unfocus();
    setState(() {
      _selectedIndex = index;
      _homePageKey.currentState?.resetPresentation();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HomePage(
        key: _homePageKey,
        section: _selectedIndex,
        openInvitations: widget.openInvitations,
        onNavigate: _onItemTapped,
      ),
      bottomNavigationBar: MobileNavigationBar(
        selectedIndex: _selectedIndex,
        onSelected: _onItemTapped,
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final int section;
  final bool openInvitations;
  final ValueChanged<int>? onNavigate;
  const HomePage({
    super.key,
    this.section = 0,
    this.onNavigate,
    this.openInvitations = false,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with WidgetsBindingObserver, RouteAware {
  int _presentation = 0;
  final _homeScroll = ScrollController(keepScrollOffset: false);

  void resetPresentation() {
    if (_homeScroll.hasClients) _homeScroll.jumpTo(0);
    if (mounted) {
      setState(() {
        _presentation++;
        _spaceManagement = false;
      });
    }
    _ensureActivity();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) screenRouteObserver.subscribe(this, route);
  }

  @override
  void didPopNext() => resetPresentation();

  final _projectService = ProjectService();
  final _categoryService = CategoryService();
  final _organizationService = OrganizationService();
  final _invitationService = InvitationService();
  final _offlineService = OfflineService();

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _spaceManagement = false;
  bool _invitationsOpenedFromProject = false;
  ExploreCatalog? _exploreCatalog;
  bool _signedIn = false;
  bool _loadingData = false;
  late final _activity = PersonalActivityService(
    knownProjects: () => [
      ..._allProjects,
      ..._managedProjects,
      ..._draftProjects,
    ],
  );

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.section == 2 && oldWidget.section != 2) _ensureActivity();
  }

  void _ensureActivity() {
    if (widget.section == 2 && _signedIn && !_spaceManagement) {
      _activity.ensureLoaded();
    }
  }

  void _openLogin() => Navigator.of(
    context,
  ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));

  void _openProfile() {
    if (!_signedIn) {
      _openLogin();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  Future<void> _createProject() async {
    if (!_signedIn) {
      _openLogin();
      return;
    }
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateProjectScreen()),
    );
    if (result == true && mounted) {
      _activity.invalidate();
      _loadData();
    }
  }

  List<HomeParticipation> _homeParticipation = [];
  HomeCatalog _homeCatalog = const HomeCatalog();
  bool _homeParticipationError = false;
  bool _homeHistoryKnown = false;
  bool _homeHasHistory = false;
  final _welcomePreferences = WelcomePreferences();
  HomeGuidePreference? _homeGuide;
  int _guideRequest = 0;

  Future<void> _loadHomeGuide() async {
    final request = ++_guideRequest;
    try {
      final preference = await _welcomePreferences.loadHomeGuide();
      if (mounted && request == _guideRequest) {
        setState(() => _homeGuide = preference);
      }
    } catch (_) {
      // An optional guide must not block Home when local storage is unavailable.
    }
  }

  Future<void> _hideHomeGuide() async {
    final preference = _homeGuide;
    if (preference == null) return;
    ++_guideRequest;
    setState(() => _homeGuide = HomeGuidePreference(preference.scope, true));
    if (_homeScroll.hasClients) _homeScroll.jumpTo(0);
    try {
      await _welcomePreferences.hideHomeGuide(preference.scope);
    } catch (_) {
      if (!mounted) return;
      final l = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.homeGuideSaveError),
          action: SnackBarAction(
            label: l.retry,
            onPressed: () async {
              try {
                await _welcomePreferences.hideHomeGuide(preference.scope);
              } catch (_) {
                if (mounted) setState(() => _homeGuide = preference);
              }
            },
          ),
        ),
      );
    }
  }

  int? _startingHomeProject;

  Future<List<HomeParticipation>> _loadHomeParticipation() async {
    _homeParticipationError = false;
    _homeHasHistory = false;
    try {
      final service = HomeProjectsService();
      final entries = await service.getParticipation();
      if (_signedIn) {
        _homeHasHistory = await service.hasPersonalHistory(entries);
      }
      return entries;
    } catch (error) {
      debugPrint('Home participation unavailable: $error');
      _homeParticipationError = true;
      return [];
    }
  }

  List<Project> _allProjects = [];
  List<Project> _myProjects = [];
  List<Project> _managedProjects = [];
  List<Project> _draftProjects = [];
  List<Category> _categories = [];
  List<ProjectCountry> _countries = [];
  List<Invitation> _pendingInvitations = [];

  bool _isLoading = true;
  bool _hasConnectionError = false;
  bool _hasInternet = true;
  bool _isOfflineMode = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadData();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkChangelog());
    // Fix 3: reload whenever connectivity is restored, not only when there was
    // an explicit error. This covers the case where the app spent time in the
    // background and Android dropped the connection / the token expired.
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      final isOnline = !results.contains(ConnectivityResult.none);
      if (isOnline) {
        _loadData();
      }
    });
  }

  @override
  void dispose() {
    _homeScroll.dispose();
    screenRouteObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    _connectivitySub?.cancel();
    _activity.dispose();
    super.dispose();
  }

  Future<void> _checkChangelog() async {
    final isNew = await ChangelogService.checkAndMarkSeen();
    if (isNew && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const StartupContentReady(ready: true, child: ChangelogScreen()),
        ),
      );
    }
  }

  // Fix 2: reload data whenever the app returns to the foreground so stale
  // data (or an expired token) is detected immediately on resume.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    if (_loadingData || !mounted) return;
    _loadingData = true;
    try {
      await _fetchData();
    } catch (error) {
      debugPrint('Home data unavailable: $error');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasConnectionError = true;
        });
      }
    } finally {
      _loadingData = false;
    }
  }

  Future<void> _fetchData() async {
    final signedIn = await AuthService().isLoggedIn();
    if (!mounted) return;
    _signedIn = signedIn;
    _homeHistoryKnown = !signedIn;
    _homeHasHistory = false;
    _homeGuide = null;
    unawaited(_loadHomeGuide());
    _ensureActivity();
    setState(() {
      _isLoading = true;
      _hasConnectionError = false;
      _isOfflineMode = false;
    });

    final connectionStatus = await ConnectionHelper.checkConnection();
    if (!mounted) return;

    if (connectionStatus != ConnectionStatus.connected) {
      final offlineIds = await _offlineService.getOfflineProjectIds();
      final offlineProjects = <Project>[];
      for (final id in offlineIds) {
        final row = await _offlineService.getOfflineProject(id);
        if (row != null) {
          final coverUrl = row['cover_url'] as String?;
          offlineProjects.add(
            Project(
              id: id,
              name: localizedText(row['name']),
              description: localizedText(row['description']),
              coverImage: (coverUrl != null && coverUrl.isNotEmpty)
                  ? coverUrl
                  : null,
            ),
          );
        }
      }
      if (!mounted) return;
      if (offlineProjects.isNotEmpty) {
        setState(() {
          _myProjects = offlineProjects;
          _isLoading = false;
          _isOfflineMode = true;
        });
      } else {
        setState(() {
          _isLoading = false;
          _hasConnectionError = true;
          _hasInternet = connectionStatus != ConnectionStatus.noInternet;
        });
      }
      return;
    }

    try {
      final results = await Future.wait([
        HomeProjectsService().getCatalog(
          onResponse: (data) {
            try {
              _exploreCatalog = data == null
                  ? null
                  : ExploreCatalog.fromJson(data);
            } catch (error) {
              // Explore metadata must not prevent the existing Home from loading.
              debugPrint('Explore catalog unavailable: $error');
              _exploreCatalog = null;
            }
          },
        ),
        _categoryService.getCategories(),
        _invitationService.getPendingInvitations(),
        _projectService.getDraftProjects(),
        _projectService.getMyAdminProjects(),
        _loadHomeParticipation(),
        _organizationService.getPendingOrganizationInvitations().catchError(
          (_) => <Invitation>[],
        ),
        _projectService.getCountries().catchError((_) => <ProjectCountry>[]),
        _offlineService.getOfflineProjectIds(),
      ]);

      final orgInvitations = results[6] as List<Invitation>;
      final countries = results[7] as List<ProjectCountry>;
      final offlineIds = results[8] as List<int>;

      final offlineProjects = <Project>[];
      for (final id in offlineIds) {
        final row = await _offlineService.getOfflineProject(id);
        if (row == null) continue;
        final cover = row['cover_url'] as String?;
        offlineProjects.add(
          Project(
            id: id,
            name: localizedText(row['name']),
            description: localizedText(row['description']),
            coverImage: cover?.isNotEmpty == true ? cover : null,
          ),
        );
      }

      if (!mounted) return;
      setState(() {
        _homeCatalog = results[0] as HomeCatalog;
        _allProjects = _homeCatalog.projects;
        _myProjects = offlineProjects;
        _categories = results[1] as List<Category>;
        _pendingInvitations = [
          ...results[2] as List<Invitation>,
          ...orgInvitations,
        ];
        _draftProjects = results[3] as List<Project>;
        _managedProjects = results[4] as List<Project>;
        _homeParticipation = results[5] as List<HomeParticipation>;
        _homeHistoryKnown = !_signedIn || !_homeParticipationError;
        _countries = countries;
        _isLoading = false;
        _hasConnectionError = false;
      });
      if (widget.openInvitations &&
          _signedIn &&
          !_invitationsOpenedFromProject) {
        _invitationsOpenedFromProject = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _showInvitationsDialog();
        });
      }
    } catch (e) {
      debugPrint('Error loading data: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasConnectionError = true;
        _hasInternet = true;
      });
    }
  }

  final Set<int> _pendingLikes = {};

  Future<bool> _handleToggleLike(int projectId) async {
    if (!_signedIn) {
      _openLogin();
      return false;
    }
    if (!_pendingLikes.add(projectId)) return false;
    try {
      final success = await _projectService.toggleLike(projectId);
      if (!success || !mounted) return false;
      _activity.invalidate();
      List<Project> update(List<Project> projects) => projects
          .map(
            (project) => project.id != projectId
                ? project
                : project.copyWith(
                    isLiked: !project.isLiked,
                    totalLikes:
                        (project.totalLikes + (project.isLiked ? -1 : 1)).clamp(
                          0,
                          1 << 31,
                        ),
                  ),
          )
          .toList();
      setState(() {
        _allProjects = update(_allProjects);
        _myProjects = update(_myProjects);
        _managedProjects = update(_managedProjects);
        _draftProjects = update(_draftProjects);
      });
      return true;
    } finally {
      _pendingLikes.remove(projectId);
    }
  }

  void _showInvitationsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(AppIcons.notifications, color: Colors.blue),
            const SizedBox(width: 8),
            Text(
              AppLocalizations.of(
                context,
              )!.invitationsCount(_pendingInvitations.length),
            ),
          ],
        ),
        content: _pendingInvitations.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      AppIcons.notifications,
                      size: 64,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppLocalizations.of(context)!.invitationsEmpty,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _pendingInvitations.length,
                  itemBuilder: (context, index) {
                    final invitation = _pendingInvitations[index];
                    final typeText = invitation.isProjectInvitation
                        ? AppLocalizations.of(context)!.invitationToProject
                        : AppLocalizations.of(
                            context,
                          )!.invitationToOrganization;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                  height: 1.4,
                                ),
                                children: [
                                  TextSpan(
                                    text: invitation.invitedBy,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        ' te ha invitado a ser administrador del $typeText ',
                                  ),
                                  TextSpan(
                                    text: invitation.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () async {
                                    final success =
                                        invitation.isOrganizationInvitation
                                        ? await _organizationService
                                              .rejectOrganizationInvitation(
                                                invitation.id,
                                              )
                                        : await _invitationService
                                              .rejectInvitation(invitation.id);
                                    if (success) {
                                      setState(
                                        () => _pendingInvitations.removeWhere(
                                          (i) => i.id == invitation.id,
                                        ),
                                      );
                                      if (_pendingInvitations.isEmpty &&
                                          context.mounted) {
                                        Navigator.pop(context);
                                      }
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.invitationRejected,
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  child: Text(
                                    AppLocalizations.of(context)!.reject,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () async {
                                    final success =
                                        invitation.isOrganizationInvitation
                                        ? await _organizationService
                                              .acceptOrganizationInvitation(
                                                invitation.id,
                                              )
                                        : await _invitationService
                                              .acceptInvitation(invitation.id);
                                    if (success) {
                                      setState(
                                        () => _pendingInvitations.removeWhere(
                                          (i) => i.id == invitation.id,
                                        ),
                                      );
                                      if (_pendingInvitations.isEmpty &&
                                          context.mounted) {
                                        Navigator.pop(context);
                                      }
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              AppLocalizations.of(
                                                context,
                                              )!.invitationAccepted,
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: Text(
                                    AppLocalizations.of(context)!.accept,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final section = widget.section;
    final selection = HomeProjectSelection.from(
      catalog: _allProjects,
      participation: _signedIn ? _homeParticipation : [],
    );
    return StartupContentReady(
      ready: !_isLoading,
      imageUrls: _isOfflineMode
          ? _myProjects.take(4).map((project) => project.coverImage ?? '')
          : [
              ...selection.continuing
                  .take(2)
                  .map((entry) => entry.project.coverImage ?? ''),
              ...selection.discover.map((project) => project.coverImage ?? ''),
            ],
      child: Scaffold(
        body: Provider<ExploreTopicContext?>.value(
          value: ExploreTopicContext(
            catalog: _exploreCatalog,
            categories: _categories,
            countries: _countries,
          ),
          child: Column(
            children: [
              BrandHeader(
                actions: [
                  if (_signedIn)
                    IconButton(
                      tooltip: l10n.pendingInvitations,
                      onPressed: _showInvitationsDialog,
                      icon: Badge(
                        isLabelVisible: _pendingInvitations.isNotEmpty,
                        label: Text('${_pendingInvitations.length}'),
                        child: const Icon(AppIcons.notifications),
                      ),
                    ),
                  IconButton(
                    tooltip: l10n.navProfile,
                    icon: const Icon(AppIcons.profile),
                    onPressed: _openProfile,
                  ),
                ],
              ),
              if (_isOfflineMode)
                MaterialBanner(
                  content: Text(l10n.offlineProjectsShown),
                  leading: const Icon(AppIcons.offline),
                  actions: [
                    TextButton(onPressed: _loadData, child: Text(l10n.retry)),
                  ],
                ),
              if (section == 2) _spaceHeader(),
              Expanded(
                child: IndexedStack(
                  index: section == 0
                      ? 0
                      : section == 1
                      ? 1
                      : (_spaceManagement ? 4 : 3),
                  children: [
                    KeyedSubtree(
                      key: ValueKey('home-$_presentation'),
                      child: _projectContent(0),
                    ),
                    ExploreProjectsPanel(
                      key: ValueKey('explore-$_presentation'),
                      participation: _signedIn
                          ? _homeParticipation.map((e) => e.project).toList()
                          : const [],
                      catalog: _exploreCatalog,
                      categories: _categories,
                      countries: _countries,
                      contributedIds: _signedIn
                          ? _homeParticipation
                                .where((entry) => entry.observationCount > 0)
                                .map((entry) => entry.project.id)
                                .toSet()
                          : const {},
                      loading: _isLoading,
                      error: _hasConnectionError,
                      onRefresh: _loadData,
                      onOpen: _openDashboardProject,
                      onFavorite: (project) async {
                        if (!_signedIn) {
                          _openLogin();
                          return null;
                        }
                        return _handleToggleLike(project.id);
                      },
                      onOrganizations: _openExploreOrganizations,
                    ),
                    const SizedBox.shrink(),
                    if (_signedIn)
                      PersonalActivityPanel(
                        key: ValueKey(
                          'activity-$_presentation-$_spaceManagement',
                        ),
                        activity: _activity,
                        onExplore: () => widget.onNavigate?.call(1),
                      )
                    else
                      _loginGate(),
                    if (_signedIn)
                      PersonalManagementPanel(
                        key: ValueKey(
                          'management-$_presentation-$_spaceManagement',
                        ),
                        projects: _isOfflineMode
                            ? _myProjects
                            : _managedProjects,
                        drafts: _draftProjects,
                        loading: _isLoading,
                        hasError: _hasConnectionError,
                        rolesKnown: !_isOfflineMode,
                        onCreate: _createProject,
                        onRefresh: _loadData,
                        onOpen: _openDashboardProject,
                        onOpenDraft: _openPersonalDraft,
                      )
                    else
                      _loginGate(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _projectContent(int section) {
    if (_hasConnectionError) {
      return ConnectionErrorScreen(
        hasInternet: _hasInternet,
        onRetry: _loadData,
      );
    }
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    return RefreshIndicator(onRefresh: _loadData, child: _buildDashboard());
  }

  void _openExploreOrganizations() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context)!.navOrganizations),
          ),
          body: OrganizationsPage(embedded: true, onRequireLogin: _openLogin),
        ),
      ),
    );
  }

  Widget _spaceHeader() => PersonalSpaceHeader(
    management: _spaceManagement,
    onChanged: (value) {
      setState(() => _spaceManagement = value);
      _ensureActivity();
    },
  );

  Future<void> _openPersonalDraft(Project project) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateProjectScreen(projectId: project.id),
      ),
    );
    if (result == true && mounted) {
      _activity.invalidate();
      _loadData();
    }
  }

  Widget _loginGate() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: SingleChildScrollView(
        padding: const ScreenInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              AppIcons.user,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.spaceLoginTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(l10n.spaceLoginDescription, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(onPressed: _openLogin, child: Text(l10n.loginTitle)),
          ],
        ),
      ),
    );
  }

  String? _projectCategoryLabel(Project project) => _categories
      .where((category) => project.topics.contains(category.id))
      .firstOrNull
      ?.name;

  Future<void> _openDashboardProject(Project project) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProjectDetailScreen(
          projectId: project.id,
          originSection: widget.section,
        ),
      ),
    );
    if (result == true && mounted) _loadData();
  }

  Future<void> _startHomeObservation(Project project) async {
    if (_startingHomeProject != null) return;
    if (!_signedIn) {
      _openLogin();
      return;
    }
    setState(() => _startingHomeProject = project.id);
    try {
      // Refresh only the selected project's metadata before using the existing
      // map/form entry, so private access and finished state remain enforced.
      final current = await ObservationService().getProject(project.id);
      if (!mounted) return;
      if (current == null) throw StateError('Project unavailable');
      final l10n = AppLocalizations.of(context)!;
      if (current.isFinished ||
          current.isDraft ||
          current.fieldFormId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              current.isFinished ? l10n.badgeFinished : l10n.mapNoFieldForm,
            ),
          ),
        );
        return;
      }
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MapScreen(
            projectId: current.id,
            projectName: current.name,
            isPrivate: current.isPrivate,
            isMember: current.isMember,
            isFinished: current.isFinished,
            postObservationMessage: current.postObservationMessage,
            showPostMessage: current.showPostMessage,
            startWithObservation: true,
          ),
        ),
      );
      if (mounted) {
        _activity.invalidate();
        _loadData();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.projectLoadError),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _startingHomeProject = null);
    }
  }

  Widget _buildDashboard() {
    final selection = HomeProjectSelection.from(
      catalog: _allProjects,
      participation: _signedIn ? _homeParticipation : [],
    );
    final categories = {
      ..._homeCatalog.topicLabels,
      for (final category in _categories) category.id: category.name,
    };
    return HomeProjectsView(
      scrollController: _homeScroll,
      selection: selection,
      categories: categories,
      projectCategories: _homeCatalog.categoryLabels(categories),
      onOpen: _openDashboardProject,
      onAddObservation: _startHomeObservation,
      startingProjectId: _startingHomeProject,
      onExplore: () => widget.onNavigate?.call(1),
      onAllContinuing: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: AppBar(
              title: Text(AppLocalizations.of(context)!.homeContinueTitle),
            ),
            body: ListView.builder(
              padding: const ScreenInsets.all(20),
              itemCount: selection.continuing.length,
              itemBuilder: (_, index) {
                final entry = selection.continuing[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: HomeDiscoveryItem(
                    project: entry.project,
                    category: _projectCategoryLabel(entry.project),
                    topics: {
                      for (final id in entry.project.topics)
                        for (final category in _categories)
                          if (category.id == id) id: category.name,
                    },
                    onOpen: () => _openDashboardProject(entry.project),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      onRetry: _loadData,
      participationUnavailable: _signedIn && _homeParticipationError,
      showGettingStarted:
          _homeHistoryKnown && !_homeHasHistory && _homeGuide?.hidden == false,
      onHideGettingStarted: _hideHomeGuide,
    );
  }
}

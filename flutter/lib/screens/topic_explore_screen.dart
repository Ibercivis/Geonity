import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/category.dart';
import '../models/explore_projects.dart';
import '../models/project_country.dart';
import '../models/project.dart';
import '../services/auth_service.dart';
import '../services/category_service.dart';
import '../services/explore_projects_service.dart';
import '../services/project_service.dart';
import 'explore_projects_screen.dart';
import 'project_detail_screen.dart';
import 'organizations_screen.dart';
import 'login_screen.dart';

/// Reuse the host's public catalog, without fetching a second copy for a chip.
class ExploreTopicContext {
  final ExploreCatalog? catalog;
  final List<Category> categories;
  final List<ProjectCountry> countries;
  const ExploreTopicContext({
    this.catalog,
    this.categories = const [],
    this.countries = const [],
  });
}

void openTopicExplorer(BuildContext context, int topicId) {
  if (topicId <= 0) return;
  final data = Provider.of<ExploreTopicContext?>(context, listen: false);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => TopicExploreScreen(topicId: topicId, data: data),
    ),
  );
}

/// The existing Explore panel owns all result/filter/pagination behavior.
class TopicExploreScreen extends StatefulWidget {
  final int topicId;
  final ExploreTopicContext? data;
  final ExploreProjectsService? service;
  final CategoryService? categoryService;
  const TopicExploreScreen({
    super.key,
    required this.topicId,
    this.data,
    this.service,
    this.categoryService,
  });
  @override
  State<TopicExploreScreen> createState() => _TopicExploreScreenState();
}

class _TopicExploreScreenState extends State<TopicExploreScreen> {
  late ExploreCatalog? _catalog = widget.data?.catalog;
  late List<Category> _categories = widget.data?.categories ?? [];
  bool _loading = false, _error = false;
  @override
  void initState() {
    super.initState();
    if (_catalog == null || _categories.isEmpty) _load();
  }

  Future<void> _load({bool refresh = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final results = await Future.wait([
        if (refresh || _catalog == null)
          (widget.service ?? ExploreProjectsService()).nextPage(''),
        if (refresh || _categories.isEmpty)
          (widget.categoryService ?? CategoryService()).getCategories(),
      ]);
      if (!mounted) return;
      for (final result in results) {
        if (result is ExploreCatalog) _catalog = result;
        if (result is List<Category>) _categories = result;
      }
    } catch (_) {
      if (mounted) _error = true;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<bool?> _favorite(Project project) async {
    final token = await AuthService().getToken();
    if (!mounted) return null;
    if (token == null) {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      );
      return null;
    }
    return await ProjectService().toggleLike(project.id)
        ? !project.isLiked
        : null;
  }

  @override
  Widget build(BuildContext context) => Provider<ExploreTopicContext?>.value(
    value: ExploreTopicContext(
      catalog: _catalog,
      categories: _categories,
      countries: widget.data?.countries ?? [],
    ),
    child: Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.navExplore)),
      body: ExploreProjectsPanel(
        initialTopicId: widget.topicId,
        catalog: _catalog,
        categories: _categories,
        countries: widget.data?.countries ?? [],
        loading: _loading,
        error: _error,
        service: widget.service,
        onRefresh: () => _load(refresh: true),
        onOpen: (project) async {
          await Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => ProjectDetailScreen(projectId: project.id),
            ),
          );
        },
        onFavorite: _favorite,
        onOrganizations: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const OrganizationsPage()),
        ),
      ),
    ),
  );
}

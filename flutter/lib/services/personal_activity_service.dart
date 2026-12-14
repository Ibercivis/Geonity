import 'package:flutter/foundation.dart';
import '../models/project.dart';
import '../models/observation_page.dart';
import 'observation_service.dart';
import 'project_service.dart';
import '../utils/multilingual_utils.dart';

int? personalObservationProjectId(Map<String, dynamic> row) =>
    int.tryParse('${row['project_id'] ?? row['id_project'] ?? ''}');

String personalObservationProjectName(Map<String, dynamic> row) =>
    localizedText(row['project_name'] ?? row['name_project']).trim();

/// Kept alive by the navigation shell. Personal data is requested on first use,
/// then reused when switching tabs or opening the complete lists.
class PersonalActivityService extends ChangeNotifier {
  final ProjectService projects;
  final ObservationService observations;
  final Iterable<Project> Function()? knownProjects;
  PersonalActivityService({
    ProjectService? projects,
    ObservationService? observations,
    this.knownProjects,
  }) : projects = projects ?? ProjectService(),
       observations = observations ?? ObservationService();

  List<Project> participating = [];
  List<Project> liked = [];
  Set<int> missingProjectMetadata = {};
  List<Map<String, dynamic>> recent = [];
  int observationCount = 0;
  String? next;
  bool loaded = false;
  bool loading = false;
  bool loadingMore = false;
  bool hasError = false;
  bool moreError = false;
  bool _disposed = false;

  Future<void> ensureLoaded() async {
    if (!loaded && !loading) await refresh();
  }

  void invalidate() {
    loaded = false;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> refresh() async {
    if (loading) return;
    loading = true;
    hasError = false;
    _notify();
    try {
      // Fetch projects separately from favorites: a like does not imply participation.
      final results = await Future.wait<dynamic>([
        projects.getMyParticipatingProjects(throwOnError: true),
        projects.getMyLikedProjects(throwOnError: true),
        observations.getMyObservationPage(),
      ]);
      if (_disposed) return;
      final candidates = results[0] as List<Project>;
      final favorites = results[1] as List<Project>;
      var page = results[2] as ObservationPage;
      final records = <String, Map<String, dynamic>>{};
      void append(ObservationPage part) {
        for (final item in part.items) {
          final key = item['id'] == null
              ? 'row-${records.length}'
              : 'id-${item['id']}';
          records[key] = item;
        }
      }

      append(page);
      final visited = <String>{};
      // Exact distinct-project totals require evidence from all of this user's
      // observations. The current API is a complete list; follow real next links
      // if paginated, caching those records for the existing full-list route.
      while (page.next != null) {
        if (!visited.add(page.next!)) {
          throw const FormatException('Repeated observations page');
        }
        page = await observations.getMyObservationPage(nextUrl: page.next);
        if (_disposed) return;
        append(page);
      }
      if (records.length != page.count) {
        throw const FormatException('Incomplete personal observations');
      }
      final metadata = <int, Project>{
        for (final p in knownProjects?.call() ?? <Project>[]) p.id: p,
        for (final p in candidates) p.id: p,
        for (final p in favorites) p.id: p,
      };
      final contributed = <int, String>{};
      for (final row in records.values) {
        final id = personalObservationProjectId(row);
        if (id == null || id <= 0) continue;
        final name = personalObservationProjectName(row);
        if (!contributed.containsKey(id) ||
            (contributed[id]!.isEmpty && name.isNotEmpty)) {
          contributed[id] = name;
        }
      }
      participating = [
        for (final entry in contributed.entries)
          metadata[entry.key] ?? Project(id: entry.key, name: entry.value),
      ];
      missingProjectMetadata = contributed.keys
          .where((id) => !metadata.containsKey(id))
          .toSet();
      liked = favorites;
      recent = [
        for (final row in records.values)
          {
            ...row,
            if (personalObservationProjectName(row).isEmpty &&
                metadata[personalObservationProjectId(row)] != null)
              'project_name': metadata[personalObservationProjectId(row)]!.name,
          },
      ];
      observationCount = page.count;
      next = null;
      moreError = false;
      loaded = true;
    } catch (_) {
      hasError = true;
    } finally {
      loading = false;
      _notify();
    }
  }

  Future<void> loadMore() async {
    if (next == null || loadingMore || loading) return;
    loadingMore = true;
    moreError = false;
    _notify();
    try {
      final page = await observations.getMyObservationPage(nextUrl: next);
      if (_disposed) return;
      final ids = recent.map((item) => item['id']).toSet();
      recent = [
        ...recent,
        ...page.items.where(
          (item) => item['id'] == null || !ids.contains(item['id']),
        ),
      ];
      observationCount = page.count;
      next = page.next;
    } catch (_) {
      moreError = true;
    } finally {
      loadingMore = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

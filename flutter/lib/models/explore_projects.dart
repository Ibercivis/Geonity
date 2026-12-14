import 'dart:convert';
import 'project.dart';
import '../utils/multilingual_utils.dart';

String explorePlainText(String value) => value
    .replaceAll(RegExp(r'<[^>]*>'), ' ')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&amp;', '&')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

String normalizeExploreText(String value) {
  var text = explorePlainText(value).toLowerCase();
  const groups = {
    'a': 'áàäâãåā',
    'e': 'éèëêē',
    'i': 'íìïîī',
    'o': 'óòöôõō',
    'u': 'úùüûū',
    'n': 'ñń',
    'c': 'çć',
  };
  for (final group in groups.entries) {
    for (final letter in group.value.split('')) {
      text = text.replaceAll(letter, group.key);
    }
  }
  return text
      .replaceAll('œ', 'oe')
      .replaceAll('æ', 'ae')
      .replaceAll('ß', 'ss')
      .replaceAll(RegExp(r'[\u0300-\u036f]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

List<String> _translations(dynamic value) {
  if (value is Map) return value.values.expand(_translations).toList();
  if (value == null) return [];
  if (value is String) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is Map) return _translations(decoded);
    } catch (_) {}
  }
  return [value.toString()];
}

String _displayText(dynamic value) {
  final selected = localizedText(value);
  if (selected.trim().isNotEmpty) return selected;
  return _translations(
        value,
      ).where((text) => text.trim().isNotEmpty).firstOrNull ??
      '';
}

class ExploreProject {
  final Project project;
  final Map<int, String> categories;
  final DateTime? publishedAt;
  final List<String> searchFields;
  const ExploreProject({
    required this.project,
    this.categories = const {},
    this.publishedAt,
    this.searchFields = const [],
  });

  factory ExploreProject.fromJson(Map<String, dynamic> json) {
    final categories = <int, String>{};
    final ids = <int>[];
    for (final topic in json['topic'] is List ? json['topic'] : const []) {
      final id = topic is num
          ? topic.toInt()
          : topic is Map
          ? topic['id']
          : null;
      if (id is! int) continue;
      ids.add(id);
      if (topic is Map) categories[id] = localizedText(topic['topic']).trim();
    }
    // Normalize embedded topic objects only for this Explore DTO.
    final project = Project.fromJson({
      ...json,
      'topic': ids,
      'name': _displayText(json['name']),
      'description': _displayText(json['description']),
    });
    final organizations = json['organizations'];
    return ExploreProject(
      project: project,
      categories: categories,
      publishedAt: DateTime.tryParse('${json['published_at'] ?? ''}'),
      searchFields: [
        normalizeExploreText(_translations(json['name']).join(' ')),
        normalizeExploreText(categories.values.join(' ')),
        normalizeExploreText(_translations(json['description']).join(' ')),
        normalizeExploreText(
          organizations is List
              ? organizations
                    .whereType<Map>()
                    .map((o) => o['principalName'] ?? '')
                    .join(' ')
              : '',
        ),
      ],
    );
  }

  String? categoryLabel(Map<int, String> labels) {
    for (final id in project.topics) {
      final label = (labels[id] ?? categories[id] ?? '').trim();
      if (label.isNotEmpty) return label;
    }
    return null;
  }

  int? relevance(String query, Map<int, String> labels) {
    final normalized = normalizeExploreText(query);
    if (normalized.isEmpty) return 0;
    final fields = searchFields.isEmpty
        ? [
            normalizeExploreText(project.name),
            '',
            normalizeExploreText(project.description ?? ''),
            normalizeExploreText(project.organization ?? ''),
          ]
        : [...searchFields];
    fields[1] =
        '${fields[1]} ${normalizeExploreText(project.topics.map((id) => labels[id] ?? '').join(' '))}';
    final tokens = normalized.split(' ');
    if (!tokens.every((word) => fields.any((field) => field.contains(word)))) {
      return null;
    }
    // Explicit field precedence, not an opaque recommendation score.
    for (var i = 0; i < fields.length; i++) {
      if (tokens.every(fields[i].contains)) return i;
    }
    return fields.length;
  }
}

class ExploreCatalog {
  final List<ExploreProject> projects;
  final bool complete;
  final int? total;
  final String? next;
  const ExploreCatalog({
    required this.projects,
    required this.complete,
    this.total,
    this.next,
  });

  factory ExploreCatalog.fromJson(dynamic json) {
    final rows = json is List
        ? json
        : json is Map
        ? json['results']
        : null;
    if (rows is! List) throw const FormatException('Invalid Explore catalog');
    final next = json is Map ? json['next'] as String? : null;
    final total = json is Map ? (json['count'] as num?)?.toInt() : rows.length;
    final projects = <int, ExploreProject>{};
    for (final row in rows) {
      final entry = ExploreProject.fromJson(
        Map<String, dynamic>.from(row as Map),
      );
      if (!entry.project.isDraft) projects[entry.project.id] = entry;
    }
    return ExploreCatalog(
      projects: projects.values.toList(),
      next: next,
      total: total,
      complete:
          json is List ||
          (next == null && (total == null || total == rows.length)),
    );
  }

  ExploreCatalog append(ExploreCatalog page) {
    final merged = {
      for (final p in projects) p.project.id: p,
      for (final p in page.projects) p.project.id: p,
    };
    return ExploreCatalog(
      projects: merged.values.toList(),
      total: page.total ?? total,
      next: page.next,
      complete:
          page.next == null &&
          ((page.total ?? total) == null ||
              merged.length == (page.total ?? total)),
    );
  }
}

enum ExploreStatus { active, finished, all }

enum ExploreLocation { anywhere, global, country }

enum ExploreOrder { recommended, newest, oldest, observations, name, relevance }

class ExploreFilters {
  String search = '';
  Set<int> topics = {};
  ExploreStatus status = ExploreStatus.active;
  ExploreLocation location = ExploreLocation.anywhere;
  String? country;
  bool includeGlobal = false;
  ExploreOrder order = ExploreOrder.recommended;

  bool get hasSelections =>
      topics.isNotEmpty ||
      status != ExploreStatus.active ||
      location != ExploreLocation.anywhere ||
      order != ExploreOrder.recommended;

  List<ExploreProject> apply(
    ExploreCatalog catalog,
    Map<int, String> categories,
  ) {
    // Never pretend a loaded page is the entire filtered/searchable catalog.
    bool accessible(ExploreProject entry) {
      final p = entry.project;
      return !p.isDraft &&
          (!p.isPrivate || p.isMember || p.isCreator || p.isAdmin);
    }

    if (!catalog.complete) return catalog.projects.where(accessible).toList();
    final ranks = <int, int>{};
    final result = catalog.projects.where((entry) {
      final p = entry.project;
      if (!accessible(entry)) return false;
      if (status == ExploreStatus.active && p.isFinished) return false;
      if (status == ExploreStatus.finished && !p.isFinished) return false;
      if (topics.isNotEmpty && !topics.any(p.topics.contains)) return false;
      if (location == ExploreLocation.global && !p.isGlobal) return false;
      if (location == ExploreLocation.country &&
          !(!p.isGlobal && p.countries.contains(country)) &&
          !(includeGlobal && p.isGlobal)) {
        return false;
      }
      final rank = entry.relevance(search, categories);
      if (rank == null) return false;
      ranks[p.id] = rank;
      return true;
    }).toList();
    final effectiveOrder =
        search.trim().isNotEmpty && order == ExploreOrder.recommended
        ? ExploreOrder.relevance
        : order;
    final original = {
      for (final (index, entry) in result.indexed) entry.project.id: index,
    };
    if (effectiveOrder == ExploreOrder.recommended) {
      return [
        ...exploreDiverse(result.where((p) => !p.project.isFinished).toList()),
        ...exploreDiverse(result.where((p) => p.project.isFinished).toList()),
      ];
    }
    result.sort((a, b) {
      int comparison;
      switch (effectiveOrder) {
        case ExploreOrder.relevance:
          comparison = ranks[a.project.id]!.compareTo(ranks[b.project.id]!);
        case ExploreOrder.name:
          comparison = normalizeExploreText(
            a.project.name,
          ).compareTo(normalizeExploreText(b.project.name));
        case ExploreOrder.observations:
          comparison = b.project.contributions.compareTo(
            a.project.contributions,
          );
        case ExploreOrder.newest:
        case ExploreOrder.oldest:
          if (a.publishedAt == null || b.publishedAt == null) {
            comparison = a.publishedAt == b.publishedAt
                ? 0
                : a.publishedAt == null
                ? 1
                : -1;
          } else {
            comparison = effectiveOrder == ExploreOrder.newest
                ? b.publishedAt!.compareTo(a.publishedAt!)
                : a.publishedAt!.compareTo(b.publishedAt!);
          }
        case ExploreOrder.recommended:
          comparison = 0;
      }
      return comparison != 0
          ? comparison
          : original[a.project.id]!.compareTo(original[b.project.id]!);
    });
    return result;
  }
}

/// Stable topic alternation; no popularity, geographic or arbitrary score.
List<ExploreProject> exploreDiverse(List<ExploreProject> entries) {
  final groups = <int?, List<ExploreProject>>{};
  for (final entry in entries) {
    (groups[entry.project.topics.firstOrNull] ??= []).add(entry);
  }
  final result = <ExploreProject>[];
  for (var i = 0; result.length < entries.length; i++) {
    for (final group in groups.values) {
      if (i < group.length) result.add(group[i]);
    }
  }
  return result;
}

/// Familiar topics first; prefer unvisited projects within the same affinity.
List<ExploreProject> exploreRecommended(
  List<ExploreProject> entries, {
  required Set<int> contributedIds,
  List<Project> participation = const [],
}) {
  final affinity = <int, int>{};
  final known = <int, Project>{
    for (final entry in entries) entry.project.id: entry.project,
    for (final project in participation)
      if (project.topics.isNotEmpty) project.id: project,
  };
  for (final id in contributedIds) {
    for (final topic in known[id]?.topics.toSet() ?? <int>{}) {
      affinity.update(topic, (value) => value + 1, ifAbsent: () => 1);
    }
  }
  int score(ExploreProject entry) => entry.project.topics.toSet().fold(
    0,
    (total, topic) => total + (affinity[topic] ?? 0),
  );
  final diverse = exploreDiverse(entries);
  final position = {
    for (final (index, entry) in diverse.indexed) entry.project.id: index,
  };
  return diverse..sort((a, b) {
    final topic = score(b).compareTo(score(a));
    if (topic != 0) return topic;
    final visited = (contributedIds.contains(a.project.id) ? 1 : 0).compareTo(
      contributedIds.contains(b.project.id) ? 1 : 0,
    );
    return visited != 0
        ? visited
        : position[a.project.id]!.compareTo(position[b.project.id]!);
  });
}

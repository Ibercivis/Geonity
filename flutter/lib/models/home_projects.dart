import 'project.dart';
import '../utils/multilingual_utils.dart';

/// Home-only category metadata: the API can embed topic objects, while the
/// shared Project parser expects IDs. Keep other screens' models unchanged.
class HomeCatalog {
  final List<Project> projects;
  final Map<int, List<int>> topicIds;
  final Map<int, String> topicLabels;
  const HomeCatalog({
    this.projects = const [],
    this.topicIds = const {},
    this.topicLabels = const {},
  });

  factory HomeCatalog.fromJson(List<dynamic> rows) {
    final projects = <Project>[];
    final topicIds = <int, List<int>>{};
    final labels = <int, String>{};
    for (final row in rows) {
      final json = Map<String, dynamic>.from(row as Map);
      final ids = <int>[];
      final topics = json['topic'];
      for (final topic in topics is List ? topics : const []) {
        final id = topic is num
            ? topic.toInt()
            : topic is Map
            ? topic['id']
            : null;
        if (id is! int) continue;
        ids.add(id);
        if (topic is Map) {
          final label = localizedText(topic['topic']).trim();
          if (label.isNotEmpty) labels[id] = label;
        }
      }
      // The Home endpoint also embeds topic objects. Preserve their real IDs in
      // the display Project, rather than losing all topics in the ID-only parser.
      final project = Project.fromJson({...json, 'topic': ids});
      projects.add(project);
      topicIds[project.id] = ids;
    }
    return HomeCatalog(
      projects: projects,
      topicIds: topicIds,
      topicLabels: labels,
    );
  }

  Map<int, String> categoryLabels(Map<int, String> categories) {
    final result = <int, String>{};
    for (final entry in topicIds.entries) {
      for (final id in entry.value) {
        final label = (categories[id] ?? topicLabels[id] ?? '').trim();
        if (label.isNotEmpty) {
          result[entry.key] = label;
          break;
        }
      }
    }
    return result;
  }
}

/// Personal evidence from the existing home/continue endpoint. Project-wide
/// counts or memberships must never be used as proof of a user's contribution.
class HomeParticipation {
  final Project project;
  final int observationCount;
  final DateTime? lastObservation;
  const HomeParticipation({
    required this.project,
    required this.observationCount,
    this.lastObservation,
  });

  factory HomeParticipation.fromJson(
    Map<String, dynamic> json,
  ) => HomeParticipation(
    project: Project.fromJson({
      ...json,
      'topic': [
        for (final topic in json['topic'] is List ? json['topic'] : const [])
          if (topic is int)
            topic
          else if (topic is Map && topic['id'] is int)
            topic['id'],
      ],
    }),
    observationCount: (json['my_observations_count'] as num?)?.toInt() ?? 0,
    lastObservation: DateTime.tryParse('${json['my_last_observation'] ?? ''}'),
  );
}

class HomeProjectSelection {
  final List<HomeParticipation> continuing;
  final List<Project> discover;
  final bool hasParticipationHistory;
  bool get hasParticipated => hasParticipationHistory || continuing.isNotEmpty;
  const HomeProjectSelection({
    required this.continuing,
    required this.discover,
    this.hasParticipationHistory = false,
  });

  factory HomeProjectSelection.from({
    required List<Project> catalog,
    required List<HomeParticipation> participation,
  }) {
    final catalogById = {for (final project in catalog) project.id: project};
    final observed = participation
        .where((entry) => entry.observationCount > 0)
        .map((entry) => entry.project.id)
        .toSet();
    final active = <int, HomeParticipation>{};
    for (final entry in participation) {
      final project = catalogById[entry.project.id] ?? entry.project;
      if (entry.observationCount <= 0 ||
          entry.project.isFinished ||
          entry.project.isDraft ||
          project.isFinished ||
          project.isDraft) {
        continue;
      }
      final previous = active[project.id];
      if (previous == null ||
          (entry.lastObservation?.millisecondsSinceEpoch ?? 0) >
              (previous.lastObservation?.millisecondsSinceEpoch ?? 0)) {
        active[project.id] = HomeParticipation(
          project: project,
          observationCount: entry.observationCount,
          lastObservation: entry.lastObservation,
        );
      }
    }
    final serverOrder = {
      for (final (index, entry) in active.values.indexed)
        entry.project.id: index,
    };
    final continuing = active.values.toList()
      ..sort((a, b) {
        final order = (b.lastObservation?.millisecondsSinceEpoch ?? 0)
            .compareTo(a.lastObservation?.millisecondsSinceEpoch ?? 0);
        return order != 0
            ? order
            : serverOrder[a.project.id]!.compareTo(serverOrder[b.project.id]!);
      });
    // Round-robin primary topics, preserving server order within each topic.
    // No geographic proximity or invented recommendation scores are involved.
    final buckets = <int?, List<Project>>{};
    final seen = <int>{};
    for (final project in catalog) {
      if (project.isDraft ||
          project.isFinished ||
          observed.contains(project.id) ||
          !seen.add(project.id)) {
        continue;
      }
      (buckets[project.topics.firstOrNull] ??= []).add(project);
    }
    final discover = <Project>[];
    var index = 0;
    while (discover.length < 4) {
      var added = false;
      for (final bucket in buckets.values) {
        if (index < bucket.length) {
          discover.add(bucket[index]);
          added = true;
        }
        if (discover.length == 4) break;
      }
      if (!added) break;
      index++;
    }
    return HomeProjectSelection(
      continuing: continuing,
      discover: discover,
      hasParticipationHistory: participation.any(
        (entry) => entry.observationCount > 0 && !entry.project.isDraft,
      ),
    );
  }
}

import 'dart:convert';

/// Raw JSON is retained so editing one value never discards unknown API fields.
Map<String, dynamic> editorMap(dynamic value) {
  if (value is String) {
    try {
      value = jsonDecode(value);
    } catch (_) {
      return {};
    }
  }
  return value is Map ? Map<String, dynamic>.from(value) : {};
}

String editorDefaultText(dynamic value) {
  final map = editorMap(value);
  return map.isEmpty
      ? (value?.toString() ?? '')
      : (map['default'] ?? map.values.firstOrNull ?? '').toString();
}

dynamic editorReplaceDefault(dynamic value, String text) {
  final map = editorMap(value);
  final primary = map.containsKey('default') || map.isEmpty
      ? 'default'
      : map.keys.first;
  return {...map, primary: text};
}

bool editorHasText(dynamic value) => editorDefaultText(value)
    .replaceAll(RegExp(r'<[^>]*>'), '')
    .replaceAll(RegExp(r'&(?:nbsp|#160|#xA0);', caseSensitive: false), ' ')
    .trim()
    .isNotEmpty;

enum ProjectQuestionType {
  text('STR'),
  number('NUM'),
  date('DATE'),
  image('IMG'),
  audio('AUDIO'),
  single('CHOICE'),
  multiple('MCHOICE'),
  qr('QR');

  const ProjectQuestionType(this.code);
  final String code;

  static ProjectQuestionType? fromCode(String? code) =>
      values.where((type) => type.code == code).firstOrNull;
}

class ProjectQuestion {
  final Map<String, dynamic> data;
  ProjectQuestion(Map<String, dynamic> data)
    : data = jsonDecode(jsonEncode(data)) as Map<String, dynamic> {
    this.data.putIfAbsent(
      '_editor_key',
      () => '${DateTime.now().microsecondsSinceEpoch}_${_nextKey++}',
    );
  }
  static int _nextKey = 0;
  String get localKey => data['_editor_key'] as String;

  factory ProjectQuestion.empty(ProjectQuestionType type) => ProjectQuestion({
    'question_text': {'default': ''},
    'question_help': {'default': ''},
    'answer_type': type.code,
    'mandatory': false,
    'allow_other': false,
    'choices': [],
  });

  ProjectQuestion copy({bool duplicate = false}) {
    final result = ProjectQuestion(data);
    if (duplicate) {
      result.data.remove('id');
      result.data['_editor_key'] =
          '${DateTime.now().microsecondsSinceEpoch}_${_nextKey++}';
    }
    return result;
  }

  String get text => editorDefaultText(data['question_text']);
  String get help => editorDefaultText(data['question_help']);
  String get code => data['answer_type']?.toString() ?? '';
  bool get choice => code == 'CHOICE' || code == 'MCHOICE';
  bool get mandatory => data['mandatory'] == true;
  List<Map<String, dynamic>> get choices =>
      (data['choices'] is List ? data['choices'] as List : const [])
          .map(
            (item) => item is Map
                ? Map<String, dynamic>.from(item)
                : <String, dynamic>{
                    'value': item.toString(),
                    'label': item.toString(),
                  },
          )
          .toList();

  bool get valid {
    if (!editorHasText(data['question_text']) ||
        ProjectQuestionType.fromCode(code) == null) {
      return false;
    }
    if (!choice) return true;
    final values = choices
        .map((c) => c['value']?.toString().trim() ?? '')
        .toList();
    return choices.isNotEmpty &&
        values.every((v) => v.isNotEmpty) &&
        values.toSet().length == values.length &&
        choices.every((c) => editorHasText(c['label']));
  }
}

/// One editor document, scoped to an account. Publication is never inferred
/// from local changes: [serverId] and [published] come from server responses.
class ProjectEditorDocument {
  final String localId;
  int? serverId;
  Map<String, dynamic> data;
  List<ProjectQuestion> questions;
  Set<String> dirty;
  String? coverPath;
  String? baseUpdatedAt;
  String language;

  ProjectEditorDocument({
    required this.localId,
    this.serverId,
    required this.data,
    List<ProjectQuestion>? questions,
    Set<String>? dirty,
    this.coverPath,
    this.baseUpdatedAt,
    this.language = 'es',
  }) : questions = questions ?? [],
       dirty = dirty ?? {};

  factory ProjectEditorDocument.create(String name, String language) =>
      ProjectEditorDocument(
        localId: 'local_${DateTime.now().microsecondsSinceEpoch}',
        language: language,
        data: {
          'name': name.trim(),
          'description': {'default': ''},
          'draft': true,
          'is_private': false,
          'public_map': false,
          'private_data': false,
          'fuzzy': false,
          'ended': false,
          'email_on_observation': false,
          'is_global': true,
          'countries': <String>[],
          'topic': <int>[],
          'organizations_write': <int>[],
          'post_observation_message': {'default': ''},
          'show_post_message': true,
        },
      );

  factory ProjectEditorDocument.fromJson(Map<String, dynamic> json) =>
      ProjectEditorDocument(
        localId: json['local_id'] as String,
        serverId: json['server_id'] as int?,
        data: editorMap(json['data']),
        questions: (json['questions'] as List? ?? [])
            .map((q) => ProjectQuestion(editorMap(q)))
            .toList(),
        dirty: (json['dirty'] as List? ?? []).cast<String>().toSet(),
        coverPath: json['cover_path'] as String?,
        baseUpdatedAt: json['base_updated_at'] as String?,
        language: json['language'] as String? ?? 'es',
      );

  Map<String, dynamic> toJson() => {
    'local_id': localId,
    'server_id': serverId,
    // A password is held in memory only, never in preferences or backup files.
    'data': Map<String, dynamic>.from(data)
      ..remove('raw_password')
      ..remove('password')
      ..remove('_password')
      ..remove('anonymous_token'),
    'questions': questions.map((q) => q.data).toList(),
    'dirty': dirty.toList(),
    'cover_path': coverPath,
    'base_updated_at': baseUpdatedAt,
    'language': language,
  };

  String get name => editorDefaultText(data['name']);
  bool get published => data['draft'] == false;
  bool get structureLocked => published || data['published_at'] != null;
  bool get hasObservations =>
      data['has_observations'] == true ||
      (data['contributions'] is num && data['contributions'] > 0);
  bool get canManage =>
      serverId == null ||
      data['is_creator'] == true ||
      data['is_admin'] == true;
  bool get hasCover =>
      (coverPath != null && data['_cover_error'] != true) ||
      (data['cover'] is List && (data['cover'] as List).isNotEmpty);
  bool get validName => name.trim().isNotEmpty && name.trim().length <= 200;
  List<int> ids(String field) =>
      (data[field] is List ? data[field] as List : const [])
          .map((v) => v is Map ? v['id'] : v)
          .whereType<int>()
          .toList();

  bool get informationReady =>
      validName &&
      editorHasText(data['description']) &&
      hasCover &&
      ids('topic').isNotEmpty;
  bool get formReady => questions.isNotEmpty && questions.every((q) => q.valid);
  bool get settingsReady =>
      (data['is_global'] != false ||
          (data['countries'] as List? ?? []).isNotEmpty) &&
      (data['is_private'] != true ||
          (serverId != null &&
              !dirty.contains('is_private') &&
              !dirty.contains('raw_password')) ||
          (data['raw_password']?.toString().trim().isNotEmpty ?? false));
  bool get ready => informationReady && formReady && settingsReady;

  Map<String, dynamic> formJson() => {
    'questions': [
      for (final (index, question) in questions.indexed)
        ({...question.data, 'order': index + 1}..remove('_editor_key')),
    ],
  };
}

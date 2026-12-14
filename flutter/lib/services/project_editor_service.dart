import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../models/project_editor.dart';
import '../utils/api_error_utils.dart';
import 'auth_service.dart';

class ProjectEditorFailure implements Exception {
  final String message;
  final int? status;
  const ProjectEditorFailure(this.message, [this.status]);
  @override
  String toString() => message;
}

class ProjectDraftStore {
  final int owner;
  ProjectDraftStore(this.owner);
  String get _prefix => 'project_editor_v1_${owner}_';

  Future<void> save(ProjectEditorDocument document) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      '$_prefix${document.localId}',
      jsonEncode(document.toJson()),
    );
    if (!saved) throw const ProjectEditorFailure('local_storage');
  }

  Future<List<ProjectEditorDocument>> list() async {
    final preferences = await SharedPreferences.getInstance();
    final result = <ProjectEditorDocument>[];
    for (final key in preferences.getKeys().where(
      (key) => key.startsWith(_prefix),
    )) {
      final json = jsonDecode(preferences.getString(key)!);
      result.add(ProjectEditorDocument.fromJson(editorMap(json)));
    }
    return result.reversed.toList();
  }

  Future<File> keepCover(String localId, File file) async {
    final support = await getApplicationSupportDirectory();
    final directory = Directory(
      '${support.path}/project_drafts/$owner/$localId',
    );
    await directory.create(recursive: true);
    final extension = file.path.split('.').last.toLowerCase();
    final path =
        '${directory.path}/cover_${DateTime.now().microsecondsSinceEpoch}.$extension';
    final partial = File('$path.part');
    await partial.writeAsBytes(await file.readAsBytes(), flush: true);
    return partial.rename(path);
  }

  Future<void> remove(String localId) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove('$_prefix$localId');
    // Media files are deliberately not recursively deleted here. Other pending
    // saves may still reference them; deleting an editor must never delete API data.
  }

  /// Cache only an account ID behind a session digest, never an auth credential.
  static Future<int> currentOwner() async {
    final auth = AuthService();
    final token = await auth.getToken();
    if (token == null || token.isEmpty) {
      throw const ProjectEditorFailure('authentication');
    }
    final key = 'project_editor_owner_${sha256.convert(utf8.encode(token))}';
    final preferences = await SharedPreferences.getInstance();
    final cached = preferences.getInt(key);
    if (cached != null) return cached;
    final owner = await auth.getUserId();
    if (owner == null) throw const ProjectEditorFailure('authentication');
    await preferences.setInt(key, owner);
    return owner;
  }
}

/// Uses the existing API only. There is intentionally no legacy draft=false
/// publication call: that API cannot isolate or atomically remove test records.
class ProjectEditorService {
  final http.Client _client;
  final bool _ownsClient;
  final Future<Map<String, String>> Function() _headers;

  ProjectEditorService({
    http.Client? client,
    Future<Map<String, String>> Function()? headers,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _headers = headers ?? AuthService().getHeaders;

  void dispose() {
    if (_ownsClient) _client.close();
  }

  Future<Map<String, dynamic>> _decode(http.Response response) async {
    if (response.statusCode == 401) {
      await AuthService().handleUnauthorized();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ProjectEditorFailure(
        parseServerError(utf8.decode(response.bodyBytes)),
        response.statusCode,
      );
    }
    final data = editorMap(jsonDecode(utf8.decode(response.bodyBytes)));
    if (data.isEmpty) throw const ProjectEditorFailure('invalid_response');
    return data;
  }

  Future<Map<String, dynamic>> load(int id) async => _decode(
    await _client
        .get(
          Uri.parse('${AppConfig.apiUrl}/project/$id/?raw=true'),
          headers: await _headers(),
        )
        .timeout(const Duration(seconds: 20)),
  );

  Future<List<ProjectQuestion>> questions(int? id) async {
    if (id == null) return [];
    final form = await _decode(
      await _client
          .get(
            Uri.parse('${AppConfig.apiUrl}/field_forms/$id/?raw=true'),
            headers: await _headers(),
          )
          .timeout(const Duration(seconds: 20)),
    );
    final questions = (form['questions'] as List? ?? [])
        .map((q) => ProjectQuestion(editorMap(q)))
        .toList();
    questions.sort(
      (a, b) => ((a.data['order'] as num?) ?? 0).compareTo(
        (b.data['order'] as num?) ?? 0,
      ),
    );
    return questions;
  }

  static const editableKeys = {
    'name',
    'description',
    'topic',
    'organizations_write',
    'is_private',
    'raw_password',
    'public_map',
    'private_data',
    'fuzzy',
    'ended',
    'email_on_observation',
    'is_global',
    'countries',
    'post_observation_message',
    'show_post_message',
  };

  Future<Map<String, dynamic>> save(ProjectEditorDocument document) async {
    if (document.serverId == null) {
      throw const ProjectEditorFailure('private_draft_backend_required');
    }
    final body = <String, dynamic>{
      for (final key in editableKeys)
        if (document.dirty.contains(key) && document.data.containsKey(key))
          key: document.data[key],
    };
    if (document.data['is_private'] != true) body.remove('raw_password');
    if (document.dirty.contains('field_form')) {
      if (document.structureLocked || document.hasObservations) {
        throw const ProjectEditorFailure('structure_locked');
      }
      body['field_form'] = document.formJson();
    }
    // These legacy endpoints cannot clear the final association or delete a
    // saved cover. Refuse unsupported writes rather than claim they succeeded.
    if (body['organizations_write'] is List &&
        (body['organizations_write'] as List).isEmpty) {
      throw const ProjectEditorFailure('organization_removal_unsupported');
    }
    final uri = Uri.parse('${AppConfig.apiUrl}/project/${document.serverId}/');
    http.Response response;
    if (document.coverPath != null && document.dirty.contains('cover')) {
      final headers = await _headers();
      headers.remove('Content-Type');
      final request = http.MultipartRequest('PATCH', uri)
        ..headers.addAll(headers);
      for (final entry in body.entries) {
        request.fields[entry.key] = entry.value is String
            ? entry.value as String
            : jsonEncode(entry.value);
      }
      request.files.add(
        await http.MultipartFile.fromPath('cover', document.coverPath!),
      );
      response = await http.Response.fromStream(
        await _client.send(request).timeout(const Duration(seconds: 45)),
      );
    } else {
      response = await _client
          .patch(uri, headers: await _headers(), body: jsonEncode(body))
          .timeout(const Duration(seconds: 25));
    }
    final data = await _decode(response);
    if (data['id'] != document.serverId) {
      throw const ProjectEditorFailure('invalid_response');
    }
    return data;
  }
}

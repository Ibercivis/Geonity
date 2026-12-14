import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/project_editor.dart';
import 'project_editor_service.dart';
import 'project_cover_service.dart';

enum ProjectSaveState { changed, saving, local, synced, error }

class ProjectEditorController extends ChangeNotifier {
  final ProjectDraftStore store;
  final ProjectEditorService service;
  ProjectEditorDocument document;
  ProjectSaveState state = ProjectSaveState.changed;
  Object? error;
  bool offline = false;
  bool conflict = false;
  bool _disposed = false;
  bool _closed = false;
  Timer? _debounce;
  Future<void>? _saving;
  bool _requested = false;
  bool localDurable = false;
  int _revision = 0;

  ProjectEditorController({
    required this.document,
    required this.store,
    required this.service,
  });

  bool get editable => document.canManage && !conflict;
  bool get formEditable =>
      editable && !document.structureLocked && !document.hasObservations;
  bool get descriptionEditable =>
      document.serverId == null || document.data['description'] is Map;
  bool get messageEditable =>
      document.serverId == null ||
      document.data['post_observation_message'] is Map ||
      !editorHasText(document.data['post_observation_message']);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void update(String key, dynamic value) {
    if (!editable || !ProjectEditorService.editableKeys.contains(key)) return;
    document.data[key] = value;
    document.dirty.add(key);
    changed();
  }

  void setQuestions(List<ProjectQuestion> questions) {
    if (!formEditable) return;
    document.questions = questions;
    document.dirty.add('field_form');
    changed();
  }

  Future<void> setCover(File source) async {
    final prepared = await prepareProjectCover(source);
    final saved = await store.keepCover(document.localId, prepared);
    if (_disposed) return;
    document.coverPath = saved.path;
    document.data.remove('_cover_error');
    document.dirty.add('cover');
    changed();
  }

  void changed() {
    _revision++;
    localDurable = false;
    state = ProjectSaveState.changed;
    error = null;
    _debounce?.cancel();
    // Local durability has a short debounce; remote writes are serialized.
    _debounce = Timer(
      const Duration(milliseconds: 650),
      () => unawaited(save()),
    );
    _notify();
  }

  Future<void> save() {
    _debounce?.cancel();
    if (_closed) return Future.value();
    _requested = true;
    if (_saving != null) return _saving!;
    final completed = Completer<void>();
    _saving = completed.future;
    unawaited(() async {
      try {
        do {
          _requested = false;
          await _save();
        } while (_requested && !_closed && !_disposed);
      } finally {
        _saving = null;
        completed.complete();
      }
    }());
    return completed.future;
  }

  Future<void> _save() async {
    final revision = _revision;
    final snapshot = ProjectEditorDocument.fromJson(document.toJson());
    // Never write a password to disk, but retain it for this request only.
    if (document.data.containsKey('raw_password')) {
      snapshot.data['raw_password'] = document.data['raw_password'];
    }
    state = ProjectSaveState.saving;
    _notify();
    try {
      await store.save(snapshot);
      localDurable = _revision == revision;
      state =
          snapshot.serverId != null &&
              snapshot.dirty.isEmpty &&
              !offline &&
              !conflict
          ? ProjectSaveState.synced
          : ProjectSaveState.local;
      _notify();
      if (!editable ||
          !snapshot.validName ||
          // The current API exposes drafts to unrelated signed-in accounts.
          // Never upload a new local draft until server ownership is enforced.
          snapshot.serverId == null ||
          offline ||
          (snapshot.dirty.contains('cover') &&
              snapshot.data['_cover_error'] == true) ||
          conflict ||
          ((snapshot.dirty.contains('is_private') ||
                  snapshot.dirty.contains('raw_password')) &&
              snapshot.data['is_private'] == true &&
              (snapshot.data['raw_password']?.toString().trim().isEmpty ??
                  true)) ||
          (snapshot.dirty.contains('field_form') &&
              snapshot.questions.any((q) => !q.valid)) ||
          (snapshot.dirty.isEmpty && snapshot.serverId != null)) {
        return;
      }

      if (snapshot.serverId != null) {
        final current = await service.load(snapshot.serverId!);
        if (current['is_creator'] != true && current['is_admin'] != true) {
          throw const ProjectEditorFailure('permission', 403);
        }
        // A conservative conflict check avoids overwriting desktop edits.
        if (snapshot.baseUpdatedAt != null &&
            current['updated_at'] != snapshot.baseUpdatedAt) {
          conflict = true;
          throw const ProjectEditorFailure('conflict');
        }
        if ((current['draft'] == false || current['published_at'] != null) &&
            snapshot.dirty.contains('field_form')) {
          throw const ProjectEditorFailure('structure_locked');
        }
        if ((current['has_observations'] == true ||
                (current['contributions'] is num &&
                    current['contributions'] > 0)) &&
            snapshot.dirty.contains('field_form')) {
          document.data['has_observations'] = true;
          throw const ProjectEditorFailure('structure_locked');
        }
      }
      final result = await service.save(snapshot);
      document.serverId = result['id'] as int;
      document.baseUpdatedAt = result['updated_at'] as String?;
      // Preserve raw multilingual values and unsent edits; refresh authority and IDs.
      for (final key in [
        'draft',
        'published_at',
        'is_creator',
        'is_admin',
        'has_observations',
        'contributions',
        'cover',
        'field_form',
      ]) {
        if (result.containsKey(key)) document.data[key] = result[key];
      }
      // Map IDs by the stable local key captured for this request, not by the
      // user's current list position: they may reorder while a save is running.
      if (snapshot.serverId == null || snapshot.dirty.contains('field_form')) {
        final serverQuestions = result['field_form'] is int
            ? await service.questions(result['field_form'] as int)
            : <ProjectQuestion>[];
        for (
          var i = 0;
          i < snapshot.questions.length && i < serverQuestions.length;
          i++
        ) {
          final old = snapshot.questions[i];
          final pending = document.questions
              .where((q) => q.localKey == old.localKey)
              .firstOrNull;
          if (pending != null) {
            pending.data['id'] = serverQuestions[i].data['id'];
          }
        }
      }
      if (_revision == revision) document.dirty.clear();
      state = _revision == revision
          ? ProjectSaveState.synced
          : ProjectSaveState.changed;
      await store.save(document);
      localDurable = true;
    } catch (failure) {
      error = failure;
      state = ProjectSaveState.error;
    } finally {
      _notify();
      if (_revision != revision && !_closed && !_disposed) _requested = true;
    }
  }

  Future<bool> close() async {
    _debounce?.cancel();
    await save();
    if (localDurable) _closed = true;
    return localDurable;
  }

  /// Recover a desktop conflict without overwriting either version. The pending
  /// edits become a separate local draft; this operation never writes to the API.
  Future<void> reloadKeepingLocalCopy() async {
    _debounce?.cancel();
    if (_saving != null) await _saving;
    if (document.serverId == null) return;
    state = ProjectSaveState.saving;
    _notify();
    try {
      final data = await service.load(document.serverId!);
      if (data['is_creator'] != true && data['is_admin'] != true) {
        throw const ProjectEditorFailure('permission', 403);
      }
      final questions = await service.questions(data['field_form'] as int?);
      final copyData = {
        ...document.toJson()['data'] as Map<String, dynamic>,
        'draft': true,
      }..remove('published_at');
      final backup = ProjectEditorDocument(
        localId: 'local_recovery_${DateTime.now().microsecondsSinceEpoch}',
        data: copyData,
        coverPath: document.coverPath,
        language: document.language,
        questions: document.questions
            .map((q) => q.copy(duplicate: true))
            .toList(),
      );
      await store.save(backup);
      final latest = ProjectEditorDocument(
        localId: document.localId,
        serverId: document.serverId,
        data: data,
        questions: questions,
        baseUpdatedAt: data['updated_at'] as String?,
        language: document.language,
      );
      await store.save(latest);
      document = latest;
      _revision++;
      conflict = false;
      offline = false;
      localDurable = true;
      error = null;
      state = ProjectSaveState.synced;
    } catch (failure) {
      error = failure;
      state = ProjectSaveState.error;
    }
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    service.dispose();
    super.dispose();
  }
}

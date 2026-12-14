import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geonity/models/project_editor.dart';
import 'package:geonity/services/project_editor_controller.dart';
import 'package:geonity/services/project_editor_service.dart';

http.Response testResponse(String body, int status) => http.Response(
  body,
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

ProjectQuestion question({int? id}) => ProjectQuestion({
  if (id != null) 'id': id,
  'question_text': {'es': 'Especie', 'en': 'Species'},
  'question_help': {'default': 'Ayuda', 'it': 'Aiuto'},
  'answer_type': 'CHOICE',
  'mandatory': true,
  'allow_other': true,
  'choices': [
    {
      'value': 'bird',
      'label': {'default': 'Ave', 'en': 'Bird'},
    },
  ],
});

ProjectEditorDocument existing() => ProjectEditorDocument(
  localId: 'server_12',
  serverId: 12,
  baseUpdatedAt: 'v1',
  data: {
    'id': 12,
    'name': 'Proyecto',
    'description': {'default': 'Descripción'},
    'cover': [
      {'image': '/cover.jpg'},
    ],
    'topic': [1],
    'draft': true,
    'is_creator': true,
    'updated_at': 'v1',
    'is_global': true,
    'map_config': {
      'layers': ['preserve'],
    },
  },
  questions: [question(id: 31)],
);

ProjectEditorService api(
  FutureOr<http.Response> Function(http.Request) handler,
) => ProjectEditorService(
  client: MockClient((request) async => await handler(request)),
  headers: () async => {'Content-Type': 'application/json'},
);

class _FailingStore extends ProjectDraftStore {
  _FailingStore() : super(7);
  @override
  Future<void> save(ProjectEditorDocument document) async =>
      throw const ProjectEditorFailure('storage_full');
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'a recovered password change cannot be acknowledged by an empty patch',
    () async {
      var requests = 0;
      final original = existing();
      original.data['is_private'] = true;
      original.data['raw_password'] = 'only-in-memory';
      original.dirty.add('raw_password');
      final d = ProjectEditorDocument.fromJson(original.toJson());
      expect(d.settingsReady, false);
      final c = ProjectEditorController(
        document: d,
        store: ProjectDraftStore(7),
        service: api((_) {
          requests++;
          return testResponse('{}', 200);
        }),
      );
      await c.save();
      expect(requests, 0);
      expect(c.state, ProjectSaveState.local);
      expect(d.dirty, contains('raw_password'));
      c.dispose();
    },
  );

  test(
    'conflict recovery keeps pending edits separately and only reads the server',
    () async {
      final d = existing();
      d.data['name'] = 'Mis cambios pendientes';
      d.dirty.add('name');
      var writes = 0;
      final service = api((request) {
        if (request.method != 'GET') writes++;
        return testResponse(
          jsonEncode({
            ...d.data,
            'name': 'Versión del ordenador',
            'updated_at': 'v2',
          }),
          200,
        );
      });
      final store = ProjectDraftStore(7);
      final c = ProjectEditorController(
        document: d,
        store: store,
        service: service,
      )..conflict = true;
      await c.reloadKeepingLocalCopy();
      expect(c.document.name, 'Versión del ordenador');
      expect(c.conflict, false);
      final backup = (await store.list())
          .where((d) => d.serverId == null)
          .single;
      expect(backup.name, 'Mis cambios pendientes');
      expect(backup.questions.single.data.containsKey('id'), false);
      expect(writes, 0);
      c.dispose();
    },
  );

  test(
    'local storage failure never reports saved or allows silent exit',
    () async {
      final c = ProjectEditorController(
        document: ProjectEditorDocument.create('Local', 'es'),
        store: _FailingStore(),
        service: api((_) => testResponse('{}', 500)),
      );
      c.update('name', 'Trabajo pendiente');
      expect(await c.close(), false);
      expect(c.state, ProjectSaveState.error);
      expect(c.localDurable, false);
      expect(c.document.name, 'Trabajo pendiente');
      c.dispose();
    },
  );

  test(
    'reordering during a save preserves newly assigned server IDs',
    () async {
      final d = existing();
      final extra = question();
      var version = 'v1';
      var writes = 0;
      final gate = Completer<void>();
      final payloads = <List<dynamic>>[];
      var serverQuestions = <Map<String, dynamic>>[];
      final service = api((request) async {
        if (request.url.path.contains('field_forms/')) {
          return testResponse(jsonEncode({'questions': serverQuestions}), 200);
        }
        if (request.method == 'GET') {
          return testResponse(
            jsonEncode({...d.data, 'updated_at': version}),
            200,
          );
        }
        writes++;
        final payload =
            (jsonDecode(request.body) as Map)['field_form']['questions']
                as List;
        payloads.add(payload);
        serverQuestions = [
          for (final (i, q) in payload.indexed)
            {...q as Map<String, dynamic>, 'id': q['id'] ?? 31 + i},
        ];
        if (writes == 1) await gate.future;
        version = 'v${writes + 1}';
        return testResponse(
          jsonEncode({...d.data, 'updated_at': version, 'field_form': 77}),
          200,
        );
      });
      final c = ProjectEditorController(
        document: d,
        store: ProjectDraftStore(7),
        service: service,
      );
      c.setQuestions([...d.questions, extra]);
      final saving = c.save();
      while (writes == 0) {
        await Future<void>.delayed(Duration.zero);
      }
      c.setQuestions([extra, d.questions.first]);
      gate.complete();
      await saving;
      expect(payloads.length, 2);
      expect(payloads.last.map((q) => q['id']), [32, 31]);
      expect(d.questions.map((q) => q.data['id']), [32, 31]);
      c.dispose();
    },
  );

  test(
    'one valid question is enough, without observations or organizations',
    () {
      final d = existing();
      expect(d.ready, true);
      expect(d.hasObservations, false);
      d.questions.clear();
      expect(d.formReady, false);
      d.questions.add(question());
      d.data['description'] = {'default': '<p>&nbsp;</p>'};
      expect(d.informationReady, false);
      d.data['name'] = 'x' * 201;
      expect(d.validName, false);
    },
  );

  test(
    'choice values, IDs, translations and unknown properties survive reordering',
    () {
      final q = question(id: 31);
      q.data['future_property'] = {'unit': 'm'};
      q.data['question_text'] = editorReplaceDefault(
        q.data['question_text'],
        'Nueva especie',
      );
      expect(q.data['question_text'], {'es': 'Nueva especie', 'en': 'Species'});
      final duplicate = q.copy(duplicate: true);
      expect(duplicate.data['id'], isNull);
      expect(duplicate.localKey, isNot(q.localKey));
      expect(duplicate.data['future_property'], {'unit': 'm'});
      final d = existing()..questions = [duplicate, q];
      final encoded = d.formJson()['questions'] as List;
      expect(encoded.last['id'], 31);
      expect(encoded.first['order'], 1);
      expect(encoded.last.containsKey('_editor_key'), false);
      expect(encoded.last['choices'][0]['value'], 'bird');
    },
  );

  test(
    'invalid or duplicate choice values cannot count as a valid question',
    () {
      final q = question();
      q.data['choices'] = [...q.choices, ...q.choices];
      expect(q.valid, false);
      q.data['choices'] = [];
      expect(q.valid, false);
      expect(ProjectQuestionType.values.length, 8);
    },
  );

  test(
    'publication locks structure even with zero observations or after unpublishing',
    () {
      final d = existing()..data['draft'] = false;
      expect(d.structureLocked, true);
      d.data['draft'] = true;
      d.data['published_at'] = '2026-11-22T12:00:00Z';
      expect(d.structureLocked, true);
    },
  );

  test(
    'local recovery is account scoped and never persists passwords',
    () async {
      final store = ProjectDraftStore(7);
      final d = ProjectEditorDocument.create('Proyecto local', 'es');
      d.data['raw_password'] = 'do-not-persist';
      d.data['is_private'] = true;
      d.questions.add(question());
      await store.save(d);
      final recovered = (await store.list()).single;
      expect(recovered.name, d.name);
      expect(recovered.questions.single.data['question_text']['en'], 'Species');
      expect(recovered.data.containsKey('raw_password'), false);
      expect(recovered.settingsReady, false);
      expect(await ProjectDraftStore(8).list(), isEmpty);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString('project_editor_v1_7_${d.localId}'),
        isNot(contains('do-not-persist')),
      );
    },
  );

  test(
    'new local drafts never use the unsafe server creation endpoint',
    () async {
      var requests = 0;
      final service = api((_) {
        requests++;
        return testResponse('{}', 500);
      });
      final d = existing()..serverId = null;
      final c = ProjectEditorController(
        document: d,
        store: ProjectDraftStore(7),
        service: service,
      );
      c.update('name', 'Un nombre');
      await c.save();
      expect(requests, 0);
      expect(c.state, ProjectSaveState.local);
      expect((await c.store.list()).single.name, 'Un nombre');
      await expectLater(service.save(d), throwsA(isA<ProjectEditorFailure>()));
      expect(requests, 0);
      c.dispose();
    },
  );

  test(
    'patch only sends changed values and never publication, map config or untouched form',
    () async {
      final requests = <Map<String, dynamic>>[];
      final d = existing();
      final service = api((request) {
        if (request.method == 'GET') {
          return testResponse(jsonEncode(d.data), 200);
        }
        requests.add(jsonDecode(request.body) as Map<String, dynamic>);
        return testResponse(jsonEncode({...d.data, 'updated_at': 'v2'}), 200);
      });
      final c = ProjectEditorController(
        document: d,
        store: ProjectDraftStore(7),
        service: service,
      );
      c.update('name', 'Nombre actualizado');
      await c.save();
      expect(requests.single, {'name': 'Nombre actualizado'});
      expect(c.state, ProjectSaveState.synced);
      expect(d.data['map_config'], {
        'layers': ['preserve'],
      });
      expect(d.dirty, isEmpty);
      expect(d.baseUpdatedAt, 'v2');
      c.dispose();
    },
  );

  test(
    'failed sync preserves local edits and does not report synchronized',
    () async {
      final d = existing();
      final service = api(
        (request) => request.method == 'GET'
            ? testResponse(jsonEncode(d.data), 200)
            : testResponse('{"detail":"Connection failed"}', 503),
      );
      final c = ProjectEditorController(
        document: d,
        store: ProjectDraftStore(7),
        service: service,
      );
      c.update('name', 'Pendiente');
      await c.save();
      expect(c.state, ProjectSaveState.error);
      expect(c.document.dirty, contains('name'));
      expect((await c.store.list()).single.name, 'Pendiente');
      expect(
        await c.close(),
        true,
      ); // Remote failure does not discard durable local changes.
      c.dispose();
    },
  );

  test('revoked permission and desktop conflict stop writes', () async {
    for (final conflict in [false, true]) {
      final d = existing();
      var writes = 0;
      final service = api((request) {
        if (request.method != 'GET') writes++;
        return testResponse(
          jsonEncode({
            ...d.data,
            'is_creator': conflict,
            'updated_at': conflict ? 'desktop-v2' : 'v1',
          }),
          200,
        );
      });
      final c = ProjectEditorController(
        document: d,
        store: ProjectDraftStore(7),
        service: service,
      );
      c.update('name', 'Edición local');
      await c.save();
      expect(writes, 0);
      expect(c.state, ProjectSaveState.error);
      expect(c.conflict, conflict);
      expect((await c.store.list()).single.name, 'Edición local');
      c.dispose();
    }
  });

  test(
    'in-flight saves are serialized and retain edits made during a request',
    () async {
      final gate = Completer<void>();
      final d = existing();
      var writes = 0;
      var concurrent = 0;
      var maxConcurrent = 0;
      var version = 'v1';
      final names = <String>[];
      final service = api((request) async {
        if (request.method == 'GET') {
          return testResponse(
            jsonEncode({...d.data, 'updated_at': version}),
            200,
          );
        }
        writes++;
        concurrent++;
        if (concurrent > maxConcurrent) maxConcurrent = concurrent;
        names.add((jsonDecode(request.body) as Map)['name'] as String);
        if (writes == 1) await gate.future;
        version = 'v${writes + 1}';
        concurrent--;
        return testResponse(
          jsonEncode({...d.data, 'updated_at': version}),
          200,
        );
      });
      final c = ProjectEditorController(
        document: d,
        store: ProjectDraftStore(7),
        service: service,
      );
      c.update('name', 'Primero');
      final saving = c.save();
      while (writes == 0) {
        await Future<void>.delayed(Duration.zero);
      }
      c.update('name', 'Último');
      final second = c.save();
      final third = c.save();
      gate.complete();
      await Future.wait([saving, second, third]);
      expect(maxConcurrent, 1);
      expect(names, ['Primero', 'Último']);
      expect(d.dirty, isEmpty);
      expect(c.state, ProjectSaveState.synced);
      expect((await c.store.list()).single.name, 'Último');
      c.dispose();
    },
  );

  test(
    'published projects cannot submit field changes through this service',
    () async {
      var requests = 0;
      final service = api((_) {
        requests++;
        return testResponse('{}', 200);
      });
      final d = existing();
      d.data['draft'] = false;
      d.dirty.add('field_form');
      await expectLater(service.save(d), throwsA(isA<ProjectEditorFailure>()));
      expect(requests, 0);
    },
  );
}

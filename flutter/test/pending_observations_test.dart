// What the app stores about an observation that it keeps on the phone, and what
// it does with it after each answer of the API.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/services/auth_service.dart';
import 'package:geonity/services/offline_service.dart';
import 'package:geonity/services/sync_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import 'installed_version.dart';

const clientUuid = '0b8f6f0e-3c55-4d0e-9a53-6c1f8f0f7a21';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// The failed attempts of the one observation on the phone.
  late int attempts;

  /// How many observations like that one are on the phone.
  late int kept;

  /// The photos of that observation, as the database stores them.
  late String imagePaths;

  /// The folder that the phone gives the app for its files.
  late Directory documents;

  /// What the app writes in the database.
  late List<MethodCall> writes;

  setUp(() {
    installAsInPubspec();
    SharedPreferences.setMockInitialValues({AuthService.keyStorageKey: 'a-token'});
    attempts = 0;
    kept = 1;
    imagePaths = '{}';
    documents = Directory.systemTemp.createTempSync();
    addTearDown(() => documents.deleteSync(recursive: true));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => documents.path);
    writes = [];
    databaseFactory = databaseFactorySqflitePlugin;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('com.tekartik.sqflite'), (call) async {
      final sql = (call.arguments is Map ? call.arguments['sql'] : null) as String? ?? '';
      switch (call.method) {
        case 'getDatabasesPath':
          return '/databases';
        case 'openDatabase':
          return 1;
        case 'query' when sql.contains('user_version'):
          return {
            'columns': ['user_version'],
            'rows': [[5]],
          };
        case 'query' when sql.contains('COUNT'):
          return {
            'columns': ['count'],
            'rows': [[1]],
          };
        case 'query':
          final row = {
            'id': 7,
            'field_form_id': 1,
            'project_id': 1,
            'latitude': 41.6,
            'longitude': -0.9,
            'data_json': '{}',
            'image_paths_json': imagePaths,
            'audio_paths_json': '{}',
            'created_at': '2026-11-03T09:30:00.000Z',
            'attempts': attempts,
            'client_uuid': clientUuid,
          };
          return {
            'columns': row.keys.toList(),
            'rows': [
              for (var i = 0; i < kept; i++) {...row, 'id': 7 + i}.values.toList(),
            ],
          };
        case 'insert' || 'update':
          writes.add(call);
          return 1;
      }
      return null;
    });
  });

  test('the date is in UTC, so the time zone of the phone does not change it', () async {
    final before = DateTime.now();
    await OfflineService().enqueueObservation(
      fieldFormId: 1,
      projectId: 1,
      latitude: 41.6,
      longitude: -0.9,
      data: {},
    );

    final stored = (writes.single.arguments['arguments'] as List)
        .whereType<String>()
        .map(DateTime.tryParse)
        .nonNulls
        .single;
    expect(stored.isUtc, isTrue);
    expect(stored.difference(before).inMinutes, 0);
  });

  test('each observation gets its own identifier', () async {
    for (var i = 0; i < 2; i++) {
      await OfflineService().enqueueObservation(
        fieldFormId: 1,
        projectId: 1,
        latitude: 41.6,
        longitude: -0.9,
        data: {},
      );
    }

    final identifiers = [
      for (final write in writes)
        (write.arguments['arguments'] as List)
            .whereType<String>()
            .where((value) => Uuid.isValidUUID(fromString: value))
            .single,
    ];
    expect(identifiers, hasLength(2));
    expect(identifiers.toSet(), hasLength(2));
  });

  group('sending the observation', () {
    /// Sends what is on the phone to an API that answers with [status]. Returns
    /// the bodies of the uploads.
    Future<List<String>> sync(int status) async {
      final uploads = <String>[];
      await http.runWithClient(
        () => SyncService().syncPendingObservations(),
        () => MockClient((request) async {
          uploads.add(request.body);
          return http.Response('{}', status);
        }),
      );
      return uploads;
    }

    test('uses the date it was made', () async {
      expect(await sync(201), [contains('2026-11-03T09:30:00.000Z')]);
    });

    test('includes its photo after iOS moved the folder of the app', () async {
      File('${documents.path}/offline_images/1/5_tree.jpg')
        ..createSync(recursive: true)
        ..writeAsStringSync('a photo');
      imagePaths = jsonEncode({
        '401': ['/before-the-update/Documents/offline_images/1/5_tree.jpg'],
      });

      expect(await sync(201), [contains('filename="5_tree.jpg"')]);
    });

    test('uses the same identifier in each attempt', () async {
      final uploads = [...await sync(503), ...await sync(201)];

      expect(uploads, hasLength(2));
      expect(uploads, everyElement(contains('name="client_uuid"\r\n\r\n$clientUuid\r\n')));
    });

    for (final (status, result, write) in [
      (201, 'deletes it from the phone', 'DELETE FROM pending_observations'),
      (403, 'counts one more failed attempt', 'SET attempts = attempts + 1'),
    ]) {
      test('$result after a $status', () async {
        await sync(status);

        expect(writes.single.arguments['sql'], contains(write));
        expect(writes.single.arguments['arguments'], [7]);
      });
    }

    for (final status in [401, 503]) {
      test('leaves it as it was after a $status', () async {
        expect(await sync(status), hasLength(1));
        expect(writes, isEmpty);
      });
    }

    for (final (status, uploads) in [(401, 1), (429, 1), (503, 2)]) {
      test('with two observations, a $status means $uploads upload(s)', () async {
        kept = 2;
        expect(await sync(status), hasLength(uploads));
        expect(writes, isEmpty);
      });
    }

    test('stops when somebody signs in who has not accepted the terms', () async {
      kept = 2;
      addTearDown(() => SyncService().setWaitsForTerms(false));
      var uploads = 0;
      await http.runWithClient(
        () => SyncService().syncPendingObservations(),
        () => MockClient((request) async {
          uploads++;
          await SyncService().setWaitsForTerms(true);
          return http.Response('{}', 503);
        }),
      );
      expect(uploads, 1);
    });

    test('skips it after five failed attempts', () async {
      attempts = 5;
      expect(await sync(201), isEmpty);
      expect(writes, isEmpty);
    });
  });
}

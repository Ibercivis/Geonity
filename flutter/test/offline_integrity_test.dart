import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:geonity/services/pending_observation_store.dart';
import 'package:geonity/services/observation_media_store.dart';
import 'package:geonity/services/observation_service.dart';
import 'package:geonity/services/sync_service.dart';

Map<String, dynamic> record(int id) => {
  'id': id,
  'field_form_id': 7,
  'project_id': 5,
  'latitude': 40.0,
  'longitude': -3.0,
  'created_at': '2026-01-02T11:00:00Z',
  'attempts': 0,
  'data_json': '{"12":"value"}',
  'image_paths_json': '{}',
  'audio_paths_json': '{}',
};

class Queue implements PendingObservationStore {
  final rows = <Map<String, dynamic>>[];
  Completer<void>? gate;
  int reads = 0, increments = 0;
  bool fail = false;
  @override
  Future<List<Map<String, dynamic>>> getPendingObservations() async {
    reads++;
    await gate?.future;
    if (fail) throw const FileSystemException('test_storage_error');
    return rows.toList();
  }

  @override
  Future<int> getPendingCount() async {
    if (fail) throw const FileSystemException('test_storage_error');
    return rows.length;
  }

  @override
  Future<void> incrementAttempts(int id) async {
    increments++;
  }

  @override
  Future<void> removePendingObservation(int id) async {
    rows.removeWhere((r) => r['id'] == id);
  }
}

class Uploader extends ObservationService {
  int uploads = 0;
  bool success = true;
  DateTime? sentTimestamp;
  String? pinnedSession;
  void Function()? afterUpload;
  @override
  Future<bool> createObservation({
    required int fieldFormId,
    required double latitude,
    required double longitude,
    required Map<String, dynamic> data,
    Map<String, List<File>>? images,
    Map<String, File>? audios,
    DateTime? timestamp,
    String? expectedSessionToken,
  }) async {
    uploads++;
    sentTimestamp = timestamp;
    pinnedSession = expectedSessionToken;
    afterUpload?.call();
    return success;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    '401 stops the batch without spending retries or losing queued work',
    () async {
      SharedPreferences.setMockInitialValues({'auth_key': 'test-session'});
      final queue = Queue()..rows.addAll([record(1), record(2)]);
      var uploads = 0;
      final client = MockClient((_) async {
        uploads++;
        return http.Response('{}', 401);
      });
      addTearDown(client.close);
      final sync = SyncService.withDependencies(
        store: queue,
        observations: ObservationService(client: client),
        sessionToken: () async => 'test-session',
      );
      await sync.syncPendingObservations();
      expect(uploads, 1);
      expect(queue.rows.length, 2);
      expect(queue.increments, 0);
      sync.dispose();
    },
  );
  test(
    'simultaneous sync triggers share the lock before reading the queue',
    () async {
      final queue = Queue()
        ..rows.add(record(1))
        ..gate = Completer<void>();
      final uploader = Uploader();
      final sync = SyncService.withDependencies(
        store: queue,
        observations: uploader,
        sessionToken: () async => 'test-session',
      );
      final first = sync.syncPendingObservations();
      final second = sync.syncPendingObservations();
      expect(identical(first, second), true);
      queue.gate!.complete();
      await Future.wait([first, second]);
      expect(queue.reads, 1);
      expect(uploader.uploads, 1);
      expect(queue.rows, isEmpty);
      expect(uploader.sentTimestamp, DateTime.utc(2026, 1, 2, 11));
      expect(uploader.pinnedSession, 'test-session');
      expect(sync.isSyncing, false);
      sync.dispose();
    },
  );
  for (final media in ['image', 'audio']) {
    test(
      'missing $media retains the whole queue entry without uploading',
      () async {
        final queue = Queue();
        final row = record(1);
        final dir = await Directory.systemTemp.createTemp('geonity-sync-test-');
        addTearDown(() => dir.delete(recursive: true));
        final missing = '${dir.path}/missing.bin';
        row[media == 'image'
            ? 'image_paths_json'
            : 'audio_paths_json'] = jsonEncode({
          '12': media == 'image' ? [missing] : missing,
        });
        queue.rows.add(row);
        final uploader = Uploader();
        final sync = SyncService.withDependencies(
          store: queue,
          observations: uploader,
          sessionToken: () async => 'test-session',
        );
        await sync.syncPendingObservations();
        expect(uploader.uploads, 0);
        expect(queue.rows.single, row);
        expect(queue.increments, 1);
        sync.dispose();
      },
    );
  }
  test(
    'failed upload retains the record; logout stops a remaining batch',
    () async {
      final queue = Queue()..rows.addAll([record(1), record(2)]);
      String? session = 'test-session';
      final uploader = Uploader()
        ..success = false
        ..afterUpload = () => session = null;
      final sync = SyncService.withDependencies(
        store: queue,
        observations: uploader,
        sessionToken: () async => session,
      );
      await sync.syncPendingObservations();
      expect(queue.rows.length, 2);
      expect(uploader.uploads, 1);
      expect(
        queue.increments,
        0,
      ); // A session change is not an invalid observation.
      await sync.syncPendingObservations();
      expect(uploader.uploads, 1);
      expect(sync.pendingCount, 2);
      sync.dispose();
    },
  );
  test(
    'database failure releases the lock and preserves the previous badge',
    () async {
      final queue = Queue()..rows.add(record(1));
      final sync = SyncService.withDependencies(
        store: queue,
        observations: Uploader(),
        sessionToken: () async => 'test-session',
      );
      await sync.refreshPendingCount();
      queue.fail = true;
      await sync.syncPendingObservations();
      expect(sync.pendingCount, 1);
      expect(sync.isSyncing, false);
      sync.dispose();
    },
  );
  test(
    'durable media copy preserves bytes and original; failures are explicit',
    () async {
      final dir = await Directory.systemTemp.createTemp('geonity-media-test-');
      addTearDown(() => dir.delete(recursive: true));
      final original = File('${dir.path}/original.bin');
      final bytes = List<int>.generate(20000, (i) => i % 256);
      await original.writeAsBytes(bytes);
      final target = Directory('${dir.path}/queue');
      final copied = await persistObservationMedia(original, target);
      expect(await copied.readAsBytes(), bytes);
      expect(await original.readAsBytes(), bytes);
      expect(copied.path.endsWith('.part'), false);
      await expectLater(
        persistObservationMedia(File('${dir.path}/absent.bin'), target),
        throwsA(isA<FileSystemException>()),
      );
      final empty = File('${dir.path}/empty.bin');
      await empty.writeAsBytes([]);
      await expectLater(
        persistObservationMedia(empty, target),
        throwsA(isA<FileSystemException>()),
      );
    },
  );
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'auth_service.dart';
import 'observation_service.dart';
import 'offline_service.dart';
import 'pending_observation_store.dart';

/// Serial synchronization; no attachment or queued record is silently discarded.
class SyncService extends ChangeNotifier with WidgetsBindingObserver {
  /// Opt-in build flag for diagnosing the real app without uploading field data.
  /// Normal builds keep synchronization enabled. Both entry points are guarded.
  static const synchronizationDisabled = bool.fromEnvironment(
    'GEONITY_DISABLE_SYNC',
    defaultValue: false,
  );
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal()
    : _offlineService = OfflineService(),
      _observationService = ObservationService(),
      _sessionToken = AuthService().getToken;

  @visibleForTesting
  SyncService.withDependencies({
    required PendingObservationStore store,
    required ObservationService observations,
    required Future<String?> Function() sessionToken,
  }) : _offlineService = store,
       _observationService = observations,
       _sessionToken = sessionToken;

  final PendingObservationStore _offlineService;
  final ObservationService _observationService;
  final Future<String?> Function() _sessionToken;
  Completer<void>? _syncLock;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _started = false;
  int _pendingCount = 0;
  bool get isSyncing => _syncLock != null;
  int get pendingCount => _pendingCount;

  void start() {
    if (synchronizationDisabled || kIsWeb || _started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      if (!results.contains(ConnectivityResult.none))
        unawaited(syncPendingObservations());
    });
    unawaited(syncPendingObservations());
  }

  void stop() {
    _started = false;
    unawaited(_connectivitySub?.cancel());
    _connectivitySub = null;
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed)
      unawaited(syncPendingObservations());
  }

  Future<void> refreshPendingCount() async {
    if (kIsWeb) return;
    try {
      final count = await _offlineService.getPendingCount();
      if (count != _pendingCount) {
        _pendingCount = count;
        notifyListeners();
      }
    } catch (error) {
      // Keep the previous badge; a database error is not a zero-sized queue.
      debugPrint('Pending count unavailable: ${error.runtimeType}');
    }
  }

  Future<void> syncPendingObservations() {
    if (synchronizationDisabled || kIsWeb) return Future.value();
    if (_syncLock != null) return _syncLock!.future;
    // Acquire BEFORE the first await, including before reading SQLite.
    final completed = Completer<void>();
    _syncLock = completed;
    notifyListeners();
    unawaited(_run(completed));
    return completed.future;
  }

  Future<void> _run(Completer<void> completed) async {
    try {
      final session = await _sessionToken();
      if (session == null || session.isEmpty) return;
      final pending = await _offlineService.getPendingObservations();
      for (final obs in pending) {
        // Do not continue a batch after logout/account switching.
        if (await _sessionToken() != session) break;
        if ((obs['attempts'] as int? ?? 0) >= 5) continue;
        final id = obs['id'] as int;
        try {
          final data = Map<String, dynamic>.from(
            jsonDecode(obs['data_json'] as String) as Map,
          );
          final rawImages =
              jsonDecode(obs['image_paths_json'] as String) as Map;
          final images = <String, List<File>>{};
          for (final entry in rawImages.entries) {
            final files = <File>[];
            for (final path in entry.value as List) {
              final file = File(path as String);
              if (!await file.exists() || await file.length() == 0) {
                throw const FileSystemException('missing_pending_media');
              }
              files.add(file);
            }
            if (files.isNotEmpty) images[entry.key as String] = files;
          }
          final rawAudios =
              jsonDecode(obs['audio_paths_json'] as String? ?? '{}') as Map;
          final audios = <String, File>{};
          for (final entry in rawAudios.entries) {
            final file = File(entry.value as String);
            if (!await file.exists() || await file.length() == 0) {
              throw const FileSystemException('missing_pending_media');
            }
            audios[entry.key as String] = file;
          }
          if (await _sessionToken() != session) break;
          final success = await _observationService.createObservation(
            fieldFormId: obs['field_form_id'] as int,
            latitude: (obs['latitude'] as num).toDouble(),
            longitude: (obs['longitude'] as num).toDouble(),
            data: data,
            images: images.isEmpty ? null : images,
            audios: audios.isEmpty ? null : audios,
            timestamp: DateTime.parse(obs['created_at'] as String),
            expectedSessionToken: session,
          );
          if (success) {
            await _offlineService.removePendingObservation(id);
          } else if (_observationService.lastUploadUnauthorized) {
            // Authentication is not a validation failure; retain all retries.
            break;
          } else if (await _sessionToken() == session) {
            await _offlineService.incrementAttempts(id);
          }
        } catch (error) {
          // Keep the entire row, including all original paths, for recovery.
          debugPrint('Pending observation retained: ${error.runtimeType}');
          await _offlineService.incrementAttempts(id);
        }
      }
    } catch (error) {
      debugPrint('Synchronization deferred: ${error.runtimeType}');
    } finally {
      await refreshPendingCount();
      _syncLock = null;
      completed.complete();
      notifyListeners();
    }
  }
}

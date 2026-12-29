import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';
import 'observation_service.dart';
import 'offline_service.dart';

/// Singleton service that auto-uploads pending offline observations
/// whenever connectivity is restored.
class SyncService extends ChangeNotifier with WidgetsBindingObserver {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  final _offlineService = OfflineService();
  final _observationService = ObservationService();

  // C3: Use a Completer-based lock to prevent concurrent sync runs.
  Completer<void>? _syncLock;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;

  int _pendingCount = 0;

  static const _waitsForTermsKey = 'waits_for_terms';
  bool _waitsForTerms = false;
  int _termsEpoch = 0;

  /// True from a sign-in until the app knows that the user has accepted the
  /// terms. Nothing is sent meanwhile, whatever asks for it. The phone stores it
  /// too, for [closedBeforeTerms].
  Future<void> setWaitsForTerms(bool waits) async {
    _termsEpoch++;
    _waitsForTerms = waits;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_waitsForTermsKey, waits);
  }

  /// Whether the last sign-in was still waiting for the user to accept the terms
  /// when the app closed. Also true after an update from a build that did not
  /// store it, so that the app asks the API once.
  Future<bool> closedBeforeTerms() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_waitsForTermsKey) ?? true;
  }

  /// Asks the API again, because the app may be waiting only for an answer that
  /// it did not get at the sign-in. Ends the wait if the user has accepted. An
  /// answer that arrives after another sign-in is about the earlier session, so
  /// it does not count.
  Future<bool> _termsAccepted() async {
    final epoch = _termsEpoch;
    final userInfo = await AuthService().getUserInfo();
    if (epoch != _termsEpoch) return false;
    if (userInfo?['terms_accepted_at'] == null) return false;
    await setWaitsForTerms(false);
    return true;
  }

  bool get isSyncing => _syncLock != null && !_syncLock!.isCompleted;
  int get pendingCount => _pendingCount;

  /// Call once from main() after app initialisation.
  void start() {
    if (kIsWeb) return;
    // C2: Register as a lifecycle observer so we sync on foreground resume.
    WidgetsBinding.instance.addObserver(this);

    // H6: Store the subscription so it can be cancelled by stop().
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      final isOnline = !results.contains(ConnectivityResult.none);
      if (isOnline) {
        syncPendingObservations();
      }
    });

    // Refresh badge count and try an initial sync
    refreshPendingCount();
    syncPendingObservations();
  }

  /// Cancel the connectivity listener and remove lifecycle observer.
  void stop() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
    WidgetsBinding.instance.removeObserver(this);
  }

  // C2: Trigger sync whenever the app returns to the foreground.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshPendingCount();
      syncPendingObservations();
    }
  }

  Future<void> refreshPendingCount() async {
    if (kIsWeb) return;
    final count = await _offlineService.getPendingCount();
    if (count != _pendingCount) {
      _pendingCount = count;
      notifyListeners();
    }
  }

  bool _syncAgain = false;

  /// Uploads every pending observation silently in the background.
  ///
  /// A run that started before a sign-in uses the old session. So with
  /// [afterSignIn], if one is still going, another run follows it.
  Future<void> syncPendingObservations({bool afterSignIn = false}) async {
    if (kIsWeb) return;
    if (_waitsForTerms && !await _termsAccepted()) return;
    // Take the lock before the next await. Otherwise two calls that overlap
    // both read the queue, and each observation is sent twice.
    if (isSyncing) {
      if (afterSignIn) _syncAgain = true;
      return;
    }
    _syncLock = Completer<void>();

    var pending = const <Map<String, dynamic>>[];
    int synced = 0;
    try {
      pending = await _offlineService.getPendingObservations();
      if (pending.isEmpty) return;
      notifyListeners();

      for (final obs in pending) {
        // Somebody may have signed in since this run started.
        if (_waitsForTerms) break;
        // M3: Skip observations that the API has refused too many times.
        final attempts = obs['attempts'] as int? ?? 0;
        if (attempts >= 5) {
          debugPrint('SyncService: skipping observation ${obs['id']} after $attempts failed attempts');
          continue;
        }

        try {
          final data =
              jsonDecode(obs['data_json'] as String) as Map<String, dynamic>;
          final imagePathsRaw =
              jsonDecode(obs['image_paths_json'] as String) as Map<String, dynamic>;

          // Rebuild File references, skip any that were deleted
          final images = <String, List<File>>{};
          for (final entry in imagePathsRaw.entries) {
            final paths = (entry.value as List).cast<String>();
            final files =
                paths.map((p) => File(p)).where((f) => f.existsSync()).toList();
            if (files.isNotEmpty) {
              images[entry.key] = files;
            }
          }

          final audioPathsRaw =
              jsonDecode((obs['audio_paths_json'] as String?) ?? '{}')
                  as Map<String, dynamic>;
          final audios = <String, File>{};
          for (final entry in audioPathsRaw.entries) {
            final f = File(entry.value as String);
            if (f.existsSync()) audios[entry.key] = f;
          }

          final result = await _observationService.uploadObservation(
            fieldFormId: obs['field_form_id'] as int,
            latitude: obs['latitude'] as double,
            longitude: obs['longitude'] as double,
            data: data,
            images: images.isEmpty ? null : images,
            audios: audios.isEmpty ? null : audios,
            recordedAt: DateTime.parse(obs['created_at'] as String),
            clientUuid: obs['client_uuid'] as String?,
          );

          switch (result) {
            case UploadResult.sent:
              await _offlineService.removePendingObservation(obs['id'] as int);
              synced++;
            case UploadResult.refused:
              await _offlineService.incrementAttempts(obs['id'] as int);
            case UploadResult.tryLater:
              break;
            case UploadResult.stopSync:
              return;
          }
        } catch (e) {
          debugPrint('Error syncing observation ${obs['id']}: $e');
          await _offlineService.incrementAttempts(obs['id'] as int);
        }
      }
    } finally {
      _syncLock!.complete();
      await refreshPendingCount();
      debugPrint('SyncService: synced $synced / ${pending.length} pending observations');
      notifyListeners();
      if (_syncAgain) {
        _syncAgain = false;
        await syncPendingObservations();
      }
    }
  }
}

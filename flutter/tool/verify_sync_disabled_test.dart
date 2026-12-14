// flutter test --dart-define=GEONITY_DISABLE_SYNC=true tool/verify_sync_disabled_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:geonity/services/pending_observation_store.dart';
import 'package:geonity/services/observation_service.dart';
import 'package:geonity/services/sync_service.dart';

class _UnreadDiagnosticStore implements PendingObservationStore {
  int reads = 0;
  @override
  Future<List<Map<String, dynamic>>> getPendingObservations() async {
    reads++;
    return [];
  }

  @override
  Future<int> getPendingCount() async => 0;
  @override
  Future<void> incrementAttempts(int id) async =>
      throw StateError('No diagnostic writes');
  @override
  Future<void> removePendingObservation(int id) async =>
      throw StateError('No diagnostic writes');
}

void main() {
  testWidgets(
    'diagnostic build disables both startup and explicit synchronization',
    (tester) async {
      expect(SyncService.synchronizationDisabled, true);
      final store = _UnreadDiagnosticStore();
      var sessionReads = 0;
      // This opt-in flutter_test harness lives in tool/ to avoid requiring the
      // diagnostic build flag in the normal test suite.
      // ignore: invalid_use_of_visible_for_testing_member
      final sync = SyncService.withDependencies(
        store: store,
        observations: ObservationService(),
        sessionToken: () async {
          sessionReads++;
          return null;
        },
      );
      sync.start();
      await sync.syncPendingObservations();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(sessionReads, 0);
      expect(store.reads, 0);
      expect(sync.isSyncing, false);
      sync.stop();
      sync.dispose();
    },
  );
}

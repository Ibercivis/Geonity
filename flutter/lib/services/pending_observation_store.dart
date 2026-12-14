/// The queue contract used by synchronization, separate from SQLite and UI.
abstract interface class PendingObservationStore {
  Future<List<Map<String, dynamic>>> getPendingObservations();
  Future<int> getPendingCount();
  Future<void> removePendingObservation(int id);
  Future<void> incrementAttempts(int id);
}

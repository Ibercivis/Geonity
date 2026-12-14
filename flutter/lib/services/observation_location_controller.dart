import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

enum ObservationLocationStatus {
  searching,
  available,
  stale,
  denied,
  disabled,
  unavailable,
}

/// Immutable candidate/snapshot. Metadata stays local; the API contract is unchanged.
class ObservationLocationSelection {
  final double latitude;
  final double longitude;
  final bool manual;
  final Position? fix;
  final DateTime? confirmedAt;
  bool get confirmed => confirmedAt != null;
  const ObservationLocationSelection(
    this.latitude,
    this.longitude, {
    this.manual = false,
    this.fix,
    this.confirmedAt,
  });

  ObservationLocationSelection confirmedCopy(DateTime at) =>
      ObservationLocationSelection(
        latitude,
        longitude,
        manual: manual,
        fix: manual ? null : fix,
        confirmedAt: at,
      );
}

abstract class ObservationPositionSource {
  Future<bool> enabled();
  Future<LocationPermission> permission();
  Future<LocationPermission> requestPermission();
  Stream<Position> positions();
}

class DeviceObservationPositionSource implements ObservationPositionSource {
  @override
  Future<bool> enabled() => Geolocator.isLocationServiceEnabled();
  @override
  Future<LocationPermission> permission() => Geolocator.checkPermission();
  @override
  Future<LocationPermission> requestPermission() =>
      Geolocator.requestPermission();
  @override
  Stream<Position> positions() => Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 0,
    ),
  );
}

/// A single foreground subscription, coalesced to at most one visual update/sec.
/// Manual coordinates survive later GPS fixes, permission failures and pauses.
class ObservationLocationController extends ChangeNotifier {
  static const goodAccuracyMeters = 10.0;
  static const fairAccuracyMeters = 30.0;
  static const staleAfter = Duration(seconds: 30);
  final ObservationPositionSource source;
  final DateTime Function() now;
  ObservationLocationSelection _selection;
  ObservationLocationSelection? _confirmedSelection;
  ObservationLocationSelection get selection =>
      _confirmedSelection ?? _selection;
  ObservationLocationSelection? get confirmedSelection => _confirmedSelection;
  Position? latestFix;
  ObservationLocationStatus status = ObservationLocationStatus.searching;
  StreamSubscription<Position>? _subscription;
  Timer? _timer;
  Position? _pending;
  int _generation = 0;
  bool _disposed = false;
  bool _running = false;
  bool _awaitingGps = false;
  bool _followGps;
  int cameraRevision = 0;

  ObservationLocationController({
    required ObservationLocationSelection selection,
    bool editing = false,
    ObservationPositionSource? source,
    DateTime Function()? now,
  }) : _selection = selection,
       _confirmedSelection = !editing && selection.confirmed ? selection : null,
       _followGps = !selection.manual && !selection.confirmed,
       source = source ?? DeviceObservationPositionSource(),
       now = now ?? DateTime.now {
    latestFix = selection.fix;
    if (latestFix != null) status = _fixStatus();
  }

  bool get manual => selection.manual;
  bool get confirmed => selection.confirmed;
  bool get fresh =>
      status == ObservationLocationStatus.available && latestFix != null;
  double? get accuracy {
    final fix = selection.fix;
    if (manual ||
        fix == null ||
        (!confirmed && now().difference(fix.timestamp) > staleAfter))
      return null;
    if (fix.latitude != selection.latitude ||
        fix.longitude != selection.longitude)
      return null;
    return fix.accuracy.isFinite && fix.accuracy > 0 ? fix.accuracy : null;
  }

  ObservationLocationStatus _fixStatus() => latestFix == null
      ? ObservationLocationStatus.searching
      : now().difference(latestFix!.timestamp) > staleAfter
      ? ObservationLocationStatus.stale
      : ObservationLocationStatus.available;

  Future<void> start({bool requestPermission = false}) async {
    if (_disposed || _running) return;
    _running = true;
    final generation = ++_generation;
    _timer?.cancel();
    try {
      await _subscription?.cancel();
      if (!_valid(generation)) return;
      if (!await source.enabled()) {
        if (_valid(generation)) {
          _setStatus(ObservationLocationStatus.disabled);
          _running = false;
        }
        return;
      }
      if (!_valid(generation)) return;
      var permission = await source.permission();
      if (permission == LocationPermission.denied && requestPermission)
        permission = await source.requestPermission();
      if (!_valid(generation)) return;
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        _setStatus(ObservationLocationStatus.denied);
        _running = false;
        return;
      }
      _setStatus(_fixStatus());
      _subscription = source.positions().listen(
        (fix) {
          if (!_valid(generation) ||
              !fix.latitude.isFinite ||
              !fix.longitude.isFinite ||
              fix.latitude.abs() > 90 ||
              fix.longitude.abs() > 180)
            return;
          if (latestFix != null && fix.timestamp.isBefore(latestFix!.timestamp))
            return;
          if (_pending == null || !fix.timestamp.isBefore(_pending!.timestamp))
            _pending = fix;
        },
        onError: (Object error) {
          if (!_valid(generation)) return;
          _pending = null;
          if (_valid(generation))
            _setStatus(
              error is LocationServiceDisabledException
                  ? ObservationLocationStatus.disabled
                  : error is PermissionDeniedException
                  ? ObservationLocationStatus.denied
                  : ObservationLocationStatus.unavailable,
            );
        },
        onDone: () {
          if (_valid(generation)) {
            refresh();
            _running = false;
            _timer?.cancel();
            _setStatus(ObservationLocationStatus.unavailable);
          }
        },
      );
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => refresh());
    } catch (_) {
      if (_valid(generation)) {
        _running = false;
        _setStatus(ObservationLocationStatus.unavailable);
      }
    }
  }

  bool _valid(int generation) => !_disposed && generation == _generation;
  void _setStatus(ObservationLocationStatus value) {
    if (_disposed || status == value) return;
    status = value;
    notifyListeners();
  }

  @visibleForTesting
  void refresh() {
    if (_disposed) return;
    final fix = _pending;
    _pending = null;
    if (fix != null) {
      latestFix = fix;
      status = _fixStatus();
      if (_confirmedSelection == null &&
          (_followGps || (_awaitingGps && fresh))) {
        _selection = ObservationLocationSelection(
          fix.latitude,
          fix.longitude,
          fix: fix,
        );
        _awaitingGps = false;
        _followGps = true;
      }
      notifyListeners();
    } else if (status == ObservationLocationStatus.available &&
        _fixStatus() == ObservationLocationStatus.stale) {
      _setStatus(ObservationLocationStatus.stale);
    }
  }

  void selectManual(double latitude, double longitude) {
    if (_disposed) return;
    if (_confirmedSelection != null) return;
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude.abs() > 90 ||
        longitude.abs() > 180)
      return;
    _awaitingGps = false;
    _followGps = false;
    cameraRevision++;
    _selection = ObservationLocationSelection(
      latitude,
      longitude,
      manual: true,
    );
    notifyListeners();
  }

  Future<void> recenter() async {
    if (_disposed) return;
    // A form's confirmed snapshot can only be replaced by an editor result.
    if (_confirmedSelection != null) return;
    refresh();
    if (fresh) {
      _awaitingGps = false;
      cameraRevision++;
      _followGps = true;
      _selection = ObservationLocationSelection(
        latestFix!.latitude,
        latestFix!.longitude,
        fix: latestFix,
      );
      notifyListeners();
    } else {
      // Retain a manual point until an actual fresh fix has arrived.
      _awaitingGps = true;
      await pause();
      await start(requestPermission: true);
    }
  }

  void useSelection(ObservationLocationSelection value) {
    if (_disposed) return;
    _awaitingGps = false;
    cameraRevision++;
    _followGps = false;
    _confirmedSelection = value.confirmedCopy(value.confirmedAt ?? now());
    _selection = _confirmedSelection!;
    status = _fixStatus();
    notifyListeners();
  }

  ObservationLocationSelection confirm() {
    // Do not consume a queued fix here: confirm exactly the displayed candidate.
    useSelection(selection);
    return _confirmedSelection!;
  }

  Future<void> pause() async {
    ++_generation;
    _running = false;
    _timer?.cancel();
    _timer = null;
    _pending = null;
    final subscription = _subscription;
    _subscription = null;
    try {
      await subscription?.cancel();
    } catch (_) {
      /* Selection remains intact; old callbacks are invalidated. */
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(pause());
    super.dispose();
  }
}

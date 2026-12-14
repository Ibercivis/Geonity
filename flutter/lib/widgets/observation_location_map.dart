import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mb;
import '../l10n/app_localizations.dart';
import '../services/observation_location_controller.dart';
import '../theme/app_icons.dart';

typedef ObservationMapBuilder =
    Widget Function(
      BuildContext context,
      ObservationLocationController location,
      bool satellite,
    );

String observationLocationLabel(
  BuildContext context,
  ObservationLocationController controller,
) {
  final l = AppLocalizations.of(context)!;
  if (controller.confirmed) {
    if (controller.manual) return l.observationLocationManualConfirmed;
    if (controller.accuracy != null)
      return l.observationConfirmedAccuracy(controller.accuracy!.ceil());
    return l.observationLocationConfirmed;
  }
  if (controller.manual) return l.observationLocationManual;
  return switch (controller.status) {
    ObservationLocationStatus.searching => l.observationGpsSearching,
    ObservationLocationStatus.stale => l.observationGpsStale,
    ObservationLocationStatus.denied => l.locationPermissionDenied,
    ObservationLocationStatus.disabled => l.locationServicesDisabled,
    ObservationLocationStatus.unavailable => l.observationGpsUnavailable,
    ObservationLocationStatus.available =>
      controller.accuracy == null
          ? l.observationGpsUnknown
          : l.observationGpsAccuracy(controller.accuracy!.ceil()),
  };
}

class ObservationAccuracyBadge extends StatelessWidget {
  final ObservationLocationController controller;
  const ObservationAccuracyBadge({super.key, required this.controller});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final l = AppLocalizations.of(context)!;
      final accuracy = controller.accuracy;
      final colors = Theme.of(context).colorScheme;
      final good =
          accuracy != null &&
          accuracy <= ObservationLocationController.goodAccuracyMeters;
      final fair =
          accuracy != null &&
          accuracy <= ObservationLocationController.fairAccuracyMeters;
      final color = controller.confirmed
          ? (Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF85DEA4)
                : const Color(0xFF21713A))
          : accuracy == null
          ? colors.primary
          : good
          ? (Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF85DEA4)
                : const Color(0xFF21713A))
          : fair
          ? (Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFFFFD17A)
                : const Color(0xFF865600))
          : colors.error;
      final label = controller.confirmed && !controller.manual
          ? l.observationLocationConfirmed
          : observationLocationLabel(context, controller);
      final quality = accuracy == null || controller.confirmed
          ? ''
          : ' · ${good
                ? l.observationGpsGood
                : fair
                ? l.observationGpsFair
                : l.observationGpsLow}';
      return Tooltip(
        message: controller.confirmed
            ? '${observationLocationLabel(context, controller)}. ${l.observationConfirmedHint}'
            : l.observationGpsDisclaimer,
        child: Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  controller.confirmed
                      ? AppIcons.confirmed
                      : controller.manual
                      ? AppIcons.location
                      : AppIcons.locate,
                  size: 17,
                  color: color,
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    '$label$quality',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class ObservationMapControl extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  const ObservationMapControl({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    elevation: 1,
    borderRadius: BorderRadius.circular(14),
    child: IconButton(
      onPressed: onPressed,
      tooltip: label,
      icon: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 23),
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    ),
  );
}

/// Native map only. Selection and GPS state live outside its platform view.
class ObservationSelectionMap extends StatefulWidget {
  final ObservationLocationController location;
  final bool satellite;
  final EdgeInsets cameraPadding;
  const ObservationSelectionMap({
    super.key,
    required this.location,
    required this.satellite,
    this.cameraPadding = EdgeInsets.zero,
  });
  @override
  State<ObservationSelectionMap> createState() =>
      _ObservationSelectionMapState();
}

class _ObservationSelectionMapState extends State<ObservationSelectionMap> {
  mb.MapboxMap? _map;
  mb.CircleAnnotationManager? _manager;
  mb.CircleAnnotation? _marker;
  Future<void>? _updating;
  bool _dirty = false;
  bool _ready = false;
  int _epoch = 0;
  String? _style;
  double? _lastLatitude;
  double? _lastLongitude;
  int _lastCameraRevision = -1;
  EdgeInsets? _lastPadding;
  mb.MbxEdgeInsets get _cameraPadding => mb.MbxEdgeInsets(
    top: widget.cameraPadding.top,
    left: widget.cameraPadding.left,
    bottom: widget.cameraPadding.bottom,
    right: widget.cameraPadding.right,
  );
  String _styleUri() => widget.satellite
      ? mb.MapboxStyles.SATELLITE_STREETS
      : Theme.of(context).brightness == Brightness.dark
      ? mb.MapboxStyles.DARK
      : mb.MapboxStyles.MAPBOX_STREETS;
  @override
  void initState() {
    super.initState();
    widget.location.addListener(_locationChanged);
  }

  @override
  void didUpdateWidget(covariant ObservationSelectionMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.location != widget.location) {
      oldWidget.location.removeListener(_locationChanged);
      widget.location.addListener(_locationChanged);
    }
    final style = _styleUri();
    if (_map != null && _style != style) {
      _style = style;
      _ready = false;
      _epoch++;
      _manager = null;
      _marker = null;
      unawaited(_loadStyle(style));
    }
    if (oldWidget.cameraPadding != widget.cameraPadding) {
      _locationChanged();
      unawaited(_placeOrnaments());
    }
  }

  Future<void> _placeOrnaments() async {
    final map = _map;
    if (map == null) return;
    final bottom = widget.cameraPadding.bottom + 8;
    try {
      await map.logo.updateSettings(
        mb.LogoSettings(marginBottom: bottom, marginLeft: 12),
      );
      await map.attribution.updateSettings(
        mb.AttributionSettings(marginBottom: bottom, marginLeft: 104),
      );
    } catch (_) {
      /* The native view may already be disposing. */
    }
  }

  Future<void> _loadStyle(String style) async {
    try {
      await _map?.loadStyleURI(style);
    } catch (_) {
      /* Native map retains its current view; no data is changed. */
    }
  }

  void _locationChanged() {
    _dirty = true;
    if (_map != null && _ready && _updating == null) {
      _updating = _update().whenComplete(() {
        _updating = null;
        if (mounted && _dirty && _ready) _locationChanged();
      });
    }
  }

  Future<void> _update() async {
    final map = _map;
    final epoch = _epoch;
    if (map == null || !_ready) return;
    try {
      while (mounted && _ready && epoch == _epoch && _dirty) {
        _dirty = false;
        final selected = widget.location.selection;
        if (_marker != null &&
            _lastLatitude == selected.latitude &&
            _lastLongitude == selected.longitude &&
            _lastCameraRevision == widget.location.cameraRevision &&
            _lastPadding == widget.cameraPadding)
          continue;
        final geometry = mb.Point(
          coordinates: mb.Position(selected.longitude, selected.latitude),
        );
        final manager =
            _manager ?? await map.annotations.createCircleAnnotationManager();
        if (!mounted || epoch != _epoch) return;
        _manager = manager;
        if (_marker == null) {
          final marker = await manager.create(
            mb.CircleAnnotationOptions(
              geometry: geometry,
              circleColor: const Color(0xFF2563EB).toARGB32(),
              circleRadius: 9,
              circleStrokeColor: Colors.white.toARGB32(),
              circleStrokeWidth: 3,
            ),
          );
          if (!mounted || epoch != _epoch) return;
          _marker = marker;
        } else {
          _marker!.geometry = geometry;
          await _manager!.update(_marker!);
        }
        if (!mounted || epoch != _epoch) return;
        await map.setCamera(
          mb.CameraOptions(center: geometry, padding: _cameraPadding),
        );
        _lastLatitude = selected.latitude;
        _lastLongitude = selected.longitude;
        _lastCameraRevision = widget.location.cameraRevision;
        _lastPadding = widget.cameraPadding;
      }
    } catch (_) {
      _dirty = mounted && epoch != _epoch && _ready;
    }
  }

  @override
  void dispose() {
    widget.location.removeListener(_locationChanged);
    _epoch++;
    _ready = false;
    _map = null;
    _manager = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _style ??= _styleUri();
    final selected = widget.location.selection;
    return mb.MapWidget(
      styleUri: _style!,
      cameraOptions: mb.CameraOptions(
        padding: _cameraPadding,
        center: mb.Point(
          coordinates: mb.Position(selected.longitude, selected.latitude),
        ),
        zoom: 16,
      ),
      onMapCreated: (map) {
        if (!mounted) return;
        _map = map;
        unawaited(_placeOrnaments());
        if (_ready) _locationChanged();
        unawaited(
          map.scaleBar.updateSettings(mb.ScaleBarSettings(enabled: false)),
        );
      },
      onStyleLoadedListener: (_) {
        if (!mounted) return;
        _epoch++;
        _manager = null;
        _marker = null;
        _ready = true;
        _locationChanged();
      },
      onTapListener: (tap) {
        if (mounted)
          widget.location.selectManual(
            tap.point.coordinates.lat.toDouble(),
            tap.point.coordinates.lng.toDouble(),
          );
      },
    );
  }
}

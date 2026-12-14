import '../theme/screen_insets.dart';
import '../theme/app_icons.dart';
import '../widgets/map_context_header.dart';
import '../services/project_map_preferences.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' hide Size;
import 'package:geolocator/geolocator.dart' as geo;
import 'package:provider/provider.dart';
import '../models/observation.dart';
import '../models/map_observation_data.dart';
import '../utils/thumbnail_decode.dart';
import '../widgets/audio_player_tile.dart';
import 'package:audioplayers/audioplayers.dart';
import '../utils/multilingual_utils.dart';
import '../models/field_form.dart';
import '../theme/map_point_style.dart';
import '../models/observation_field.dart';
import '../l10n/app_localizations.dart';
import '../services/connection_helper.dart';
import '../services/observation_service.dart';
import '../services/offline_service.dart';
import '../services/project_service.dart';
import '../services/sync_service.dart';
import 'add_observation_screen.dart';

class MapScreen extends StatefulWidget {
  final int projectId;
  final String projectName;
  final String? postObservationMessage;
  final bool showPostMessage;
  final bool isPrivate;
  final bool isMember;
  final bool isFinished;

  /// Optional Home shortcut; the normal map and observation flow is unchanged.
  final bool startWithObservation;

  const MapScreen({
    super.key,
    required this.projectId,
    required this.projectName,
    this.postObservationMessage,
    this.showPostMessage = true,
    this.isPrivate = false,
    this.isMember = false,
    this.isFinished = false,
    this.startWithObservation = false,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  bool _initialObservationOpened = false;

  void _openRequestedObservation() {
    if (!mounted ||
        !widget.startWithObservation ||
        _initialObservationOpened ||
        widget.isFinished ||
        _fieldForm == null) {
      return;
    }
    _initialObservationOpened = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _addObservationWithCurrentLocation();
    });
  }

  final _observationService = ObservationService();
  final _offlineService = OfflineService();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  MapObservationData _allMapData = MapObservationData([]);
  List<Observation> get _observations => _allMapData.observations;
  set _observations(List<Observation> value) => _allMapData =
      MapObservationData(value, knownOwnIds: _myMapData.byId.keys.toSet());
  FieldForm? _fieldForm;
  Map<String, ObservationField> _fieldsById = {};
  bool _isLoading = true;
  bool _isOfflineMode = false;
  MapboxMap? _mapboxMap;
  bool _styleLoaded = false;
  ProjectBasemap _basemap = ProjectBasemap.light;
  bool get _isSatelliteView => _basemap == ProjectBasemap.satellite;
  String? _postObservationMessage;
  bool _isFuzzy = false;
  HexMapData? _hexData;
  String? get _hexGeoJson => _hexData?.polygons;
  String? _renderedMode;
  String? _renderedPayload;
  bool _needsSourceCleanup = false;
  int? _selectedObservationId;
  int _styleEpoch = 0;
  int _hexRequestEpoch = 0;
  Future<void>? _mapLoad;
  final _hexRequests = <int, Future<HexMapData>>{};
  int _totalCount = 0;
  bool _showOnlyMine = false;
  MapObservationData _myMapData = MapObservationData([]);
  set _myObservations(List<Observation> value) {
    final ownIds = value.map((o) => o.id).toSet();
    _myMapData = MapObservationData(value, knownOwnIds: ownIds);
    _allMapData = MapObservationData(_observations, knownOwnIds: ownIds);
  }

  MapObservationData get _activeMapData =>
      _showOnlyMine ? _myMapData : _allMapData;
  bool _myObservationsLoaded = false;
  int? _lastHexFieldFormId;
  int _lastHexH3Resolution = -1;
  Timer? _hexDebounce;
  bool _markersUpdating = false;
  bool _markersPending = false;
  bool _isLoadingObservation = false;
  bool _handlingTap = false;
  bool _passwordValidated = false;

  @override
  void initState() {
    super.initState();
    _postObservationMessage = widget.postObservationMessage;
    if (widget.isPrivate && !widget.isMember) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _showPasswordDialog(),
      );
    } else {
      _primeMap().then((_) => _openRequestedObservation());
    }
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      final isOnline = !results.contains(ConnectivityResult.none);
      if (isOnline && _isOfflineMode) {
        _loadMapData();
      }
    });
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    _hexDebounce?.cancel();
    _hexRequestEpoch++;
    _styleEpoch++;
    _mapboxMap = null;
    _styleLoaded = false;
    super.dispose();
  }

  Future<void> _showPasswordDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    bool obscure = true;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Row(
            children: [
              const Icon(AppIcons.privateProject, color: Colors.red),
              const SizedBox(width: 8),
              Text(l10n.privateProject),
            ],
          ),
          content: TextField(
            controller: controller,
            obscureText: obscure,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.loginPasswordLabel,
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(
                  obscure ? AppIcons.passwordVisible : AppIcons.passwordHidden,
                ),
                onPressed: () => setS(() => obscure = !obscure),
              ),
            ),
            onSubmitted: (_) => Navigator.pop(ctx, true),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.accept),
            ),
          ],
        ),
      ),
    );

    if (!mounted) {
      controller.dispose();
      return;
    }

    if (confirmed != true) {
      controller.dispose();
      Navigator.pop(context);
      return;
    }

    final valid = await ProjectService().validatePassword(
      widget.projectId,
      controller.text,
    );

    controller.dispose();

    if (!mounted) return;

    if (valid) {
      _passwordValidated = true;
      _primeMap().then((_) => _openRequestedObservation());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.projectPasswordWrong),
          backgroundColor: Colors.red,
        ),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _loadMapData() {
    if (_mapLoad != null) return _mapLoad!;
    _hexRequestEpoch++;
    _hexDebounce?.cancel();
    final operation = _loadMapDataInternal().catchError((Object error) {
      debugPrint('Map loading failed: ${error.runtimeType}');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.projectLoadError),
            action: SnackBarAction(
              label: AppLocalizations.of(context)!.retry,
              onPressed: _loadMapData,
            ),
          ),
        );
      }
    });
    final completed = operation.whenComplete(() => _mapLoad = null);
    _mapLoad = completed;
    return completed;
  }

  Future<void> _loadMapDataInternal() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    final isOnline = await ConnectionHelper.hasInternetConnection();

    if (isOnline) {
      // ── Online: load from API ──────────────────────────────────────────────
      try {
        final project = await _observationService.getProject(widget.projectId);

        if (project != null && project.fieldFormId != null) {
          final fieldFormId = project.fieldFormId!;
          debugPrint(
            '[MapScreen] project.fuzzy=${project.fuzzy}  project.fuzzyResolution=${project.fuzzyResolution}  fieldFormId=$fieldFormId',
          );

          if (project.fuzzy) {
            // ── Fuzzy mode: fetch hex GeoJSON + mis observaciones ─────────────
            const initialZoom = 6; // matches the map's starting zoom
            final results = await Future.wait([
              _observationService.getFieldFormQuestions(fieldFormId),
              _observationService.getHexObservations(
                fieldFormId,
                zoom: initialZoom,
              ),
              _observationService.getMyObservationsForFieldForm(fieldFormId),
            ]);
            final questions = results[0] as List<ObservationField>;
            final hexGeoJson = results[1] as String;
            final myObs = results[2] as List<Observation>;

            final hexData = await prepareHexMapData(hexGeoJson);

            if (!mounted) return;
            setState(() {
              _fieldForm = FieldForm(
                id: fieldFormId,
                name: '',
                projectId: widget.projectId,
              );
              _fieldsById = {
                for (final field in questions) field.id.toString(): field,
              };
              _isFuzzy = true;
              _hexData = hexData;
              _totalCount = hexData.total;
              _observations = [];
              _myObservations = myObs;
              _myObservationsLoaded = true;
              _showOnlyMine = false;
              _isOfflineMode = false;
              _isLoading = false;
              _lastHexFieldFormId = fieldFormId;
              _lastHexH3Resolution = _zoomToH3Resolution(
                initialZoom.toDouble(),
              );
            });
          } else {
            // ── Normal mode: puntos ligeros del mapa ──────────────────────────
            final results = await Future.wait([
              _observationService.getFieldFormQuestions(fieldFormId),
              _observationService.getMapObservations(fieldFormId),
              _offlineService.getPendingObservations(),
            ]);
            final questions = results[0] as List<ObservationField>;
            final observations = results[1] as List<Observation>;

            // Also append any locally-pending observations not yet synced
            final allPending = results[2] as List<Map<String, dynamic>>;
            final pendingObs = allPending
                .where((row) => row['project_id'] == widget.projectId)
                .map(_pendingRowToObservation)
                .toList();

            if (!mounted) return;
            setState(() {
              _fieldForm = FieldForm(
                id: fieldFormId,
                name: '',
                projectId: widget.projectId,
              );
              _fieldsById = {
                for (final field in questions) field.id.toString(): field,
              };
              _isFuzzy = false;
              _observations = [...observations, ...pendingObs];
              _totalCount = _observations.length;
              _myObservations = [];
              _myObservationsLoaded = false;
              _showOnlyMine = false;
              _isOfflineMode = false;
              _isLoading = false;
            });
          }

          if (_mapboxMap != null && _styleLoaded) await _addMarkersToMap();
          return;
        }
      } catch (e) {
        debugPrint('Error loading map data online: $e');
      }
    }

    // ── Offline fallback: load from local SQLite ───────────────────────────
    final offlineProject = await _offlineService.getOfflineProject(
      widget.projectId,
    );
    if (!mounted) return;
    if (offlineProject != null) {
      final fieldFormId = offlineProject['field_form_id'] as int;
      final fields = await _offlineService.getOfflineFields(widget.projectId);

      // Load pending observations queued for this project
      final allPending = await _offlineService.getPendingObservations();
      final pendingObs = allPending
          .where((row) => row['project_id'] == widget.projectId)
          .map(_pendingRowToObservation)
          .toList();

      if (!mounted) return;
      setState(() {
        _fieldForm = FieldForm(
          id: fieldFormId,
          name: '',
          projectId: widget.projectId,
        );
        _fieldsById = {for (var f in fields) f.id.toString(): f};
        _isFuzzy = false;
        _observations = pendingObs;
        _totalCount = pendingObs.length;
        _myObservations = [];
        _myObservationsLoaded = false;
        _showOnlyMine = false;
        _isOfflineMode = true;
        _isLoading = false;
        final msg = localizedText(offlineProject['post_observation_message']);
        if (msg.isNotEmpty) {
          _postObservationMessage = msg;
        }
      });

      if (_mapboxMap != null) await _addMarkersToMap();
    } else {
      setState(() => _isLoading = false);
    }
  }

  /// Converts a SQLite pending_observations row into an [Observation].
  Observation _pendingRowToObservation(Map<String, dynamic> row) {
    final imagePathsMap = Map<String, dynamic>.from(
      jsonDecode(row['image_paths_json'] as String) as Map,
    );
    // Flatten all local image paths across all field keys into one list
    final imagePaths = <String>[];
    for (final paths in imagePathsMap.values) {
      if (paths is List) imagePaths.addAll(paths.cast<String>());
    }
    return Observation(
      id: -(row['id'] as int), // negative to distinguish from server obs
      latitude: row['latitude'] as double,
      longitude: row['longitude'] as double,
      createdAt: DateTime.parse(row['created_at'] as String),
      fieldFormId: row['field_form_id'] as int,
      data: Map<String, dynamic>.from(
        jsonDecode(row['data_json'] as String) as Map,
      ),
      images: imagePaths.isEmpty ? null : imagePaths,
      isMine: true,
    );
  }

  /// Renders a single image: local file path or remote URL.
  Widget _buildImage(String path, {double size = 100}) {
    final isLocal = path.startsWith('/');
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: isLocal
          ? Image.file(
              File(path),
              cacheWidth: thumbnailDecodeWidth(context, size),
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _imagePlaceholder(size),
            )
          : CachedNetworkImage(
              imageUrl: path,
              memCacheWidth: thumbnailDecodeWidth(context, size),
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => _imagePlaceholder(size),
            ),
    );
  }

  Widget _imagePlaceholder(double size) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      color: colorScheme.surfaceContainerHighest,
      child: Icon(AppIcons.brokenImage, color: colorScheme.onSurfaceVariant),
    );
  }

  Future<void> _addMarkersToMap() async {
    if (!mounted || _mapboxMap == null || !_styleLoaded) return;

    // Prevent concurrent executions — queue at most one pending run
    if (_markersUpdating) {
      _markersPending = true;
      return;
    }
    _markersUpdating = true;
    _markersPending = false;

    try {
      await _addMarkersToMapInternal();
    } catch (error) {
      _renderedMode = null;
      _renderedPayload = null;
      _needsSourceCleanup = true;
      debugPrint('Map source update failed: ${error.runtimeType}');
    } finally {
      _markersUpdating = false;
      if (_markersPending) {
        // A newer update arrived while we were running — execute it now
        _markersPending = false;
        unawaited(_addMarkersToMap());
      }
    }
  }

  Future<void> _addMarkersToMapInternal() async {
    final map = _mapboxMap;
    final epoch = _styleEpoch;
    if (!mounted || map == null || !_styleLoaded) return;
    final useHex = _isFuzzy && !_showOnlyMine;
    final mode = useHex ? 'hex-polygons' : 'observations';
    final payload = useHex ? _hexGeoJson : await _activeMapData.encoded();
    if (payload == null ||
        !mounted ||
        map != _mapboxMap ||
        epoch != _styleEpoch)
      return;
    if (_renderedMode == mode) {
      if (identical(_renderedPayload, payload)) return;
      // Preserve clustering, layers and symbol resources; update data only.
      await map.style.setStyleSourceProperty(mode, 'data', payload);
    } else {
      if (_renderedMode != null || _needsSourceCleanup) {
        for (final id in [
          'hex-count',
          'hex-outline',
          'hex-fill',
          ...MapPointStyle.layerIds.reversed,
        ]) {
          try {
            await map.style.removeStyleLayer(id);
          } catch (_) {}
        }
        for (final id in ['observations', 'hex-polygons']) {
          try {
            await map.style.removeStyleSource(id);
          } catch (_) {}
        }
      }
      if (!mounted || map != _mapboxMap || epoch != _styleEpoch) return;
      if (useHex) {
        await _addHexMarkersToMap();
      } else {
        await _addPointMarkersToMap();
      }
    }
    if (mounted && map == _mapboxMap && epoch == _styleEpoch) {
      _renderedMode = mode;
      _renderedPayload = payload;
      _needsSourceCleanup = false;
    } else if (mounted && _styleLoaded) {
      _needsSourceCleanup = true;
      _markersPending = true;
    }
  }

  Future<void> _addPointMarkersToMap() async {
    final payload = await _activeMapData.encoded();
    final map = _mapboxMap;
    if (!mounted || map == null || !_styleLoaded) return;
    await map.style.addSource(
      GeoJsonSource(
        id: 'observations',
        data: payload,
        cluster: true,
        clusterRadius: 50,
        clusterMaxZoom: 14,
        clusterProperties: MapPointStyle.ownership,
      ),
    );
    for (final layer in MapPointStyle.layers(_selectedObservationId)) {
      await map.style.addLayer(layer);
    }
  }

  Future<void> _updatePointSelection() async {
    final map = _mapboxMap;
    if (map == null || !_styleLoaded || _renderedMode != 'observations') return;
    try {
      for (final layer in MapPointStyle.layers(
        _selectedObservationId,
      ).whereType<CircleLayer>()) {
        if (layer.id == 'own-point-ring' ||
            layer.id == 'selected-observation') {
          await map.style.setStyleLayerProperty(
            layer.id,
            'filter',
            layer.filter!,
          );
        }
        if (layer.id == 'unclustered-point') {
          await map.style.setStyleLayerProperty(
            layer.id,
            'circle-color',
            layer.circleColorExpression!,
          );
        }
      }
    } catch (_) {
      /* A style reload restores the current selection on its layers. */
    }
  }

  Future<void> _addHexMarkersToMap() async {
    try {
      final payload = _hexGeoJson;
      if (payload == null || !mounted || _mapboxMap == null) return;
      await _mapboxMap!.style.addSource(
        GeoJsonSource(id: 'hex-polygons', data: payload, cluster: false),
      );

      // Fill — color by count: blue → orange → red
      await _mapboxMap!.style.addLayer(
        FillLayer(
          id: 'hex-fill',
          sourceId: 'hex-polygons',
          fillColorExpression: [
            'step', ['get', 'count'],
            '#4FC3F7', // 1–9    light blue
            10, '#29B6F6', // 10–49  blue
            50, '#FFA726', // 50–99  orange
            100, '#EF5350', // 100+   red
          ],
          fillOpacity: 0.6,
        ),
      );

      // Outline
      await _mapboxMap!.style.addLayer(
        LineLayer(
          id: 'hex-outline',
          sourceId: 'hex-polygons',
          lineColor: Colors.white.value,
          lineWidth: 1.0,
          lineOpacity: 0.8,
        ),
      );

      // Count label in the center of each hexagon
      await _mapboxMap!.style.addLayer(
        SymbolLayer(
          id: 'hex-count',
          sourceId: 'hex-polygons',
          textField: '{count}',
          textSize: 13.0,
          textColor: Colors.white.value,
          textHaloColor: const Color(0x66000000).value,
          textHaloWidth: 1.0,
          textAllowOverlap: true,
          textIgnorePlacement: true,
        ),
      );

      debugPrint('[HEX] all layers added successfully');
    } catch (e) {
      debugPrint('Hex source creation failed: ${e.runtimeType}');
      rethrow;
    }
  }

  /// Maps Mapbox zoom level to H3 resolution, matching the server-side logic.
  int _zoomToH3Resolution(double zoom) => mapH3Resolution(zoom);

  Future<HexMapData> _hexAtZoom(int fieldForm, int zoom) {
    final resolution = mapH3Resolution(zoom.toDouble());
    return _hexRequests.putIfAbsent(resolution, () {
      final result = _observationService
          .getHexObservations(fieldForm, zoom: zoom)
          .then(prepareHexMapData);
      return result.whenComplete(() {
        _hexRequests.remove(resolution);
      });
    });
  }

  void _onCameraChanged(CameraChangedEventData data) {
    if (!_isFuzzy || _lastHexFieldFormId == null || _showOnlyMine) return;
    final request = ++_hexRequestEpoch;
    _hexDebounce?.cancel();
    _hexDebounce = Timer(const Duration(milliseconds: 600), () async {
      final map = _mapboxMap;
      if (!mounted || map == null || _mapLoad != null) return;
      try {
        final camera = await map.getCameraState();
        final resolution = _zoomToH3Resolution(camera.zoom);
        if (!mounted ||
            request != _hexRequestEpoch ||
            resolution == _lastHexH3Resolution)
          return;
        final hex = await _hexAtZoom(_lastHexFieldFormId!, camera.zoom.toInt());
        if (!mounted ||
            request != _hexRequestEpoch ||
            _showOnlyMine ||
            _mapLoad != null)
          return;
        setState(() {
          _hexData = hex;
          _totalCount = hex.total;
          _lastHexH3Resolution = resolution;
        });
        await _addMarkersToMap();
      } catch (error) {
        debugPrint('Hex refresh deferred: ${error.runtimeType}');
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_mapboxMap != null) unawaited(_placeMapOrnaments());
  }

  Future<void> _placeMapOrnaments() async {
    final map = _mapboxMap;
    if (map == null || !mounted) return;
    final bottom = MediaQuery.paddingOf(context).bottom;
    try {
      await map.scaleBar.updateSettings(
        ScaleBarSettings(
          enabled: true,
          position: OrnamentPosition.BOTTOM_LEFT,
          marginLeft: 12,
          marginBottom: bottom + 144,
          isMetricUnits: true,
        ),
      );
      await map.logo.updateSettings(
        LogoSettings(
          enabled: true,
          position: OrnamentPosition.BOTTOM_LEFT,
          marginLeft: 8,
          marginBottom: bottom + 8,
        ),
      );
      await map.attribution.updateSettings(
        AttributionSettings(
          enabled: true,
          position: OrnamentPosition.BOTTOM_LEFT,
          marginLeft: 108,
          marginBottom: bottom + 8,
        ),
      );
    } catch (_) {
      /* The native map may be disposing. */
    }
  }

  void _onMapCreated(MapboxMap mapboxMap) {
    _mapboxMap = mapboxMap;
    unawaited(_placeMapOrnaments());
    _renderedMode = null;
    _renderedPayload = null;
    _styleEpoch++;
    _styleLoaded = false; // style not ready yet — wait for onStyleLoaded
  }

  Future<void> _onMapTap(MapContentGestureContext gestureContext) async {
    if (_mapboxMap == null || _isLoadingObservation || _handlingTap) return;
    _handlingTap = true;
    final snapshot = _activeMapData;
    final epoch = _styleEpoch;
    try {
      final screenCoord = gestureContext.touchPosition;
      final geometry = RenderedQueryGeometry.fromScreenBox(
        ScreenBox(
          min: ScreenCoordinate(x: screenCoord.x - 20, y: screenCoord.y - 20),
          max: ScreenCoordinate(x: screenCoord.x + 20, y: screenCoord.y + 20),
        ),
      );

      final useHex = _isFuzzy && !_showOnlyMine;
      final layerIds = useHex ? ['hex-fill'] : ['unclustered-point'];

      final features = await _mapboxMap!.queryRenderedFeatures(
        geometry,
        RenderedQueryOptions(layerIds: layerIds),
      );

      if (!mounted ||
          epoch != _styleEpoch ||
          !identical(snapshot, _activeMapData) ||
          features.isEmpty)
        return;

      final featureMap = features.first?.queriedFeature.feature;
      if (featureMap == null) return;
      final props = featureMap['properties'] as Map<Object?, Object?>?;
      if (props == null) return;

      if (useHex) {
        final count = props['count'];
        _showHexDetails(
          count is int ? count : int.tryParse(count?.toString() ?? '') ?? 0,
        );
      } else {
        final observationId = props['id'];
        final id = observationId is int
            ? observationId
            : int.tryParse(observationId?.toString() ?? '');
        if (id == null) return;

        // Buscar en la lista activa (mine o all)
        final cached = _activeMapData.byId[id];

        if (cached != null && cached.data != null) {
          // Observación completa ya en memoria (mine/ o pendiente offline)
          _showObservationDetails(cached);
        } else {
          // Observación sintética (del endpoint /map/) — fetch detalle completo
          setState(() => _isLoadingObservation = true);
          try {
            final detail = await _observationService.getObservationDetail(id);
            if (detail != null &&
                mounted &&
                epoch == _styleEpoch &&
                identical(snapshot, _activeMapData))
              _showObservationDetails(detail);
          } finally {
            if (mounted) setState(() => _isLoadingObservation = false);
          }
        }
      }
    } catch (error) {
      debugPrint('Map selection deferred: ${error.runtimeType}');
    } finally {
      _handlingTap = false;
    }
  }

  void _onStyleLoaded(StyleLoadedEventData _) {
    if (!mounted) return;
    _styleLoaded = true;
    _styleEpoch++;
    _renderedMode = null;
    _renderedPayload = null;
    _needsSourceCleanup = false;
    unawaited(_addMarkersToMap());
  }

  Future<void> _addObservationWithCurrentLocation() async {
    if (widget.isFinished) return;
    // Mostrar modal inmediatamente con loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(AppLocalizations.of(context)!.mapGettingLocation),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      // Verificar permisos de ubicación
      bool serviceEnabled = await geo.Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          Navigator.pop(context); // Cerrar loading
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)!.mapLocationServicesDisabled,
              ),
            ),
          );
        }
        return;
      }

      geo.LocationPermission permission =
          await geo.Geolocator.checkPermission();
      if (permission == geo.LocationPermission.denied) {
        permission = await geo.Geolocator.requestPermission();
        if (permission == geo.LocationPermission.denied) {
          if (mounted) {
            Navigator.pop(context); // Cerrar loading
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(context)!.mapLocationPermissionDenied,
                ),
              ),
            );
          }
          return;
        }
      }

      if (permission == geo.LocationPermission.deniedForever) {
        if (mounted) {
          Navigator.pop(context); // Cerrar loading
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(
                  context,
                )!.mapLocationPermissionPermanentlyDenied,
              ),
            ),
          );
        }
        return;
      }

      // Obtener ubicación actual
      geo.Position position = await geo.Geolocator.getCurrentPosition();

      if (mounted) {
        Navigator.pop(context); // Cerrar loading
        _addObservationAtLocation(
          position.latitude,
          position.longitude,
          initialPosition: position,
        );
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
      if (mounted) {
        Navigator.pop(context); // Cerrar loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.mapLocationError(e.toString()),
            ),
          ),
        );
      }
    }
  }

  Future<void> _addObservationAtLocation(
    double latitude,
    double longitude, {
    geo.Position? initialPosition,
  }) async {
    if (_fieldForm == null || widget.isFinished) return;

    // Obtener los campos del formulario
    final fields = _fieldsById.values.toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddObservationScreen(
          fieldFormId: _fieldForm!.id,
          projectId: widget.projectId,
          latitude: latitude,
          longitude: longitude,
          initialPosition: initialPosition,
          showCoordinates: !_isFuzzy,
          fields: fields,
          postObservationMessage: _postObservationMessage,
          showPostMessage: widget.showPostMessage,
        ),
      ),
    );

    // Si se creó la observación, recargar el mapa
    if (result == true) {
      _loadMapData();
    }
  }

  Future<void> _primeMap() async {
    _basemap = await ProjectMapPreferences.basemap(widget.projectId);
    if (mounted) await _loadMapData();
  }

  Future<void> _toggleMine() async {
    final value = !_showOnlyMine;
    _hexRequestEpoch++;
    _hexDebounce?.cancel();
    if (value && !_myObservationsLoaded && !_isFuzzy) {
      final observations = await _observationService
          .getMyObservationsForFieldForm(_fieldForm!.id);
      if (!mounted) return;
      setState(() {
        _myObservations = observations;
        _myObservationsLoaded = true;
        _showOnlyMine = value;
      });
    } else {
      setState(() => _showOnlyMine = value);
    }
    await _addMarkersToMap();
  }

  String get _baseStyle => _isSatelliteView
      ? MapboxStyles.SATELLITE_STREETS
      : _basemap == ProjectBasemap.streets
      ? Theme.of(context).brightness == Brightness.dark
            ? MapboxStyles.DARK
            : MapboxStyles.MAPBOX_STREETS
      : _isOfflineMode
      ? MapboxStyles.MAPBOX_STREETS
      : MapboxStyles.LIGHT;

  Future<void> _selectBaseMap(ProjectBasemap value) async {
    if (value == _basemap && _styleLoaded) return;
    // Keep the existing camera and map instance; only the native style changes.
    try {
      await ProjectMapPreferences.setBasemap(widget.projectId, value);
      if (!mounted) return;
      setState(() => _basemap = value);
      if (_mapboxMap == null) return;
      _styleLoaded = false;
      await _mapboxMap!.loadStyleURI(_baseStyle);
    } catch (_) {
      if (!mounted) return;
      final l = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${l.uxBaseMap}: ${l.error}')));
    }
  }

  Widget _mapControl(
    IconData icon,
    String label,
    VoidCallback action, {
    bool selected = false,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: selected ? cs.primary : cs.surface.withValues(alpha: .94),
      elevation: 3,
      shape: CircleBorder(side: BorderSide(color: cs.outlineVariant)),
      child: IconButton(
        tooltip: label,
        onPressed: action,
        icon: Icon(icon),
        color: selected ? cs.onPrimary : cs.primary,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _fieldForm == null
                ? Center(
                    child: Padding(
                      padding: const ScreenInsets.all(24),
                      child: Text(
                        l.mapNoFieldForm,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : MapWidget(
                    cameraOptions: CameraOptions(
                      center: Point(coordinates: _initialPosition()),
                      zoom: 6,
                    ),
                    styleUri: _baseStyle,
                    onMapCreated: _onMapCreated,
                    onStyleLoadedListener: _onStyleLoaded,
                    onTapListener: _onMapTap,
                    onCameraChangeListener: _onCameraChanged,
                  ),
          ),
          if (_isLoadingObservation)
            const Positioned.fill(
              child: ColoredBox(
                color: Colors.black12,
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 10,
            left: 12 * ScreenInsets.horizontalScale,
            right: 12 * ScreenInsets.horizontalScale,
            child: Consumer<SyncService>(
              builder: (context, sync, _) => MapContextHeader(
                name: widget.projectName,
                count: _fieldForm == null ? null : _totalCount,
                loading: _isLoading,
                offline: _isOfflineMode,
                pending: sync.pendingCount,
                onBack: () => Navigator.maybePop(context),
                onRefresh: _loadMapData,
              ),
            ),
          ),
          if (_fieldForm != null && !_isLoading)
            Positioned(
              left: 12 * ScreenInsets.horizontalScale,
              bottom: MediaQuery.paddingOf(context).bottom + 24,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PopupMenuButton<ProjectBasemap>(
                    tooltip: l.uxBaseMap,
                    initialValue: _basemap,
                    icon: const Icon(AppIcons.map),
                    style: IconButton.styleFrom(
                      backgroundColor: cs.surface.withValues(alpha: .94),
                      foregroundColor: cs.primary,
                      minimumSize: const Size(48, 48),
                      elevation: 3,
                      shape: CircleBorder(
                        side: BorderSide(color: cs.outlineVariant),
                      ),
                    ),
                    onSelected: _selectBaseMap,
                    itemBuilder: (_) => [
                      for (final value in ProjectBasemap.values)
                        CheckedPopupMenuItem(
                          value: value,
                          checked: value == _basemap,
                          child: Text(
                            value == ProjectBasemap.light
                                ? l.themeLight
                                : value == ProjectBasemap.streets
                                ? l.uxStreetMap
                                : l.uxSatellite,
                          ),
                        ),
                    ],
                  ),
                  if (!_isOfflineMode) ...[
                    const SizedBox(height: 12),
                    _mapControl(
                      AppIcons.userLocation,
                      l.spaceMyObservations,
                      _toggleMine,
                      selected: _showOnlyMine,
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
      floatingActionButton:
          _fieldForm != null &&
              !widget.isFinished &&
              (!widget.isPrivate || widget.isMember || _passwordValidated)
          ? FloatingActionButton(
              tooltip: l.homeAddObservation,
              onPressed: _addObservationWithCurrentLocation,
              backgroundColor: cs.primary,
              foregroundColor: cs.onPrimary,
              child: const Icon(AppIcons.add),
            )
          : null,
    );
  }

  Position _initialPosition() {
    if (_isFuzzy && _hexGeoJson != null) {
      try {
        final decoded = jsonDecode(_hexGeoJson!) as Map<String, dynamic>;
        final features = decoded['features'] as List<dynamic>;
        if (features.isNotEmpty) {
          final coords = features.first['geometry']['coordinates'] as List;
          // Polygon: coords[0] = outer ring, coords[0][0] = first point
          // Backend sends [lat, lon] → Position needs (lon, lat)
          final firstPoint = (coords[0] as List)[0] as List;
          return Position(firstPoint[1] as double, firstPoint[0] as double);
        }
      } catch (_) {}
    } else if (_observations.isNotEmpty) {
      return Position(
        _observations.first.longitude,
        _observations.first.latitude,
      );
    }
    return Position(-3.7038, 40.4168);
  }

  void _showHexDetails(int count) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const ScreenInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(AppIcons.location, color: Colors.blue[700], size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.observationZone,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(AppIcons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              AppIcons.location,
              AppLocalizations.of(context)!.observationsInZone,
              '$count',
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context)!.fuzzyPrivacyNote,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showObservationDetails(Observation observation) {
    _selectedObservationId = observation.id;
    unawaited(_updatePointSelection());
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: const ScreenInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          AppIcons.location,
                          color: Colors.blue[700],
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            AppLocalizations.of(
                              context,
                            )!.observationTitle(observation.id.toString()),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(AppIcons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      AppIcons.calendar,
                      AppLocalizations.of(context)!.observationDate,
                      '${observation.createdAt.day}/${observation.createdAt.month}/${observation.createdAt.year} ${observation.createdAt.hour}:${observation.createdAt.minute.toString().padLeft(2, '0')}',
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      AppIcons.location,
                      AppLocalizations.of(context)!.observationCoordinates,
                      '${observation.latitude.toStringAsFixed(6)}, ${observation.longitude.toStringAsFixed(6)}',
                    ),
                    if (observation.description != null &&
                        observation.description!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        AppIcons.document,
                        AppLocalizations.of(context)!.observationDescription,
                        observation.description!,
                      ),
                    ],
                    if (observation.data != null &&
                        observation.data!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 8),
                      Text(
                        AppLocalizations.of(context)!.additionalData,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ..._buildObservationDataRows(observation.data!),
                    ],
                    if (observation.adminValues != null &&
                        observation.adminValues!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Row(
                              children: [
                                Icon(
                                  AppIcons.admin,
                                  size: 16,
                                  color: Colors.orange[700],
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.observationAdminValues,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.orange[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...observation.adminValues!.map((item) {
                        final label =
                            item['label']?.toString() ??
                            item['key']?.toString() ??
                            '';
                        final value = item['value']?.toString() ?? 'N/A';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _buildInfoRow(AppIcons.science, label, value),
                        );
                      }),
                    ],
                    if (observation.images != null &&
                        observation.images!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 8),
                      Text(
                        AppLocalizations.of(
                          context,
                        )!.observationImages(observation.images!.length),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: observation.images!.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: () {
                                  _showFullScreenImage(
                                    context,
                                    observation.images![index],
                                  );
                                },
                                child: _buildImage(observation.images![index]),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                    if (observation.audios != null &&
                        observation.audios!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 8),
                      Text(
                        'Audios (${observation.audios!.length})',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...observation.audios!.map(
                        (a) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: AudioPlayerTile(source: UrlSource(a.url)),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          if (_mapboxMap != null) {
                            _mapboxMap!.flyTo(
                              CameraOptions(
                                center: Point(
                                  coordinates: Position(
                                    observation.longitude,
                                    observation.latitude,
                                  ),
                                ),
                                zoom: 15.0,
                              ),
                              MapAnimationOptions(duration: 1000),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.observationCenterOnMap,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      if (!mounted) return;
      _selectedObservationId = null;
      unawaited(_updatePointSelection());
    });
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(fontSize: 14, color: colorScheme.onSurface),
              ),
            ],
          ),
        ),
      ],
    );
  }

  bool _coerceBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final s = value.trim().toLowerCase();
      return s == 'true' || s == '1';
    }
    return false;
  }

  String _resolveChoiceLabel(ObservationField field, String value) {
    final values = field.choiceValues;
    final labels = field.choices;
    if (values == null || labels == null) return value;
    final idx = values.indexOf(value);
    if (idx < 0 || idx >= labels.length) return value;
    return labels[idx];
  }

  String _formatFieldValue(ObservationField? field, dynamic value) {
    if (value == null) return '';
    final type = (field?.fieldType ?? '').toUpperCase();

    switch (type) {
      case 'BOOL':
      case 'BOOLEAN':
      case 'SWITCH':
        return _coerceBool(value)
            ? '✓ ${AppLocalizations.of(context)!.boolYes}'
            : '✗ ${AppLocalizations.of(context)!.boolNo}';

      case 'MCHOICE':
        final parts = value is List
            ? value.map((v) => v.toString().trim()).toList()
            : value.toString().split(',').map((s) => s.trim()).toList();
        final resolved = parts
            .where((p) => p.isNotEmpty)
            .map((p) => field == null ? p : _resolveChoiceLabel(field, p))
            .toList();
        return resolved.join(', ');

      case 'CHOICE':
        final raw = value.toString();
        if (raw.isEmpty) return '';
        return field == null ? raw : _resolveChoiceLabel(field, raw);

      default:
        return value.toString();
    }
  }

  Widget _buildAnswerRow(String label, String value, {bool isCustom = false}) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(AppIcons.info, size: 20, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (isCustom) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.other,
                        style: TextStyle(
                          fontSize: 10,
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  color: colorScheme.onSurface,
                  fontStyle: isCustom ? FontStyle.italic : FontStyle.normal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildObservationDataRows(Map<String, dynamic> data) {
    final isOtherRe = RegExp(r'^(\d+)_is_other$');
    final otherTextRe = RegExp(r'^(\d+)_other_text$');

    final isOtherMap = <String, bool>{};
    final otherTextMap = <String, String>{};
    final valueMap = <String, dynamic>{};

    data.forEach((key, value) {
      final k = key.toString();
      final isOtherMatch = isOtherRe.firstMatch(k);
      if (isOtherMatch != null) {
        isOtherMap[isOtherMatch.group(1)!] = _coerceBool(value);
        return;
      }
      final otherTextMatch = otherTextRe.firstMatch(k);
      if (otherTextMatch != null) {
        otherTextMap[otherTextMatch.group(1)!] = (value ?? '').toString();
        return;
      }
      valueMap[k] = value;
    });

    final orderedFields = _fieldsById.values.toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final renderedKeys = <String>{};
    final rows = <Widget>[];

    void appendRow(String label, String value, {bool isCustom = false}) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _buildAnswerRow(label, value, isCustom: isCustom),
        ),
      );
    }

    for (final field in orderedFields) {
      final keyStr = field.id.toString();
      final hasValue = valueMap.containsKey(keyStr);
      final isOther = isOtherMap[keyStr] == true;
      final otherText = otherTextMap[keyStr];
      if (!hasValue &&
          !(isOther && otherText != null && otherText.isNotEmpty)) {
        continue;
      }
      renderedKeys.add(keyStr);

      final displayValue =
          (isOther && otherText != null && otherText.isNotEmpty)
          ? otherText
          : _formatFieldValue(field, valueMap[keyStr]);
      if (displayValue.isEmpty) continue;

      appendRow(field.label, displayValue, isCustom: isOther);
    }

    // Fallback: data keys with no matching field (e.g. legacy/offline).
    for (final entry in valueMap.entries) {
      if (renderedKeys.contains(entry.key)) continue;
      final raw = entry.value?.toString() ?? '';
      if (raw.isEmpty) continue;
      appendRow(
        AppLocalizations.of(context)!.fieldLabelFallback(entry.key),
        raw,
      );
    }

    return rows;
  }

  void _showFullScreenImage(BuildContext context, String imagePath) {
    final isLocal = imagePath.startsWith('/');
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  constrained: false,
                  child: isLocal
                      ? Image.file(
                          File(imagePath),
                          fit: BoxFit.contain,
                          width: MediaQuery.of(context).size.width,
                          height: MediaQuery.of(context).size.height,
                          errorBuilder: (_, __, ___) => Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  AppIcons.brokenImage,
                                  color: Colors.grey[400],
                                  size: 64,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.observationImageLoadError,
                                  style: TextStyle(color: Colors.grey[400]),
                                ),
                              ],
                            ),
                          ),
                        )
                      : CachedNetworkImage(
                          imageUrl: imagePath,
                          fit: BoxFit.contain,
                          width: MediaQuery.of(context).size.width,
                          height: MediaQuery.of(context).size.height,
                          errorWidget: (context, url, error) => Container(
                            width: MediaQuery.of(context).size.width,
                            height: MediaQuery.of(context).size.height,
                            color: Colors.grey[900],
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    AppIcons.brokenImage,
                                    color: Colors.grey[400],
                                    size: 64,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    AppLocalizations.of(
                                      context,
                                    )!.observationImageLoadError,
                                    style: TextStyle(color: Colors.grey[400]),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 8,
                left: 8 * ScreenInsets.horizontalScale,
                child: IconButton(
                  icon: const Icon(
                    AppIcons.close,
                    color: Colors.white,
                    size: 30,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Isolated profiling target: no AuthService, queue, API calls or uploads.
// Geometries below are deterministic in-memory benchmark inputs, not records.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:geonity/config/app_config.dart';
import 'package:geonity/models/observation.dart';
import 'package:geonity/models/map_observation_data.dart';

void report(Map<String, Object?> result) =>
    debugPrint('GEONITY_AUDIT ${jsonEncode(result)}', wrapWidth: 4000);
String baselineEncode(List<Observation> points) => jsonEncode({
  'type': 'FeatureCollection',
  'features': points
      .map(
        (o) => {
          'type': 'Feature',
          'geometry': {
            'type': 'Point',
            'coordinates': [o.longitude, o.latitude],
          },
          'properties': {'id': o.id},
        },
      )
      .toList(),
});
Future<int> median(Future<void> Function() operation) async {
  final values = <int>[];
  for (var i = 0; i < 7; i++) {
    final watch = Stopwatch()..start();
    await operation();
    watch.stop();
    if (i > 1) values.add(watch.elapsedMicroseconds);
  }
  values.sort();
  return values[values.length ~/ 2];
}

Future<void> cpuBenchmark() async {
  report({
    'kind': 'environment',
    'dart': Platform.version.split(' ').first,
    'mode': const bool.fromEnvironment('dart.vm.profile') ? 'profile' : 'other',
  });
  for (final n in [100, 1000, 5000, 10000, 100000]) {
    final points = List.generate(
      n,
      (i) => Observation(
        id: i,
        latitude: 40 + (i % 100) * .0001,
        longitude: -3 + (i ~/ 100) * .0001,
        createdAt: DateTime.utc(2026),
        fieldFormId: 0,
      ),
    );
    final current = MapObservationData(points);
    final encoded = await current.encoded();
    if (encoded != baselineEncode(points)) throw StateError('geometry_changed');
    var sink = 0;
    final oldEncode = await median(() async {
      sink ^= baselineEncode(points).length;
    });
    final cachedEncode = await median(() async {
      sink ^= (await current.encoded()).length;
    });
    final oldLookup = await median(() async {
      for (var i = 0; i < 20; i++) {
        sink ^= points.where((p) => p.id == n - 1 - i % n).first.id;
      }
    });
    final indexedLookup = await median(() async {
      for (var i = 0; i < 20; i++) {
        sink ^= current.byId[n - 1 - i % n]!.id;
      }
    });
    final newSnapshot = await median(() async {
      final snapshot = MapObservationData(points);
      sink ^= (await snapshot.encoded()).length;
    });
    report({
      'kind': 'geometry',
      'points': n,
      'median_us': {
        'baseline_reencode': oldEncode,
        'cached_encode': cachedEncode,
        'baseline_20_lookups': oldLookup,
        'indexed_20_lookups': indexedLookup,
        'new_snapshot_including_isolate': newSnapshot,
      },
      'geojson_bytes': encoded.length,
      'sink': sink,
    });
  }
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawColor(Colors.blue, BlendMode.src);
  final picture = recorder.endRecording();
  final image = await picture.toImage(4000, 3000);
  final png = (await image.toByteData(
    format: ui.ImageByteFormat.png,
  ))!.buffer.asUint8List();
  image.dispose();
  picture.dispose();
  for (final width in [4000, 180]) {
    var pixels = 0;
    final time = await median(() async {
      final codec = await ui.instantiateImageCodec(
        png,
        targetWidth: width,
        allowUpscaling: false,
      );
      final frame = await codec.getNextFrame();
      pixels = frame.image.width * frame.image.height;
      frame.image.dispose();
      codec.dispose();
    });
    report({
      'kind': 'image_decode',
      'width': width,
      'rgba_pixel_bytes': pixels * 4,
      'median_us': time,
      'fixture': 'same generated 4000x3000 PNG',
    });
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MapboxOptions.setAccessToken(AppConfig.mapboxAccessToken);
  runApp(const MaterialApp(home: AuditProfile()));
}

class AuditProfile extends StatefulWidget {
  const AuditProfile({super.key});
  @override
  State<AuditProfile> createState() => _AuditProfileState();
}

class _AuditProfileState extends State<AuditProfile> {
  MapboxMap? _map;
  bool _nativeStarted = false;
  final _cpuFinished = Completer<void>();
  String _status = 'Midiendo. No se guardan ni envían observaciones.';
  final _style = jsonEncode({
    'version': 8,
    'glyphs': 'mapbox://fonts/mapbox/{fontstack}/{range}.pbf',
    'sources': {},
    'layers': [
      {
        'id': 'background',
        'type': 'background',
        'paint': {'background-color': '#edf3ff'},
      },
    ],
  });
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await cpuBenchmark();
        if (mounted)
          setState(
            () => _status = 'CPU e imágenes medidas. Comprobando Mapbox.',
          );
      } catch (e) {
        report({'kind': 'cpu_error', 'type': e.runtimeType.toString()});
      } finally {
        _cpuFinished.complete();
      }
    });
  }

  Future<void> nativeBenchmark() async {
    await _cpuFinished.future;
    final map = _map;
    if (_nativeStarted || map == null) return;
    _nativeStarted = true;
    try {
      final points = List.generate(
        10000,
        (i) => Observation(
          id: i,
          latitude: 40 + (i % 100) * .0001,
          longitude: -3 + (i ~/ 100) * .0001,
          createdAt: DateTime.utc(2026),
          fieldFormId: 0,
        ),
      );
      final payload = await MapObservationData(points).encoded();
      Future<void> create() async {
        await map.style.addSource(
          GeoJsonSource(
            id: 'audit-points',
            data: payload,
            cluster: true,
            clusterRadius: 50,
            clusterMaxZoom: 14,
          ),
        );
        await map.style.addLayer(
          CircleLayer(
            id: 'audit-clusters',
            sourceId: 'audit-points',
            filter: ['has', 'point_count'],
            circleRadius: 20,
            circleColor: Colors.blue.toARGB32(),
          ),
        );
        await map.style.addLayer(
          SymbolLayer(
            id: 'audit-count',
            sourceId: 'audit-points',
            filter: ['has', 'point_count'],
            textField: '{point_count_abbreviated}',
          ),
        );
        await map.style.addLayer(
          CircleLayer(
            id: 'audit-single',
            sourceId: 'audit-points',
            filter: [
              '!',
              ['has', 'point_count'],
            ],
            circleRadius: 5,
            circleColor: Colors.red.toARGB32(),
          ),
        );
      }

      await create();
      await Future<void>.delayed(const Duration(milliseconds: 500));
      Future<int> visibleFeatures() async => (await map.queryRenderedFeatures(
        RenderedQueryGeometry.fromScreenBox(
          ScreenBox(
            min: ScreenCoordinate(x: 0, y: 0),
            max: ScreenCoordinate(x: 10000, y: 10000),
          ),
        ),
        RenderedQueryOptions(layerIds: ['audit-single', 'audit-clusters']),
      )).length;
      final beforeFeatures = await visibleFeatures();
      final rebuild = await median(() async {
        for (final id in ['audit-single', 'audit-count', 'audit-clusters']) {
          await map.style.removeStyleLayer(id);
        }
        await map.style.removeStyleSource('audit-points');
        await create();
      });
      final update = await median(() async {
        await map.style.setStyleSourceProperty('audit-points', 'data', payload);
      });
      // Empty source is a regression case: old code left previous markers visible.
      await map.style.setStyleSourceProperty(
        'audit-points',
        'data',
        '{"type":"FeatureCollection","features":[]}',
      );
      await Future<void>.delayed(const Duration(milliseconds: 500));
      final afterFeatures = await visibleFeatures();
      report({
        'kind': 'native_map_source',
        'points': 10000,
        'rebuild_8_calls_median_us': rebuild,
        'update_1_call_median_us': update,
        'empty_update': beforeFeatures > 0 && afterFeatures == 0
            ? 'rendered_empty_verified'
            : 'accepted_visibility_unverified',
        'features_before': beforeFeatures,
        'features_after_empty': afterFeatures,
        'tiles': 'local empty style; no scientific API',
        'note': 'method completion latency, not frame latency',
      });
    } catch (e) {
      report({'kind': 'native_map_error', 'type': e.runtimeType.toString()});
    }
    report({'kind': 'done'});
    if (mounted)
      setState(
        () =>
            _status = 'Medición local terminada. Resultados en GEONITY_AUDIT.',
      );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Auditoría local · profile')),
    body: Column(
      children: [
        Padding(padding: const EdgeInsets.all(16), child: Text(_status)),
        const Text(
          'Datos de prueba solo en memoria. Sin cuenta ni sincronización.',
        ),
        Expanded(
          child: MapWidget(
            styleUri: _style,
            cameraOptions: CameraOptions(
              center: Point(coordinates: Position(-3, 40)),
              zoom: 9,
            ),
            onMapCreated: (map) {
              _map = map;
            },
            onStyleLoadedListener: (_) {
              nativeBenchmark();
            },
          ),
        ),
      ],
    ),
  );
}

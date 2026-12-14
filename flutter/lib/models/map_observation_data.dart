import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'observation.dart';

String encodeObservationPoints(
  List<Observation> observations, {
  Set<int> knownOwnIds = const {},
}) => jsonEncode({
  'type': 'FeatureCollection',
  'features': [
    for (final o in observations)
      {
        'type': 'Feature',
        'geometry': {
          'type': 'Point',
          'coordinates': [o.longitude, o.latitude],
        },
        'properties': {
          'id': o.id,
          'isMine':
              !o.isAnonymous &&
              (o.isMine || (!o.ownershipKnown && knownOwnIds.contains(o.id))),
        },
      },
  ],
});

/// One immutable snapshot per response. Styles and filters reuse its encoding;
/// tapping an observation uses its index instead of scanning all points.
class MapObservationData {
  final List<Observation> observations;
  final Map<int, Observation> byId;
  final Set<int> knownOwnIds;
  Future<String>? _encoded;
  MapObservationData(
    List<Observation> observations, {
    Set<int> knownOwnIds = const {},
  }) : observations = List.unmodifiable(observations),
       knownOwnIds = Set.unmodifiable(knownOwnIds),
       byId = {for (final o in observations) o.id: o};
  Future<String> encoded() => _encoded ??= _encode();
  Future<String> _encode() {
    if (kIsWeb || observations.length < 10000)
      return Future.value(
        encodeObservationPoints(observations, knownOwnIds: knownOwnIds),
      );
    // Transfer geometry only, not whole records, dates, answers and media lists.
    // IDs remain signed 64-bit integers, never rounded through floating point.
    final bytes = ByteData(observations.length * 24);
    for (var i = 0; i < observations.length; i++) {
      final o = observations[i];
      bytes.setInt64(i * 24, o.id, Endian.little);
      bytes.setFloat64(i * 24 + 8, o.longitude, Endian.little);
      bytes.setFloat64(i * 24 + 16, o.latitude, Endian.little);
    }
    return compute(encodeOwnedPackedObservationPoints, (
      TransferableTypedData.fromList([bytes.buffer.asUint8List()]),
      {
        for (final o in observations)
          if (!o.isAnonymous &&
              (o.isMine || (!o.ownershipKnown && knownOwnIds.contains(o.id))))
            o.id,
      },
    ), debugLabel: 'map-points-json');
  }
}

String encodeOwnedPackedObservationPoints(
  (TransferableTypedData, Set<int>) input,
) => encodePackedObservationPoints(input.$1, ownIds: input.$2);

String encodePackedObservationPoints(
  TransferableTypedData transfer, {
  Set<int> ownIds = const {},
}) {
  final bytes = transfer.materialize().asByteData();
  return jsonEncode({
    'type': 'FeatureCollection',
    'features': [
      for (var i = 0; i < bytes.lengthInBytes; i += 24)
        {
          'type': 'Feature',
          'geometry': {
            'type': 'Point',
            'coordinates': [
              bytes.getFloat64(i + 8, Endian.little),
              bytes.getFloat64(i + 16, Endian.little),
            ],
          },
          'properties': {
            'id': bytes.getInt64(i, Endian.little),
            'isMine': ownIds.contains(bytes.getInt64(i, Endian.little)),
          },
        },
    ],
  });
}

class HexMapData {
  final String polygons;
  final int total;
  const HexMapData(this.polygons, this.total);
}

/// Only aggregate polygons and counts enter a diffuse map source. Exact points,
/// identifiers and any unrelated server properties are never copied into it.
HexMapData parseHexMapData(String geoJson) {
  final decoded = jsonDecode(geoJson) as Map;
  final polygons = <Map<String, dynamic>>[];
  var total = 0;
  for (final feature in decoded['features'] as List) {
    final props = feature['properties'] as Map;
    final count = (props['count'] as num?)?.toInt() ?? 1;
    total += count;
    final boundary = props['hex_polygon'];
    if (boundary is! List || boundary.length < 3) continue;
    final ring = [for (final point in boundary) List<num>.from(point as List)];
    if (ring.first[0] != ring.last[0] || ring.first[1] != ring.last[1])
      ring.add(ring.first);
    polygons.add({
      'type': 'Feature',
      'geometry': {
        'type': 'Polygon',
        'coordinates': [ring],
      },
      'properties': {'count': count},
    });
  }
  return HexMapData(
    jsonEncode({'type': 'FeatureCollection', 'features': polygons}),
    total,
  );
}

Future<HexMapData> prepareHexMapData(String value) => value.length < 128 * 1024
    ? Future.value(parseHexMapData(value))
    : compute(parseHexMapData, value, debugLabel: 'map-hex-json');

int mapH3Resolution(double zoom) {
  // The API truncates zoom to an integer before selecting the H3 band.
  final value = zoom.toInt();
  if (value <= 2) return 1;
  if (value <= 4) return 2;
  if (value <= 6) return 3;
  if (value <= 8) return 4;
  if (value <= 10) return 5;
  return 6;
}

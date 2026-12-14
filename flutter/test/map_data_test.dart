import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/models/map_observation_data.dart';
import 'package:geonity/models/observation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'packed transfer preserves identifiers beyond double integer precision',
    () {
      final bytes = ByteData(24)
        ..setInt64(0, 9007199254740993, Endian.little)
        ..setFloat64(8, -3.123456789, Endian.little)
        ..setFloat64(16, 40.987654321, Endian.little);
      final data = jsonDecode(
        encodePackedObservationPoints(
          TransferableTypedData.fromList([bytes.buffer.asUint8List()]),
        ),
      );
      expect(data['features'][0]['properties']['id'], 9007199254740993);
      expect(data['features'][0]['geometry']['coordinates'], [
        -3.123456789,
        40.987654321,
      ]);
    },
  );
  test(
    'WKT accepts whitespace and exponents; invalid locations never become 0,0',
    () {
      final point = Observation.fromJson({
        'id': 1,
        'geoposition': 'SRID=4326;POINT ( -3e0 +4.0e1 )',
      });
      expect([point.longitude, point.latitude], [-3, 40]);
      for (final invalid in [
        {'id': 1, 'geoposition': 'POINT EMPTY'},
        {'id': 1},
        {'id': 1, 'lat': 95, 'lon': -3},
        {'id': 1, 'lat': 40, 'lon': double.nan},
      ]) {
        expect(() => Observation.fromJson(invalid), throwsFormatException);
      }
    },
  );
  test(
    'point encoding is cached, indexed and preserves longitude/latitude',
    () async {
      final points = [
        Observation(
          id: 2,
          longitude: -3,
          latitude: 40,
          createdAt: DateTime.utc(2026),
          fieldFormId: 1,
        ),
      ];
      final data = MapObservationData(points);
      points.clear(); // Caller mutations must not change the rendered snapshot.
      expect(data.byId[2]!.longitude, -3);
      final first = data.encoded();
      final second = data.encoded();
      expect(identical(first, second), true);
      final decoded = jsonDecode(await first);
      expect(decoded['features'][0]['geometry']['coordinates'], [-3, 40]);
      expect(
        jsonDecode(await MapObservationData([]).encoded())['features'],
        isEmpty,
      );
    },
  );
  test(
    'large point sets use the same representation on the isolate path',
    () async {
      final data = MapObservationData(
        List.generate(
          10001,
          (i) => Observation(
            id: i,
            latitude: 40,
            longitude: -3,
            createdAt: DateTime.utc(2026),
            fieldFormId: 1,
          ),
        ),
      );
      expect(
        (jsonDecode(await data.encoded())['features'] as List).length,
        10001,
      );
      expect(data.byId[1000]!.id, 1000);
    },
  );
  test(
    'diffuse payload strips exact geometries, identifiers and extra properties',
    () async {
      final raw = jsonEncode({
        'features': [
          {
            'geometry': {
              'type': 'Point',
              'coordinates': [12.345678, 34.56789],
            },
            'properties': {
              'id': 777,
              'secret': 'private detail',
              'count': 9,
              'hex_polygon': [
                [-3, 40],
                [-2, 40],
                [-2, 41],
              ],
            },
          },
        ],
      });
      final result = await prepareHexMapData(raw);
      final polygon = jsonDecode(result.polygons)['features'][0];
      expect(result.total, 9);
      expect(polygon['properties'], {'count': 9});
      expect(polygon['geometry']['type'], 'Polygon');
      expect(
        polygon['geometry']['coordinates'][0].first,
        polygon['geometry']['coordinates'][0].last,
      );
      expect(result.polygons, isNot(contains('12.345678')));
      expect(result.polygons, isNot(contains('private detail')));
      expect(parseHexMapData('{"features":[]}').total, 0);
    },
  );
  test('H3 thresholds match the server integer zoom bands', () {
    expect([2.0, 2.9, 3.0, 4.9, 6.9, 8.9, 10.9, 11.0].map(mapH3Resolution), [
      1,
      1,
      2,
      2,
      3,
      4,
      5,
      6,
    ]);
  });
}

import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

/// General observation signaling, adapted to native logical map pixels.
/// H3/scientific palettes, the GPS puck and coordinate picking are independent.
class MapPointStyle {
  static const blue = 0xFF2463EB, coral = 0xFFF26B5B, orange = 0xFFF97316;
  static const clusterRadius = <Object>[
    'interpolate',
    ['linear'],
    ['get', 'point_count'],
    2,
    14,
    10,
    18,
    50,
    25,
    200,
    32,
    1000,
    40,
  ];
  static const ownership = <String, Object>{
    'own_count': [
      '+',
      [
        'case',
        [
          '==',
          ['get', 'isMine'],
          true,
        ],
        1,
        0,
      ],
    ],
  };
  static const pointFilter = <Object>[
    '!',
    ['has', 'point_count'],
  ];
  static const layerIds = [
    'own-cluster-ring',
    'clusters',
    'cluster-count',
    'selected-observation',
    'own-point-ring',
    'unclustered-point',
  ];
  static List<Layer> layers(int? selected) => [
    CircleLayer(
      id: 'own-cluster-ring',
      sourceId: 'observations',
      filter: [
        'all',
        ['has', 'point_count'],
        [
          '>',
          [
            'coalesce',
            ['get', 'own_count'],
            0,
          ],
          0,
        ],
      ],
      circleColor: 0x00000000,
      circleRadiusExpression: ['+', clusterRadius, 4],
      circleStrokeColor: coral,
      circleStrokeWidth: 2,
    ),
    CircleLayer(
      id: 'clusters',
      sourceId: 'observations',
      filter: ['has', 'point_count'],
      circleColor: blue,
      circleOpacity: .9,
      circleRadiusExpression: clusterRadius,
      circleStrokeColor: 0xB3FFFFFF,
      circleStrokeWidth: 2,
    ),
    SymbolLayer(
      id: 'cluster-count',
      sourceId: 'observations',
      filter: ['has', 'point_count'],
      textField: '{point_count_abbreviated}',
      textSize: 13,
      textColor: 0xFFFFFFFF,
      textAllowOverlap: true,
      textIgnorePlacement: true,
    ),
    CircleLayer(
      id: 'selected-observation',
      sourceId: 'observations',
      filter: [
        'all',
        pointFilter,
        [
          '==',
          ['get', 'id'],
          selected ?? -1,
        ],
      ],
      circleColor: orange,
      circleOpacity: .3,
      circleRadius: 19,
      circleStrokeColor: orange,
      circleStrokeWidth: 2,
    ),
    CircleLayer(
      id: 'own-point-ring',
      sourceId: 'observations',
      filter: [
        'all',
        pointFilter,
        [
          '==',
          ['get', 'isMine'],
          true,
        ],
        [
          '!=',
          ['get', 'id'],
          selected ?? -1,
        ],
      ],
      circleColor: 0x00000000,
      circleRadius: 13,
      circleStrokeColor: coral,
      circleStrokeWidth: 2,
    ),
    CircleLayer(
      id: 'unclustered-point',
      sourceId: 'observations',
      filter: pointFilter,
      circleColorExpression: [
        'case',
        [
          '==',
          ['get', 'id'],
          selected ?? -1,
        ],
        '#f97316',
        '#2463eb',
      ],
      circleRadius: 9,
      circleStrokeColor: 0xB3FFFFFF,
      circleStrokeWidth: 2,
    ),
  ];
}

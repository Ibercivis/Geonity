import 'package:flutter/foundation.dart';

class ObservationAudio {
  final int id;
  final int questionId;
  final String url;

  ObservationAudio({
    required this.id,
    required this.questionId,
    required this.url,
  });

  factory ObservationAudio.fromJson(Map<String, dynamic> json) {
    return ObservationAudio(
      id: json['id'] as int? ?? 0,
      questionId: (json['question'] as int?) ?? 0,
      url: (json['audio'] as String?) ?? '',
    );
  }
}

class Observation {
  static final _pointPattern = RegExp(
    r'POINT\s*\(\s*([+-]?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?)\s+([+-]?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?)\s*\)',
    caseSensitive: false,
  );
  final int id;
  final double latitude;
  final double longitude;
  final String? description;
  final DateTime createdAt;
  final int? userId;
  final int fieldFormId;
  final Map<String, dynamic>? data;
  final List<String>? images;
  final List<ObservationAudio>? audios;
  final List<Map<String, dynamic>>? adminValues;
  final bool isMine;
  final bool ownershipKnown;
  final bool isAnonymous;

  Observation({
    required this.id,
    required this.latitude,
    required this.longitude,
    this.description,
    required this.createdAt,
    this.userId,
    required this.fieldFormId,
    this.data,
    this.images,
    this.audios,
    this.adminValues,
    bool? isMine,
    this.isAnonymous = false,
  }) : isMine = isMine ?? false,
       ownershipKnown = isMine != null;

  factory Observation.fromJson(Map<String, dynamic> json) {
    try {
      // Parse geoposition: "SRID=4326;POINT (longitude latitude)"
      // El servidor almacena WKT estándar: POINT(lon lat).
      late final double lat;
      late final double lon;
      if (json['geoposition'] != null) {
        final match = _pointPattern.firstMatch(json['geoposition'].toString());
        if (match == null)
          throw const FormatException('invalid_observation_position');
        lon = double.parse(match.group(1)!);
        lat = double.parse(match.group(2)!);
      } else {
        final latitude = json['latitude'] ?? json['lat'];
        final longitude = json['longitude'] ?? json['lon'];
        if (latitude == null || longitude == null)
          throw const FormatException('missing_observation_position');
        lat = latitude is num
            ? latitude.toDouble()
            : double.parse(latitude.toString());
        lon = longitude is num
            ? longitude.toDouble()
            : double.parse(longitude.toString());
      }
      if (!lat.isFinite || !lon.isFinite || lat.abs() > 90 || lon.abs() > 180) {
        throw const FormatException('invalid_observation_position');
      }

      // Parse data - convertir lista de {key, value} a Map
      Map<String, dynamic>? parsedData;
      if (json['data'] != null) {
        if (json['data'] is Map) {
          parsedData = json['data'] as Map<String, dynamic>;
        } else if (json['data'] is List) {
          final dataList = json['data'] as List;
          parsedData = {};
          for (var item in dataList) {
            if (item is Map && item['key'] != null) {
              parsedData[item['key'].toString()] = item['value'];
            }
          }
        }
      }

      // Parse images - pueden ser strings o objetos con {id, image, question}
      List<String>? imageUrls;
      if (json['images'] != null) {
        final imgList = json['images'] as List;
        imageUrls = imgList
            .map((img) {
              if (img is String) {
                return img;
              } else if (img is Map && img['image'] != null) {
                return img['image'] as String;
              }
              return '';
            })
            .where((url) => url.isNotEmpty)
            .toList();
      }

      // Parse audios — lista de {id, question, audio}
      List<ObservationAudio>? audios;
      if (json['audios'] != null && json['audios'] is List) {
        audios = (json['audios'] as List)
            .whereType<Map>()
            .map((e) => ObservationAudio.fromJson(Map<String, dynamic>.from(e)))
            .where((a) => a.url.isNotEmpty)
            .toList();
      }

      // Parse admin_values - lista de {key, label, value}
      List<Map<String, dynamic>>? adminValues;
      if (json['admin_values'] != null && json['admin_values'] is List) {
        adminValues = (json['admin_values'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }

      return Observation(
        id: json['id'] ?? 0,
        latitude: lat,
        longitude: lon,
        description: json['description'],
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'])
            : (json['timestamp'] != null
                  ? DateTime.parse(json['timestamp'])
                  : DateTime.now()),
        userId: json['user_id'] ?? json['user'] ?? json['creator'],
        fieldFormId: json['field_form'] ?? json['field_form_id'] ?? 0,
        data: parsedData,
        images: imageUrls,
        audios: audios,
        adminValues: adminValues,
        isMine: json['is_mine'] is bool ? json['is_mine'] as bool : null,
        isAnonymous: json['is_anonymous'] == true,
      );
    } catch (e) {
      debugPrint('Observation decoding failed: ${e.runtimeType}');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'description': description,
      'field_form': fieldFormId,
      'data': data,
    };
  }
}

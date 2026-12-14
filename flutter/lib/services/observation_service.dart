import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/observation.dart';
import '../models/observation_page.dart';
import '../models/observation_field.dart';
import '../models/project.dart';
import 'auth_service.dart';
import '../utils/multilingual_utils.dart';

class ObservationService {
  final _authService = AuthService();
  final http.Client? client;
  bool lastUploadUnauthorized = false;
  ObservationService({this.client});
  Future<http.Response> _get(Uri uri, {Map<String, String>? headers}) =>
      client == null
      ? http.get(uri, headers: headers)
      : client!.get(uri, headers: headers);

  Future<List<Observation>> _observationList(Uri base) async {
    final headers = await _authService.getHeaders();
    final initialSession = headers['Authorization'];
    final visited = <Uri>{};
    final result = <int, Observation>{};
    Uri? next = base;
    while (next != null) {
      if (next.origin != base.origin ||
          next.path != base.path ||
          next.userInfo.isNotEmpty ||
          !visited.add(next)) {
        throw const FormatException('Untrusted observation pagination');
      }
      final current = await _authService.getToken();
      if ((current == null ? null : 'Token $current') != initialSession) {
        throw StateError('Observation session changed');
      }
      final response = await _get(
        next,
        headers: headers,
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode == 401) {
        throw const HttpException('Observation session expired');
      }
      if (response.statusCode != 200)
        throw HttpException('Observations: ${response.statusCode}');
      final text = utf8.decode(response.bodyBytes);
      final page = text.length < 128 * 1024
          ? parseObservationBatch(text)
          : await compute(
              parseObservationBatch,
              text,
              debugLabel: 'observation-page',
            );
      for (final observation in page.items) {
        result[observation.id] = observation;
      }
      next = page.next == null ? null : base.resolve(page.next!);
    }
    final current = await _authService.getToken();
    if ((current == null ? null : 'Token $current') != initialSession)
      throw StateError('Observation session changed');
    return result.values.toList();
  }

  Future<ObservationPage> getMyObservationPage({String? nextUrl}) async {
    final base = Uri.parse('${AppConfig.apiUrl}/observation/mine/');
    final uri = nextUrl == null
        ? base.replace(queryParameters: {'page_size': '10'})
        : base.resolve(nextUrl);
    if (uri.origin != base.origin || uri.path != base.path) {
      throw const FormatException('Invalid observation pagination URL');
    }
    if (!await _authService.isLoggedIn()) {
      throw StateError('Authentication required');
    }
    final response = await _get(
      uri,
      headers: await _authService.getHeaders(),
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode == 401) {
      await _authService.handleUnauthorized();
      throw StateError('Session expired');
    }
    if (response.statusCode != 200) {
      throw HttpException('Observations: ${response.statusCode}');
    }
    return ObservationPage.fromJson(
      jsonDecode(utf8.decode(response.bodyBytes)),
    );
  }

  Future<List<Observation>> getObservations(int fieldFormId) =>
      _observationList(
        Uri.parse('${AppConfig.apiUrl}/field_form/$fieldFormId/observations/'),
      );

  Future<List<Map<String, dynamic>>> getMyObservations() async {
    try {
      final key = await _authService.getToken();
      if (key == null) return [];

      final response = await _get(
        Uri.parse('${AppConfig.apiUrl}/observation/mine/'),
        headers: await _authService.getHeaders(),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final decoded = json.decode(utf8.decode(response.bodyBytes));
        final List<dynamic> data = decoded is List
            ? decoded
            : (decoded['results'] ?? []);
        return data.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching my observations: $e');
      return [];
    }
  }

  Future<Project?> getProject(int projectId) async {
    final response = await _get(
      Uri.parse('${AppConfig.apiUrl}/project/$projectId/'),
      headers: await _authService.getHeaders(),
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final body = utf8.decode(response.bodyBytes);
      final data = json.decode(body) as Map<String, dynamic>;
      debugPrint(
        '[getProject] fuzzy=${data['fuzzy']}  fuzzy_resolution=${data['fuzzy_resolution']}  field_form=${data['field_form']}',
      );
      return Project.fromJson(data);
    }
    return null;
  }

  Future<String> getHexObservations(int fieldFormId, {int zoom = 11}) async {
    debugPrint(
      'Getting hex observations for field_form $fieldFormId at zoom $zoom',
    );

    final uri = Uri.parse(
      '${AppConfig.apiUrl}/field_form/$fieldFormId/observations/hex/',
    ).replace(queryParameters: {'zoom': zoom.toString()});

    final response = await _get(
      uri,
      headers: await _authService.getHeaders(),
    ).timeout(const Duration(seconds: 15));

    debugPrint('Hex observations response status: ${response.statusCode}');

    if (response.statusCode == 200) {
      return utf8.decode(response.bodyBytes);
    } else {
      throw Exception(
        'Failed to load hex observations: ${response.statusCode}',
      );
    }
  }

  Future<int?> getFieldFormIdFromProject(int projectId) async {
    final response = await _get(
      Uri.parse('${AppConfig.apiUrl}/project/$projectId/'),
      headers: await _authService.getHeaders(),
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      if (data['field_form'] != null) {
        return data['field_form'] as int?;
      }
    }
    return null;
  }

  Future<bool> deleteObservation(int observationId) async {
    final token = await _authService.getToken();
    if (token == null) throw Exception('No auth token available');

    final response = await http
        .delete(
          Uri.parse('${AppConfig.apiUrl}/observation/$observationId/'),
          headers: await _authService.getHeaders(),
        )
        .timeout(const Duration(seconds: 15));

    return response.statusCode == 204 || response.statusCode == 200;
  }

  Future<List<ObservationField>> getFieldFormQuestions(int fieldFormId) async {
    final url = '${AppConfig.apiUrl}/field_forms/$fieldFormId/?raw=true';
    debugPrint('[getFieldFormQuestions] GET $url');
    final response = await _get(
      Uri.parse(url),
      headers: await _authService.getHeaders(),
    ).timeout(const Duration(seconds: 15));

    debugPrint(
      '[getFieldFormQuestions] status=${response.statusCode}  body=${response.body.length > 200 ? response.body.substring(0, 200) : response.body}',
    );

    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));

      if (data['questions'] != null && data['questions'] is List) {
        final List<dynamic> questions = data['questions'];

        return questions.map((q) {
          final rawChoices = q['choices'] as List?;
          final choiceLabels = rawChoices?.map((e) {
            if (e is String) return e;
            if (e is Map) {
              return localizedText(e['label'] ?? e['value'] ?? e.toString());
            }
            return e.toString();
          }).toList();
          final choiceValues = rawChoices?.map((e) {
            if (e is String) return e;
            if (e is Map) return (e['value'] ?? e['label'] ?? e).toString();
            return e.toString();
          }).toList();

          final labelText = localizedText(q['question_text']);
          return ObservationField(
            id: q['id'] ?? 0,
            projectId: 0,
            key: q['id']?.toString() ?? '',
            label: labelText.isNotEmpty ? labelText : 'Campo ${q['id']}',
            fieldType: q['answer_type'] ?? 'STR',
            required: q['mandatory'] ?? false,
            choices: choiceLabels,
            choiceValues: choiceValues,
            order: q['order'] ?? 0,
            helpText: localizedText(q['question_help']),
            allowOther: q['allow_other'] ?? false,
          );
        }).toList();
      }

      return [];
    } else {
      throw Exception('Failed to load field form: ${response.statusCode}');
    }
  }

  /// Puntos ligeros para el mapa: GET /field_form/{id}/observations/map/
  /// Devuelve {id, lat, lon}[] sin datos de formulario.
  Future<List<Observation>> getMapObservations(int fieldFormId) =>
      _observationList(
        Uri.parse(
          '${AppConfig.apiUrl}/field_form/$fieldFormId/observations/map/',
        ),
      );

  /// The mine endpoint is the only exact-point source requested in diffuse mode.
  Future<List<Observation>> getMyObservationsForFieldForm(
    int fieldFormId,
  ) async {
    try {
      return await _observationList(
        Uri.parse(
          '${AppConfig.apiUrl}/field_form/$fieldFormId/observations/mine/',
        ),
      );
    } catch (error) {
      debugPrint('Personal map observations unavailable: ${error.runtimeType}');
      return [];
    }
  }

  /// Detalle completo de una observación: GET /observations/{id}/
  Future<Observation?> getObservationDetail(int observationId) async {
    debugPrint('[getObservationDetail] GET /observations/$observationId/');
    try {
      final response = await _get(
        Uri.parse('${AppConfig.apiUrl}/observations/$observationId/'),
        headers: await _authService.getHeaders(),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data =
            json.decode(utf8.decode(response.bodyBytes))
                as Map<String, dynamic>;
        return Observation.fromJson(data);
      }
    } catch (e) {
      debugPrint('[getObservationDetail] error: $e');
    }
    return null;
  }

  Future<bool> createObservation({
    required int fieldFormId,
    required double latitude,
    required double longitude,
    required Map<String, dynamic> data,
    Map<String, List<File>>? images,
    Map<String, File>? audios,
    DateTime? timestamp,
    String? expectedSessionToken,
  }) async {
    lastUploadUnauthorized = false;
    try {
      final key = await _authService.getToken();
      if (key == null ||
          (expectedSessionToken != null && key != expectedSessionToken)) {
        debugPrint('Observation upload requires the original session');
        return false;
      }

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${AppConfig.apiUrl}/observations/'),
      );

      request.headers.addAll(await _authService.getMultipartHeaders());
      // Pin the authenticated request to the session checked above.
      request.headers['Authorization'] = 'Token $key';
      request.headers['X-Api-Key'] = AppConfig.observationsApiKey;

      request.fields['field_form'] = fieldFormId.toString();
      request.fields['geoposition'] = 'POINT($longitude $latitude)';
      request.fields['timestamp'] = (timestamp ?? DateTime.now())
          .toUtc()
          .toIso8601String();

      // Solo claves numéricas (ids de pregunta): _formData también contiene
      // claves de control de la UI (_selected, _is_other, _other_text) que no
      // forman parte del contrato con el backend.
      final dataList = data.entries
          .where((e) => RegExp(r'^\d+$').hasMatch(e.key))
          .map(
            (e) => {
              'key': e.key,
              'value': e.value is List ? e.value : e.value.toString(),
            },
          )
          .toList();
      request.fields['data'] = jsonEncode(dataList);

      if (images != null) {
        for (var entry in images.entries) {
          for (var file in entry.value) {
            final stream = http.ByteStream(file.openRead());
            final length = await file.length();
            final multipartFile = http.MultipartFile(
              entry.key,
              stream,
              length,
              filename: file.path.split('/').last,
            );
            request.files.add(multipartFile);
          }
        }
      }

      if (audios != null) {
        for (var entry in audios.entries) {
          final file = entry.value;
          final stream = http.ByteStream(file.openRead());
          final length = await file.length();
          final multipartFile = http.MultipartFile(
            'audio_${entry.key}',
            stream,
            length,
            filename: file.path.split('/').last,
          );
          request.files.add(multipartFile);
        }
      }

      if (await _authService.getToken() != key) return false;
      final streamedResponse = await (client == null
          ? request.send()
          : client!.send(request));
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('Create observation response: ${response.statusCode}');
      lastUploadUnauthorized = response.statusCode == 401;

      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      debugPrint('Observation upload failed: ${e.runtimeType}');
      return false;
    }
  }
}

class ObservationBatch {
  final List<Observation> items;
  final String? next;
  const ObservationBatch(this.items, this.next);
}

ObservationBatch parseObservationBatch(String text) {
  final decoded = jsonDecode(text);
  final rows = decoded is List
      ? decoded
      : decoded is Map
      ? decoded['results']
      : null;
  if (rows is! List) throw const FormatException('Invalid observation list');
  return ObservationBatch([
    for (final row in rows)
      Observation.fromJson(Map<String, dynamic>.from(row as Map)),
  ], decoded is Map ? decoded['next'] as String? : null);
}

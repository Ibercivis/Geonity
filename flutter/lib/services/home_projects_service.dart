import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/home_projects.dart';
import 'auth_service.dart';
import 'observation_service.dart';

/// Reads the summary endpoint already used by Geonity, without changing the API
/// or loading complete observations just to render Home.
class HomeProjectsService {
  final http.Client? client;
  final AuthService auth;
  final Future<int> Function() _personalObservationCount;
  HomeProjectsService({
    this.client,
    AuthService? auth,
    Future<int> Function()? personalObservationCount,
  }) : auth = auth ?? AuthService(),
       _personalObservationCount =
           personalObservationCount ??
           (() async =>
               (await ObservationService().getMyObservationPage()).count);

  /// The bounded continue summary can omit older or finished participation.
  /// Only consult the first personal page/count when that summary has no proof.
  /// Let failures propagate: unknown history must never be interpreted as zero.
  Future<bool> hasPersonalHistory(List<HomeParticipation> summary) async {
    if (summary.any((e) => e.observationCount > 0 && !e.project.isDraft)) {
      return true;
    }
    return await _personalObservationCount() > 0;
  }

  /// Replaces (rather than duplicates) Home's existing catalog request, keeping
  /// embedded category labels without changing the shared Project parser.
  Future<HomeCatalog> getCatalog({void Function(dynamic)? onResponse}) async {
    try {
      final uri = Uri.parse('${AppConfig.apiUrl}/project/');
      final headers = await auth.getHeaders();
      final response =
          await (client == null
                  ? http.get(uri, headers: headers)
                  : client!.get(uri, headers: headers))
              .timeout(const Duration(seconds: 15));
      if (response.statusCode == 401) unawaited(auth.handleUnauthorized());
      if (response.statusCode != 200) {
        onResponse?.call(null);
        return const HomeCatalog();
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      onResponse?.call(decoded);
      final rows = decoded is List ? decoded : decoded['results'] ?? [];
      return HomeCatalog.fromJson(rows as List);
    } catch (error) {
      onResponse?.call(null);
      debugPrint('Home catalog unavailable: $error');
      return const HomeCatalog();
    }
  }

  Future<List<HomeParticipation>> getParticipation() async {
    if (!await auth.isLoggedIn()) return [];
    final uri = Uri.parse('${AppConfig.apiUrl}/home/continue/');
    final headers = await auth.getHeaders();
    final response =
        await (client == null
                ? http.get(uri, headers: headers)
                : client!.get(uri, headers: headers))
            .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw HttpException('Home participation: ${response.statusCode}');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    final rows = decoded is List
        ? decoded
        : decoded is Map
        ? decoded['results']
        : null;
    if (rows is! List) {
      throw const FormatException('Unexpected home participation response');
    }
    return rows
        .map(
          (row) =>
              HomeParticipation.fromJson(Map<String, dynamic>.from(row as Map)),
        )
        .toList();
  }
}

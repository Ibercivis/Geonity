import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/explore_projects.dart';
import 'auth_service.dart';

/// Follows only an actual next link. No invented query parameters or full crawl.
class ExploreProjectsService {
  final http.Client? client;
  ExploreProjectsService({this.client});

  Future<ExploreCatalog> nextPage(String next) async {
    final base = Uri.parse('${AppConfig.apiUrl}/project/');
    final uri = base.resolve(next);
    if (uri.origin != base.origin ||
        uri.path != base.path ||
        uri.userInfo.isNotEmpty) {
      throw const FormatException('Untrusted Explore next link');
    }
    final headers = await AuthService().getHeaders();
    final response =
        await (client == null
                ? http.get(uri, headers: headers)
                : client!.get(uri, headers: headers))
            .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw HttpException('Explore: ${response.statusCode}');
    }
    return ExploreCatalog.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
  }
}

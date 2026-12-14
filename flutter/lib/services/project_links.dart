import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

/// Stable public links never contain passwords, authentication or form payloads.
abstract final class ProjectLinks {
  static const _pendingKey = 'pending_project_link';
  static final Map<Object, int> _activeProjects = {};
  static int? get activeProjectId => _activeProjects.values.lastOrNull;
  static void registerDetail(Object owner, int id) =>
      _activeProjects[owner] = id;
  static void unregisterDetail(Object owner) => _activeProjects.remove(owner);

  static Uri projectUrl(int id) =>
      Uri.parse('${AppConfig.baseUrl}/projects/$id');

  static Uri shareUrl(int id) =>
      projectUrl(id).replace(queryParameters: {'app': '1'});

  /// Only accept the known domain or an internal Flutter route, with a positive ID.
  static int? projectId(String? location) {
    if (location == null) return null;
    final uri = Uri.tryParse(location);
    if (uri == null || uri.hasFragment || uri.userInfo.isNotEmpty) return null;
    if (uri.hasAuthority &&
        (uri.scheme != 'https' ||
            uri.host != Uri.parse(AppConfig.baseUrl).host ||
            uri.hasPort)) {
      return null;
    }
    if (!uri.hasAuthority && (uri.hasScheme || !location.startsWith('/'))) {
      return null;
    }
    final match = RegExp(r'^/projects/([1-9][0-9]*)/?$').firstMatch(uri.path);
    return match == null ? null : int.tryParse(match.group(1)!);
  }

  static Future<void> remember(int id) async {
    if (id > 0) {
      await (await SharedPreferences.getInstance()).setInt(_pendingKey, id);
    }
  }

  static Future<int?> takePending() async {
    final preferences = await SharedPreferences.getInstance();
    final id = preferences.getInt(_pendingKey);
    await preferences.remove(_pendingKey);
    return id != null && id > 0 ? id : null;
  }
}

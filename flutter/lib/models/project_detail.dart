import '../config/app_config.dart';
import '../utils/multilingual_utils.dart';

/// Detail-only interpretation of API metadata. Server authorization remains final.
class ProjectDetail {
  final int id;
  final Map<String, dynamic> data;
  final bool authenticated;
  final bool cached;

  const ProjectDetail({
    required this.id,
    required this.data,
    required this.authenticated,
    this.cached = false,
  });

  bool flag(String key) => data[key] == true;
  String get name => localizedText(data['name']);
  String get description => localizedText(data['description']);
  bool get isCreator => authenticated && !cached && flag('is_creator');
  bool get isAdmin => authenticated && !cached && flag('is_admin');
  bool get canManage => isCreator || isAdmin;
  bool get canDelete => isCreator;
  bool get isPrivate => flag('is_private');
  bool get isFinished => flag('ended');
  bool get isDraft => flag('draft');
  bool get statusKnown => !cached || data.containsKey('ended');
  bool get canAccess =>
      !isPrivate || (authenticated && (flag('is_member') || canManage));
  bool get canDownloadData =>
      authenticated &&
      !cached &&
      canAccess &&
      (canManage ||
          (!isPrivate &&
              !flag('private_data') &&
              !flag('fuzzy') &&
              !flag('is_fuzzy')));
  bool get canDownloadOffline => authenticated && !cached && canAccess && !isDraft;

  int? count(String key) =>
      cached ? null : (data[key] is num ? (data[key] as num).toInt() : null);

  String get creatorName {
    final creator = data['creator'];
    if (creator is! Map) return '';
    return (creator['username'] ?? '').toString().trim();
  }

  String get coverUrl {
    final covers = data['cover'];
    if (covers is! List || covers.isEmpty || covers.first is! Map) return '';
    return imageUrl((covers.first as Map)['image']);
  }

  static String imageUrl(dynamic path) {
    if (path is! String || path.trim().isEmpty) return '';
    final uri = Uri.tryParse(path);
    if (uri == null) return '';
    if (uri.hasScheme) {
      return ['https', 'http'].contains(uri.scheme) ? path : '';
    }
    return Uri.parse(
      AppConfig.baseUrl,
    ).resolve(path.startsWith('/') ? path : '/$path').toString();
  }
}

import '../config/app_config.dart';
import '../utils/multilingual_utils.dart';

class Organization {
  final int id;
  final String principalName;
  final String? logo;
  final String? cover;
  final String? description;
  final String? userRole;
  final List<int> typeIds;
  final List<String> typeNames;

  Organization({
    required this.id,
    required this.principalName,
    this.logo,
    this.cover,
    this.description,
    this.userRole,
    this.typeIds = const [],
    this.typeNames = const [],
  });

  // Getter de compatibilidad para código existente
  String get name => principalName;

  static String? imageUrl(dynamic value) {
    if (value is! String || value.trim().isEmpty) return null;
    final uri = Uri.tryParse(value);
    if (uri == null) return null;
    if (uri.hasScheme)
      return ['http', 'https'].contains(uri.scheme) ? value : null;
    return '${AppConfig.baseUrl}${value.startsWith('/') ? '' : '/'}$value';
  }

  factory Organization.fromJson(Map<String, dynamic> json) {
    final types = json['type'] is List ? json['type'] as List : const [];

    return Organization(
      id: json['id'] ?? 0,
      principalName:
          json['principalName'] ?? json['principal_name'] ?? json['name'] ?? '',
      logo: imageUrl(json['logo']),
      cover: imageUrl(json['cover']),
      typeIds: [
        for (final type in types)
          if (type is int)
            type
          else if (type is Map && type['id'] is int)
            type['id'] as int,
      ],
      typeNames: [
        for (final type in types)
          if (type is Map && type['type'] != null) localizedText(type['type']),
      ],
      description: json['description'] != null
          ? localizedText(json['description'])
          : null,
      userRole: json['user_role'] is Map
          ? localizedText(json['user_role'])
          : json['user_role'] as String?,
    );
  }

  static List<Organization> getMockOrganizations() {
    return [
      Organization(id: 1, principalName: 'Fundación\nIbercivis'),
      Organization(id: 2, principalName: 'Universidad\nde Deusto'),
      Organization(id: 3, principalName: 'CitSci UFABC'),
    ];
  }
}

/// The API supports both legacy lists and paginated observation responses.
class ObservationPage {
  final List<Map<String, dynamic>> items;
  final int count;
  final String? next;
  const ObservationPage({required this.items, required this.count, this.next});

  factory ObservationPage.fromJson(dynamic json) {
    final List<dynamic> rows;
    if (json is List) {
      rows = json;
    } else if (json is Map && json['results'] is List) {
      rows = json['results'] as List;
    } else {
      throw const FormatException('Unexpected observation response');
    }
    return ObservationPage(
      items: rows.map((row) => Map<String, dynamic>.from(row as Map)).toList(),
      count: json is Map
          ? (json['count'] as num?)?.toInt() ?? rows.length
          : rows.length,
      next: json is Map ? json['next'] as String? : null,
    );
  }
}

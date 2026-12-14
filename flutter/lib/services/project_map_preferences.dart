import 'package:shared_preferences/shared_preferences.dart';

enum ProjectBasemap { light, streets, satellite }

/// A device preference, deliberately separate from server scientific map data.
class ProjectMapPreferences {
  static Future<ProjectBasemap> basemap(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('project_map_style_$id');
    for (final style in ProjectBasemap.values) {
      if (saved == style.name) return style;
    }
    final legacy = prefs.getBool('project_map_satellite_$id');
    return legacy == null
        ? ProjectBasemap.light
        : legacy
        ? ProjectBasemap.satellite
        : ProjectBasemap.streets;
  }

  static Future<bool> satellite(int id) async =>
      await basemap(id) == ProjectBasemap.satellite;
  static Future<void> setSatellite(int id, bool value) async {
    await setBasemap(
      id,
      value ? ProjectBasemap.satellite : ProjectBasemap.streets,
    );
  }

  static Future<void> setBasemap(int id, ProjectBasemap value) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString('project_map_style_$id', value.name);
    if (!saved) throw StateError('map_preference_save');
    final compatible = await prefs.setBool(
      'project_map_satellite_$id',
      value == ProjectBasemap.satellite,
    );
    if (!compatible) throw StateError('map_preference_save');
  }
}

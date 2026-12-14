import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

class HomeGuidePreference {
  final String scope;
  final bool hidden;
  const HomeGuidePreference(this.scope, this.hidden);
}

/// Welcome belongs to the installation; the optional Home guide belongs to the
/// current account (or the separate guest scope). Neither infers participation.
class WelcomePreferences {
  static const resultKey = 'onboarding_v1_result';
  static const startedKey = 'onboarding_v1_started';
  final Future<SharedPreferences> Function() _preferences;
  final Future<String?> Function() _token;
  final Future<int?> Function() _userId;

  WelcomePreferences({
    Future<SharedPreferences> Function()? preferences,
    Future<String?> Function()? token,
    Future<int?> Function()? userId,
  }) : _preferences = preferences ?? SharedPreferences.getInstance,
       _token = token ?? AuthService().getToken,
       _userId = userId ?? AuthService().getUserId;

  Future<bool> shouldShowOnboarding() async {
    final prefs = await _preferences();
    if (prefs.getString(resultKey) != null) return false;
    // Home can write its legacy version marker behind the welcome overlay.
    // An interrupted first run must still resume welcome on the next launch.
    if (prefs.getBool(startedKey) == true) return true;
    final legacyUse =
        [
          'last_seen_version',
          'selected_locale',
          'theme_mode',
          AuthService.keyStorageKey,
        ].any((key) => (prefs.getString(key) ?? '').isNotEmpty) ||
        prefs.getKeys().any(
          (key) =>
              key.startsWith('project_editor_v1_') ||
              key.startsWith('project_editor_owner_'),
        );
    if (legacyUse) {
      _requireSaved(await prefs.setString(resultKey, 'existing_installation'));
      return false;
    }
    _requireSaved(await prefs.setBool(startedKey, true));
    return true;
  }

  Future<void> completeOnboarding({required bool skipped}) async {
    final prefs = await _preferences();
    _requireSaved(
      await prefs.setString(resultKey, skipped ? 'skipped' : 'completed'),
    );
  }

  Future<HomeGuidePreference?> loadHomeGuide() async {
    final prefs = await _preferences();
    final token = await _token();
    String scope;
    if (token == null || token.isEmpty) {
      scope = 'guest';
    } else {
      // Store only an account ID behind a digest, never another auth credential.
      // A new login resolves the same account ID, preserving its hidden choice.
      final cacheKey = 'welcome_account_${sha256.convert(utf8.encode(token))}';
      var id = prefs.getInt(cacheKey);
      if (id == null) {
        try {
          id = await _userId().timeout(const Duration(seconds: 15));
        } catch (_) {
          return null;
        }
        if (id == null || id <= 0 || await _token() != token) return null;
        _requireSaved(await prefs.setInt(cacheKey, id));
      }
      if (id <= 0) return null;
      scope = 'user_$id';
    }
    if (await _token() != token) return null;
    return HomeGuidePreference(scope, prefs.getBool(_guideKey(scope)) ?? false);
  }

  Future<void> hideHomeGuide(String scope) async {
    final prefs = await _preferences();
    _requireSaved(await prefs.setBool(_guideKey(scope), true));
  }

  static String _guideKey(String scope) {
    if (!RegExp(r'^(guest|user_[1-9][0-9]*)$').hasMatch(scope)) {
      throw ArgumentError.value(scope, 'scope');
    }
    return 'home_guide_hidden_v1_$scope';
  }

  static void _requireSaved(bool saved) {
    if (!saved) throw StateError('Welcome preferences could not be saved');
  }
}

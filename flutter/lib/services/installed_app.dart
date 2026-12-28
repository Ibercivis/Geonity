import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../config/app_config.dart';

/// Names this app and its installed version to the API, as
/// `geonity/<version>+<build number>`: the `name` and `version` of pubspec.yaml.
/// Every request to the API sends it, signed in or not. The phone reports the
/// version but not the name, so the name is written here.
Future<Map<String, String>> installedAppHeader() async {
  final installed = await PackageInfo.fromPlatform();
  return {'X-Citsci-App': 'geonity/${installed.version}+${installed.buildNumber}'};
}

/// Asks the API for the oldest build it accepts. True when this build is older.
/// False after any doubt: an API without the route, no network, or an answer
/// that makes no sense. Observations are also made with no network.
Future<bool> updateRequired() async {
  try {
    final response = await http
        .get(
          Uri.parse('${AppConfig.apiUrl}/minimum-app-build/'),
          headers: await installedAppHeader(),
        )
        .timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) return false;
    final answer = jsonDecode(response.body) as Map;
    final installed = int.parse((await PackageInfo.fromPlatform()).buildNumber);
    return installed < (answer['minimum_build'] as int);
  } catch (_) {
    return false;
  }
}

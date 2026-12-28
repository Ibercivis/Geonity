// The phone reports the version of the installed app, and Flutter's build
// writes that version from pubspec.yaml into the Android and iOS projects.
// Tests run with no phone, so [installAsInPubspec] reports it in its place.
import 'dart:io';

import 'package:package_info_plus/package_info_plus.dart';

/// The `name` and `version` lines of pubspec.yaml, as written there.
({String name, String version}) readPubspec() {
  final pubspec = File('pubspec.yaml').readAsStringSync();
  String line(String key) =>
      RegExp('^$key:\\s*(\\S+)', multiLine: true).firstMatch(pubspec)!.group(1)!;
  return (name: line('name'), version: line('version'));
}

/// Reports the version in pubspec.yaml as the installed one, as a build does.
void installAsInPubspec() {
  final [version, buildNumber] = readPubspec().version.split('+');
  install(version: version, buildNumber: buildNumber);
}

void install({String version = '1.4.0', required String buildNumber}) {
  PackageInfo.setMockInitialValues(
    appName: 'Geonity',
    packageName: 'es.ibercivis.geonity',
    version: version,
    buildNumber: buildNumber,
    buildSignature: '',
  );
}

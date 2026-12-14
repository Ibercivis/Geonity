import 'package:flutter/foundation.dart';

/// Each platform uses its own invitation for Telegram acquisition attribution.
Uri communityUri(String language, TargetPlatform platform, {bool web = kIsWeb}) {
  final spanish = language.toLowerCase().split(RegExp('[-_]')).first == 'es';
  final String invite;
  if (!web && platform == TargetPlatform.iOS) {
    invite = spanish ? 'okfAVDu73DI3ZTk8' : 'vaL896tT-0NhMDI0';
  } else if (!web && platform == TargetPlatform.android) {
    invite = spanish ? 'ee3ihR3S6IxmOWE8' : 'QF3C1_21md02ZWY0';
  } else {
    invite = spanish ? 'XqsG158rR8AzZTg0' : 'wyazWQ7OYDwwM2Q0';
  }
  return Uri.parse('https://t.me/+$invite');
}

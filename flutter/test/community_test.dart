import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/config/community.dart';

void main() {
  test('community invitations preserve language and platform attribution', () {
    const invitations = {
      TargetPlatform.iOS: ['okfAVDu73DI3ZTk8', 'vaL896tT-0NhMDI0'],
      TargetPlatform.android: ['ee3ihR3S6IxmOWE8', 'QF3C1_21md02ZWY0'],
      TargetPlatform.windows: ['XqsG158rR8AzZTg0', 'wyazWQ7OYDwwM2Q0'],
    };
    for (final entry in invitations.entries) {
      for (final language in ['es', 'es-ES', 'en', 'it', 'pt']) {
        final expected = entry.value[language.startsWith('es') ? 0 : 1];
        expect(communityUri(language, entry.key, web: false).toString(),
            'https://t.me/+$expected');
      }
    }
    expect(
      communityUri('es', TargetPlatform.android, web: true).toString(),
      'https://t.me/+XqsG158rR8AzZTg0',
    );
    expect(
      communityUri('en', TargetPlatform.iOS, web: true).toString(),
      'https://t.me/+wyazWQ7OYDwwM2Q0',
    );
  });
}

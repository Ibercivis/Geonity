// What the app stores about an observation that it keeps on the phone.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/services/offline_service.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MethodCall insert;

  setUp(() {
    databaseFactory = databaseFactorySqflitePlugin;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('com.tekartik.sqflite'), (call) async {
      switch (call.method) {
        case 'getDatabasesPath':
          return '/databases';
        case 'openDatabase':
          return 1;
        case 'query':
          return {
            'columns': ['user_version'],
            'rows': [[5]],
          };
        case 'insert':
          insert = call;
          return 1;
      }
      return null;
    });
  });

  test('the date is in UTC, so the time zone of the phone does not change it', () async {
    final before = DateTime.now();
    await OfflineService().enqueueObservation(
      fieldFormId: 1,
      projectId: 1,
      latitude: 41.6,
      longitude: -0.9,
      data: {},
    );

    final stored = (insert.arguments['arguments'] as List)
        .whereType<String>()
        .map(DateTime.tryParse)
        .nonNulls
        .single;
    expect(stored.isUtc, isTrue);
    expect(stored.difference(before).inMinutes, 0);
  });
}

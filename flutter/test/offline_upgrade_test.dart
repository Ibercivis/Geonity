// What the update of the app does with the observations that an older build
// left on the phone. The database is simulated: it records the SQL.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/services/offline_service.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an update from version 4 gives each pending observation its own identifier', () async {
    final calls = <(String, List<Object?>)>[];
    databaseFactory = databaseFactorySqflitePlugin;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('com.tekartik.sqflite'), (call) async {
      final arguments = call.arguments;
      final sql = (arguments is Map ? arguments['sql'] : null) as String? ?? '';
      if (sql.isNotEmpty) {
        calls.add((sql, (arguments['arguments'] as List?) ?? const []));
      }
      return switch (call.method) {
        'getDatabasesPath' => '/databases',
        'openDatabase' => 1,
        'query' when sql.contains('user_version') => {
            'columns': ['user_version'],
            'rows': [[4]],
          },
        'query' when sql.contains('client_uuid IS NULL') => {
            'columns': ['id'],
            'rows': [[7], [8]],
          },
        'query' => {'columns': <String>[], 'rows': <List<Object?>>[]},
        'update' => 1,
        _ => null,
      };
    });

    await OfflineService().getPendingObservations();

    final statements = [for (final (sql, _) in calls) sql];
    final column = statements
        .indexOf('ALTER TABLE pending_observations ADD COLUMN client_uuid TEXT');
    final identified = [
      for (final (sql, arguments) in calls)
        if (sql.startsWith('UPDATE pending_observations SET client_uuid')) arguments,
    ];
    expect(statements, contains('UPDATE pending_observations SET attempts = 0'));
    expect(column, isNot(-1));
    expect(statements.indexWhere((sql) => sql.contains('client_uuid IS NULL')),
        greaterThan(column));
    expect([for (final arguments in identified) arguments.last], [7, 8]);
    expect({for (final arguments in identified) arguments.first}, hasLength(2));
    for (final arguments in identified) {
      expect(Uuid.isValidUUID(fromString: arguments.first as String), isTrue);
    }
  });
}

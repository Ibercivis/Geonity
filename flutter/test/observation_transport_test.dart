import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geonity/services/observation_service.dart';
import 'package:geonity/widgets/read_only_value_field.dart';

void main() {
  setUp(
    () => SharedPreferences.setMockInitialValues({'auth_key': 'test-session'}),
  );
  test(
    'map pagination deduplicates points without losing subsequent pages',
    () async {
      var calls = 0;
      final client = MockClient((request) async {
        calls++;
        expect(request.headers['Authorization'], 'Token test-session');
        return http.Response(
          jsonEncode({
            'results': calls == 1
                ? [
                    {'id': 1, 'lat': 40, 'lon': -3},
                  ]
                : [
                    {'id': 1, 'lat': 40, 'lon': -3},
                    {'id': 2, 'lat': 41, 'lon': -2},
                  ],
            'next': calls == 1 ? '?page=2' : null,
          }),
          200,
        );
      });
      addTearDown(client.close);
      final points = await ObservationService(
        client: client,
      ).getMapObservations(7);
      expect(points.map((p) => p.id), [1, 2]);
      expect(calls, 2);
    },
  );
  test(
    'a foreign next link is rejected before credentials can be sent',
    () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response(
          '{"results":[],"next":"https://foreign.invalid/steal"}',
          200,
        );
      });
      addTearDown(client.close);
      await expectLater(
        ObservationService(client: client).getMapObservations(7),
        throwsFormatException,
      );
      expect(calls, 1);
    },
  );
  test('an account change invalidates an in-flight map response', () async {
    final client = MockClient((_) async {
      await (await SharedPreferences.getInstance()).setString(
        'auth_key',
        'different-test-session',
      );
      return http.Response('[{"id":1,"lat":40,"lon":-3}]', 200);
    });
    addTearDown(client.close);
    await expectLater(
      ObservationService(client: client).getMapObservations(7),
      throwsStateError,
    );
  });
  test(
    'queued timestamp and original session reach the actual multipart request',
    () async {
      var calls = 0;
      final client = MockClient((request) async {
        calls++;
        expect(request.headers['Authorization'], 'Token test-session');
        expect(request.body, contains('2026-01-02T11:00:00.000Z'));
        return http.Response('{}', 201);
      });
      addTearDown(client.close);
      final service = ObservationService(client: client);
      expect(
        await service.createObservation(
          fieldFormId: 7,
          latitude: 40,
          longitude: -3,
          data: {'12': 'sample'},
          timestamp: DateTime.utc(2026, 1, 2, 11),
          expectedSessionToken: 'test-session',
        ),
        true,
      );
      expect(
        await service.createObservation(
          fieldFormId: 7,
          latitude: 40,
          longitude: -3,
          data: {},
          expectedSessionToken: 'old-test-session',
        ),
        false,
      );
      expect(calls, 1);
    },
  );
  testWidgets(
    'picker fields retain their controller, update value and release it',
    (tester) async {
      Widget app(String value) => MaterialApp(
        home: Scaffold(
          body: Form(
            child: ReadOnlyValueField(
              value: value,
              decoration: const InputDecoration(labelText: 'Fecha'),
            ),
          ),
        ),
      );
      await tester.pumpWidget(app('2026-01-02'));
      final controller = tester
          .widget<TextFormField>(find.byType(TextFormField))
          .controller!;
      await tester.pumpWidget(app('2026-01-03'));
      await tester.pumpAndSettle();
      expect(
        identical(
          tester.widget<TextFormField>(find.byType(TextFormField)).controller,
          controller,
        ),
        true,
      );
      expect(find.text('2026-01-03'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(() => controller.addListener(() {}), throwsFlutterError);
    },
  );
}

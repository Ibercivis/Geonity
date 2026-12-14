import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:geonity/services/organization_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(
    () => SharedPreferences.setMockInitialValues({'auth_key': 'fixture-token'}),
  );

  test(
    'multipart preserves repeated type fields and encodes countries as JSON without requiring images',
    () async {
      late http.Request captured;
      final service = OrganizationService(
        client: MockClient((request) async {
          captured = request;
          return http.Response('{}', 201);
        }),
      );
      final success = await service.createOrganization(
        principalName: 'Fixture entity',
        description: jsonEncode({'default': '<p>Fixture description</p>'}),
        typeIds: [1, 2],
        isGlobal: false,
        countries: ['ES', 'PT'],
      );
      expect(success, true);
      final body = captured.body;
      expect(RegExp('name="type"').allMatches(body).length, 2);
      expect(body, isNot(contains('type[0]')));
      expect(body, contains('name="countries"'));
      expect(body, contains('["ES","PT"]'));
      expect(body, isNot(contains('filename=')));
      expect(body, isNot(contains('contactName')));
    },
  );

  test(
    'directory follows server pages and rejects external next URLs before sending headers',
    () async {
      var calls = 0;
      final service = OrganizationService(
        client: MockClient((request) async {
          calls++;
          return http.Response(
            jsonEncode({
              'results': [
                {'id': calls, 'principalName': 'Entity $calls'},
              ],
              'next': calls == 1 ? '${request.url.path}?page=2' : null,
            }),
            200,
          );
        }),
      );
      expect(
        (await service.getOrganizations(
          throwOnError: true,
        )).map((org) => org.id),
        [1, 2],
      );
      expect(calls, 2);
      calls = 0;
      final unsafe = OrganizationService(
        client: MockClient((request) async {
          calls++;
          return http.Response(
            jsonEncode({
              'results': [],
              'next': 'https://invalid.example/steal',
            }),
            200,
          );
        }),
      );
      await expectLater(
        unsafe.getOrganizations(throwOnError: true),
        throwsFormatException,
      );
      expect(calls, 1);
    },
  );

  test(
    'server field errors remain field errors and never report creation success',
    () async {
      final service = OrganizationService(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'principalName': ['Name already exists'],
            }),
            400,
          ),
        ),
      );
      expect(
        await service.createOrganization(
          principalName: 'Existing',
          typeIds: [1],
        ),
        false,
      );
      expect(service.lastFieldErrors['principalName'], 'Name already exists');
    },
  );
}

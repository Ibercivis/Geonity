// What the app understands from the answer to an upload. An observation kept on
// the phone is skipped after five refusals, so only a refusal of the
// observation itself may count as one.
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/services/auth_service.dart';
import 'package:geonity/services/observation_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'installed_version.dart';

void main() {
  setUp(installAsInPubspec);

  Future<UploadResult> upload(http.Response Function() answer, {String? token = 'a-token'}) {
    SharedPreferences.setMockInitialValues({
      if (token != null) AuthService.keyStorageKey: token,
    });
    return http.runWithClient(
      () => ObservationService()
          .uploadObservation(fieldFormId: 1, latitude: 41.6, longitude: -0.9, data: {}),
      () => MockClient((_) async => answer()),
    );
  }

  test('a 201 is a sent observation', () async {
    expect(await upload(() => http.Response('{}', 201)), UploadResult.sent);
  });

  for (final status in [400, 403]) {
    test('a $status is a refusal of the observation', () async {
      expect(await upload(() => http.Response('{}', status)), UploadResult.refused);
    });
  }

  for (final status in [401, 429, 500, 503]) {
    test('a $status leaves the observation for later', () async {
      expect(await upload(() => http.Response('{}', status)), UploadResult.tryLater);
    });
  }

  test('no network leaves the observation for later', () async {
    expect(
      await upload(() => throw http.ClientException('no route to host')),
      UploadResult.tryLater,
    );
  });

  test('without a signed-in user the observation is left for later', () async {
    expect(
      await upload(() => http.Response('{}', 201), token: null),
      UploadResult.tryLater,
    );
  });

  test('an observation kept on the phone is sent with the date it was made', () async {
    SharedPreferences.setMockInitialValues({AuthService.keyStorageKey: 'a-token'});
    late String sent;
    await http.runWithClient(
      () => ObservationService().uploadObservation(
        fieldFormId: 1,
        latitude: 41.6,
        longitude: -0.9,
        data: {},
        recordedAt: DateTime.utc(2026, 11, 3, 9, 30),
      ),
      () => MockClient((request) async {
        sent = request.body;
        return http.Response('{}', 201);
      }),
    );
    expect(sent, contains('2026-11-03T09:30:00.000Z'));
  });
}

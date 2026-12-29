// What the app understands from the answer to an upload. An observation kept on
// the phone is skipped after five refusals, so only a refusal of the
// observation itself may count as one.
import 'dart:async';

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

  for (final status in [408, 500, 503]) {
    test('a $status leaves the observation for later', () async {
      expect(await upload(() => http.Response('{}', status)), UploadResult.tryLater);
    });
  }

  for (final status in [401, 429]) {
    test('a $status leaves every observation for later', () async {
      expect(await upload(() => http.Response('{}', status)), UploadResult.stopSync);
    });
  }

  test('no network leaves the observation for later', () async {
    expect(
      await upload(() => throw http.ClientException('no route to host')),
      UploadResult.tryLater,
    );
  });

  testWidgets('an upload with no answer is cancelled and left for later', (tester) async {
    SharedPreferences.setMockInitialValues({AuthService.keyStorageKey: 'a-token'});
    var cancelled = false;
    UploadResult? result;
    await http.runWithClient(
      () async {
        unawaited(ObservationService()
            .uploadObservation(fieldFormId: 1, latitude: 41.6, longitude: -0.9, data: {})
            .then((r) => result = r));
        await tester.pump(ObservationService.uploadLimit - const Duration(seconds: 1));
        expect(result, isNull);

        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
      },
      () => MockClient.streaming((request, _) async {
        await (request as http.Abortable).abortTrigger;
        cancelled = true;
        throw http.RequestAbortedException(request.url);
      }),
    );
    expect(cancelled, isTrue);
    expect(result, UploadResult.tryLater);
  });

  test('without a signed-in user every observation is left for later', () async {
    expect(
      await upload(() => http.Response('{}', 201), token: null),
      UploadResult.stopSync,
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

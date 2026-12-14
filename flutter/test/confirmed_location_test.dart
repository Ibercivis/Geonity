import 'package:flutter_test/flutter_test.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geonity/screens/add_observation_screen.dart';
import 'package:geonity/services/observation_location_controller.dart';
import 'observation_capture_test.dart' as f;

void main() {
  for (final online in [true, false]) {
    testWidgets(
      'submission preserves confirmed coordinates across connectivity await, online=$online',
      (tester) async {
        final source = f.CapturePositions();
        final uploads = f.CaptureUploads();
        final queue = f.CaptureOffline();
        final connected = Completer<bool>();
        late ObservationLocationController location;
        await tester.pumpWidget(
          f.captureApp(
            Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddObservationScreen(
                        fieldFormId: 1,
                        projectId: 1,
                        latitude: 41,
                        longitude: -1,
                        fields: const [],
                        showPostMessage: false,
                        initialPosition: f.captureFix(accuracy: 26),
                        positionSource: source,
                        observationService: uploads,
                        offlineService: queue,
                        connectionCheck: () => connected.future,
                        mapBuilder: (context, value, satellite) {
                          location = value;
                          return f.captureMap(context, value, satellite);
                        },
                      ),
                    ),
                  ),
                  child: const Text('Open form'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open form'));
        await tester.pumpAndSettle();
        location.confirm();
        await tester.pump();
        await tester.tap(find.text('Enviar observación'));
        await tester.pump();
        source.events.add(f.captureFix(latitude: 45, accuracy: 2));
        await tester.pump(const Duration(seconds: 1));
        expect(location.selection.latitude, 41);
        connected.complete(online);
        await tester.pumpAndSettle();
        expect(online ? uploads.latitude : queue.latitude, 41);
        expect(online ? uploads.longitude : queue.longitude, -1);
        expect(online ? uploads.calls : queue.calls, 1);
        await tester.pumpWidget(const SizedBox());
        await source.events.close();
      },
    );
  }
  test(
    'confirmed GPS snapshot survives pending fixes, newer fixes, stale time and lifecycle restart',
    () async {
      var now = DateTime(2026, 11, 24, 12);
      final source = f.CapturePositions();
      final location = ObservationLocationController(
        selection: ObservationLocationSelection(
          41,
          -1,
          fix: f.captureFix(time: now, accuracy: 26),
        ),
        source: source,
        now: () => now,
      );
      await location.start();
      source.events.add(f.captureFix(latitude: 42, time: now));
      await Future<void>.delayed(Duration.zero);
      final saved = location.confirm();
      location.refresh();
      expect(saved.latitude, 41);
      expect(location.latestFix!.latitude, 42);
      expect(location.selection.latitude, 41);
      expect(location.accuracy, 26);
      final trace = <Map<String, dynamic>>[];
      for (var i = 0; i < 5; i++) {
        now = now.add(const Duration(minutes: 1));
        source.events.add(
          f.captureFix(latitude: 43 + i / 10, time: now, accuracy: 3),
        );
        await Future<void>.delayed(Duration.zero);
        location.refresh();
        expect(location.selection, same(saved));
        expect(location.selection.fix!.timestamp, DateTime(2026, 11, 24, 12));
        expect(location.accuracy, 26);
        trace.add({
          'liveLatitude': location.latestFix!.latitude,
          'confirmedLatitude': location.selection.latitude,
          'confirmedLongitude': location.selection.longitude,
          'savedAccuracyMeters': location.accuracy,
        });
      }
      await location.pause();
      await location.start();
      await location.recenter();
      location.selectManual(45, -3);
      expect(location.selection, same(saved));
      now = now.add(const Duration(minutes: 10));
      location.refresh();
      expect(location.confirmed, true);
      expect(location.accuracy, 26);
      await Directory('build/final-ux').create(recursive: true);
      await File('build/final-ux/confirmed-location-proof.json').writeAsString(
        jsonEncode({
          'source':
              'controlled GPS stream in automated test; not a field observation',
          'subsequentReadings': trace,
          'stillConfirmedAfterRestartAndTenMinutes': location.confirmed,
        }),
      );
      location.dispose();
      await source.events.close();
    },
  );

  test(
    'editor starts at confirmed point, proposes GPS or manual coordinates and cancels without mutating form',
    () async {
      final now = DateTime(2026, 11, 24, 12);
      final saved = ObservationLocationSelection(
        41,
        -1,
        fix: f.captureFix(time: now, accuracy: 26),
      ).confirmedCopy(now);
      final source = f.CapturePositions();
      final form = ObservationLocationController(
        selection: saved,
        source: source,
        now: () => now,
      );
      final editor = ObservationLocationController(
        selection: saved,
        editing: true,
        source: source,
        now: () => now,
      );
      await editor.start();
      source.events.add(f.captureFix(latitude: 42, time: now, accuracy: 4));
      await Future<void>.delayed(Duration.zero);
      editor.refresh();
      expect(editor.selection, same(saved));
      await editor.recenter();
      expect(editor.selection.latitude, 42);
      expect(editor.confirmed, false);
      expect(form.selection, same(saved));
      editor.selectManual(43, -2);
      expect(editor.accuracy, isNull);
      expect(editor.selection.fix, isNull);
      final replacement = editor.confirm();
      expect(form.selection, same(saved));
      form.useSelection(replacement);
      expect(form.selection.latitude, 43);
      expect(form.manual, true);
      expect(form.confirmed, true);
      expect(form.accuracy, isNull);
      editor.dispose();
      form.dispose();
      await source.events.close();
    },
  );
}

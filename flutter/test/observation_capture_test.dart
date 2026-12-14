import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/models/observation_field.dart';
import 'package:geonity/screens/add_observation_screen.dart';
import 'package:geonity/screens/adjust_observation_location_screen.dart';
import 'package:geonity/services/observation_location_controller.dart';
import 'package:geonity/services/observation_service.dart';
import 'package:geonity/services/offline_service.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/widgets/observation_question_card.dart';

class CapturePositions implements ObservationPositionSource {
  bool services = true;
  LocationPermission access = LocationPermission.whileInUse;
  int listeners = 0;
  int requests = 0;
  late final events = StreamController<Position>.broadcast(
    onListen: () => listeners++,
    onCancel: () => listeners--,
  );
  @override
  Future<bool> enabled() async => services;
  @override
  Future<LocationPermission> permission() async => access;
  @override
  Future<LocationPermission> requestPermission() async {
    requests++;
    return access;
  }

  @override
  Stream<Position> positions() => events.stream;
}

Position captureFix({
  double accuracy = 5,
  double latitude = 41,
  DateTime? time,
}) => Position(
  longitude: -1,
  latitude: latitude,
  timestamp: time ?? DateTime.now(),
  accuracy: accuracy,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

ObservationField captureField(
  int id,
  String type, {
  bool required = false,
  String? label,
  String help = '',
}) => ObservationField(
  id: id,
  projectId: 1,
  key: 'field$id',
  label: label ?? 'Pregunta $type',
  fieldType: type,
  required: required,
  order: id,
  helpText: help,
  choices: type.contains('CHOICE') ? ['Uno', 'Dos'] : null,
  choiceValues: type.contains('CHOICE') ? ['one', 'two'] : null,
);

Widget captureMap(
  BuildContext context,
  ObservationLocationController location,
  bool satellite,
) => ColoredBox(
  color: const Color(0xFFE8EDF2),
  child: Center(
    child: TextButton(
      key: const ValueKey('choose-test-point'),
      onPressed: () => location.selectManual(42, -2),
      child: const Text('Seleccionar punto de prueba'),
    ),
  ),
);

Widget captureApp(Widget home, {double scale = 1, bool dark = false}) =>
    MaterialApp(
      locale: const Locale('es'),
      theme: dark ? AppTheme.dark : AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: home,
    );

class CaptureUploads extends ObservationService {
  int calls = 0;
  Map<String, dynamic>? data;
  double? latitude;
  double? longitude;
  Map<String, List<File>>? images;
  Completer<bool>? pending;
  @override
  Future<bool> createObservation({
    required int fieldFormId,
    required double latitude,
    required double longitude,
    required Map<String, dynamic> data,
    Map<String, List<File>>? images,
    Map<String, File>? audios,
    DateTime? timestamp,
    String? expectedSessionToken,
  }) {
    calls++;
    this.data = Map.of(data);
    this.latitude = latitude;
    this.longitude = longitude;
    this.images = images == null
        ? null
        : {for (final entry in images.entries) entry.key: List.of(entry.value)};
    return pending?.future ?? Future.value(false);
  }
}

class CaptureOffline implements OfflineService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  int calls = 0;
  double? latitude;
  double? longitude;
  Map<String, dynamic>? data;
  @override
  Future<int> enqueueObservation({
    required int fieldFormId,
    required int projectId,
    required double latitude,
    required double longitude,
    required Map<String, dynamic> data,
    Map<String, List<File>>? images,
    Map<String, File>? audios,
  }) async {
    calls++;
    this.latitude = latitude;
    this.longitude = longitude;
    this.data = Map.of(data);
    return 77;
  }
}

void main() {
  testWidgets(
    'multiple images can be added, replaced and removed without changing originals',
    (tester) async {
      final source = CapturePositions();
      final uploads = CaptureUploads();
      final files = <File>[];
      late List<int> originalBytes;
      late Directory directory;
      await tester.runAsync(() async {
        directory = await Directory(
          'build',
        ).createTemp('observation-test-media-');
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        canvas.drawRect(
          const Rect.fromLTWH(0, 0, 8, 8),
          Paint()..color = Colors.blue,
        );
        final picture = recorder.endRecording();
        final image = await picture.toImage(8, 8);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        originalBytes = bytes!.buffer.asUint8List();
        for (var i = 0; i < 3; i++) {
          files.add(
            await File(
              '${directory.path}/image$i.png',
            ).writeAsBytes(originalBytes),
          );
        }
        image.dispose();
        picture.dispose();
      });
      var picks = 0;
      await tester.pumpWidget(
        captureApp(
          AddObservationScreen(
            fieldFormId: 1,
            projectId: 1,
            latitude: 41,
            longitude: -1,
            fields: [captureField(1, 'IMG', required: true)],
            positionSource: source,
            mapBuilder: captureMap,
            observationService: uploads,
            connectionCheck: () async => true,
            imagePicker: (_) async => files[picks++],
          ),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> pick(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          await tester.tap(find.text('Elegir de galería'));
          await Future<void>.delayed(const Duration(milliseconds: 30));
        });
        await tester.pumpAndSettle();
        for (var attempt = 0; attempt < 20; attempt++) {
          final submit = tester.widget<FilledButton>(
            find.byWidgetPredicate((widget) => widget is FilledButton),
          );
          if (submit.onPressed != null) break;
          await tester.runAsync(
            () async => Future<void>.delayed(const Duration(milliseconds: 25)),
          );
          await tester.pumpAndSettle();
        }
      }

      await pick(find.text('Agregar imagen'));
      await pick(find.text('Agregar imagen'));
      expect(find.byType(Image), findsNWidgets(2));
      await pick(find.byTooltip('Reemplazar imagen').first);
      await tester.tap(find.byTooltip('Borrar').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enviar observación'));
      await tester.pumpAndSettle();
      expect(uploads.images?['1']?.map((file) => file.path), [files[2].path]);
      await tester.pumpWidget(const SizedBox());
      await source.events.close();
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
      await tester.runAsync(() async {
        for (final file in files) {
          expect(await file.readAsBytes(), originalBytes);
        }
        // Kept under ignored build/: the native Windows codec can retain a file
        // mapping until the test engine closes. No user media is read or removed.
      });
    },
  );

  testWidgets(
    'offline submission preserves answers and closes only after the queue confirms',
    (tester) async {
      final source = CapturePositions();
      final offline = CaptureOffline();
      await tester.pumpWidget(
        captureApp(
          AddObservationScreen(
            fieldFormId: 1,
            projectId: 1,
            latitude: 41,
            longitude: -1,
            fields: [captureField(1, 'STR')],
            positionSource: source,
            mapBuilder: captureMap,
            offlineService: offline,
            connectionCheck: () async => false,
            showPostMessage: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Dato offline');
      await tester.tap(find.text('Enviar observación'));
      await tester.pumpAndSettle();
      expect(offline.calls, 1);
      expect(offline.data?['1'], 'Dato offline');
      await tester.pumpWidget(const SizedBox());
      await source.events.close();
    },
  );
  test(
    'coalesces GPS, preserves manual point, rejects old fixes and expires accuracy',
    () async {
      final source = CapturePositions();
      var now = DateTime(2026, 11, 23, 12);
      final location = ObservationLocationController(
        selection: const ObservationLocationSelection(40, -1),
        source: source,
        now: () => now,
      );
      addTearDown(() async {
        location.dispose();
        await source.events.close();
      });
      await location.start();
      await location.start();
      expect(source.listeners, 1);
      source.events.add(captureFix(time: now));
      source.events.add(captureFix(time: now, accuracy: 8, latitude: 41.1));
      await Future<void>.delayed(Duration.zero);
      expect(location.selection.latitude, 40);
      location.refresh();
      expect(location.selection.latitude, 41.1);
      expect(location.accuracy, 8);
      location.selectManual(42, -2);
      source.events.add(captureFix(time: now, latitude: 43));
      await Future<void>.delayed(Duration.zero);
      location.refresh();
      expect(location.selection.latitude, 42);
      expect(location.accuracy, isNull);
      await location.recenter();
      expect(location.manual, false);
      expect(location.selection.latitude, 43);
      source.events.add(
        captureFix(
          time: now.subtract(const Duration(seconds: 10)),
          latitude: 44,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      location.refresh();
      expect(location.selection.latitude, 43);
      now = now.add(const Duration(seconds: 31));
      location.refresh();
      expect(location.status, ObservationLocationStatus.stale);
      expect(location.accuracy, isNull);
      await location.pause();
      expect(source.listeners, 0);
    },
  );

  test(
    'zero accuracy is unknown; denied and disabled states retain the chosen point',
    () async {
      final source = CapturePositions()..access = LocationPermission.denied;
      final location = ObservationLocationController(
        selection: ObservationLocationSelection(
          42,
          -2,
          fix: captureFix(accuracy: 0),
        ),
        source: source,
      );
      addTearDown(() async {
        location.dispose();
        await source.events.close();
      });
      expect(location.accuracy, isNull);
      await location.start();
      expect(location.status, ObservationLocationStatus.denied);
      expect(source.requests, 0);
      await location.pause();
      source.services = false;
      await location.start();
      expect(location.status, ObservationLocationStatus.disabled);
      expect(location.selection.latitude, 42);
    },
  );

  test(
    'recentering a manual point without a fix waits for fresh GPS before changing source',
    () async {
      final source = CapturePositions();
      final location = ObservationLocationController(
        selection: const ObservationLocationSelection(42, -2, manual: true),
        source: source,
      );
      addTearDown(() async {
        location.dispose();
        await source.events.close();
      });
      await location.recenter();
      expect(location.manual, true);
      expect(location.accuracy, isNull);
      source.events.add(captureFix(latitude: 43));
      await Future<void>.delayed(Duration.zero);
      location.refresh();
      expect(location.manual, false);
      expect(location.selection.latitude, 43);
    },
  );

  testWidgets(
    'expanded map confirms or cancels without losing text and does not upload',
    (tester) async {
      final source = CapturePositions();
      final uploads = CaptureUploads();
      await tester.pumpWidget(
        captureApp(
          AddObservationScreen(
            fieldFormId: 1,
            projectId: 1,
            latitude: 41,
            longitude: -1,
            fields: [captureField(1, 'STR')],
            positionSource: source,
            mapBuilder: captureMap,
            observationService: uploads,
            connectionCheck: () async => true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(TextFormField));
      await tester.enterText(
        find.byType(TextFormField),
        'Respuesta conservada',
      );
      await tester.ensureVisible(find.byTooltip('Ampliar y ajustar ubicación'));
      Future<void> navigate(Finder target) async {
        // Stream cancellation / route continuations also run on the real event loop.
        await tester.runAsync(() async {
          await tester.tap(target);
          await Future<void>.delayed(Duration.zero);
        });
        await tester.pumpAndSettle();
        await tester.runAsync(() async => Future<void>.delayed(Duration.zero));
        await tester.pumpAndSettle();
      }

      await navigate(find.byTooltip('Ampliar y ajustar ubicación'));
      expect(find.byType(AdjustObservationLocationScreen), findsOneWidget);
      expect(source.listeners, 1);
      await tester.tap(find.byKey(const ValueKey('choose-test-point')).last);
      await navigate(find.text('Usar esta ubicación'));
      expect(find.text('Respuesta conservada'), findsOneWidget);
      expect(find.text('Ubicación seleccionada manualmente'), findsOneWidget);
      await navigate(find.byTooltip('Ampliar y ajustar ubicación'));
      await navigate(find.byTooltip('Atrás'));
      expect(uploads.calls, 0);
      expect(source.listeners, 1);
      await tester.tap(find.text('Enviar observación'));
      await tester.pumpAndSettle();
      expect(uploads.data?['1'], 'Respuesta conservada');
      expect(uploads.latitude, 42);
      expect(find.text('Respuesta conservada'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await source.events.close();
    },
  );

  testWidgets(
    'eight real types fit narrow scaled dark screens; required errors scroll to the question',
    (tester) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final source = CapturePositions();
      final uploads = CaptureUploads();
      final types = [
        'STR',
        'NUM',
        'DATE',
        'IMG',
        'AUDIO',
        'CHOICE',
        'MCHOICE',
        'QR',
      ];
      await tester.pumpWidget(
        captureApp(
          AddObservationScreen(
            fieldFormId: 1,
            projectId: 1,
            latitude: 41,
            longitude: -1,
            fields: [
              for (var i = 0; i < types.length; i++)
                captureField(
                  i,
                  types[i],
                  required: types[i] == 'IMG',
                  label:
                      'Una pregunta larga que debe ocupar varias líneas: ${types[i]}',
                ),
            ],
            positionSource: source,
            mapBuilder: captureMap,
            observationService: uploads,
          ),
          scale: 2,
          dark: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ObservationQuestionCard), findsNWidgets(8));
      final icons = tester
          .widgetList<Icon>(
            find.descendant(
              of: find.byType(ObservationQuestionCard),
              matching: find.byType(Icon),
            ),
          )
          .where((icon) => icon.size == 19);
      expect(icons.map((icon) => icon.icon).toSet().length, 8);
      await tester.tap(find.text('Enviar observación'));
      await tester.pumpAndSettle();
      expect(find.text('Campo requerido'), findsOneWidget);
      expect(uploads.calls, 0);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await source.events.close();
    },
  );

  testWidgets(
    'pending upload ignores repeated taps and failed upload retains every answer',
    (tester) async {
      final source = CapturePositions();
      final uploads = CaptureUploads()..pending = Completer<bool>();
      await tester.pumpWidget(
        captureApp(
          AddObservationScreen(
            fieldFormId: 1,
            projectId: 1,
            latitude: 41,
            longitude: -1,
            fields: [captureField(1, 'STR')],
            positionSource: source,
            mapBuilder: captureMap,
            observationService: uploads,
            connectionCheck: () async => true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'No perder');
      await tester.tap(find.text('Enviar observación'));
      await tester.tap(find.text('Enviar observación'));
      await tester.pump();
      expect(uploads.calls, 1);
      uploads.pending!.complete(false);
      await tester.pumpAndSettle();
      expect(find.text('No perder'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await source.events.close();
    },
  );

  testWidgets(
    'approximate project adjustment hides coordinate labels and never sends on confirmation',
    (tester) async {
      final source = CapturePositions();
      await tester.pumpWidget(
        captureApp(
          AdjustObservationLocationScreen(
            initial: const ObservationLocationSelection(41, -1),
            showCoordinates: false,
            positionSource: source,
            mapBuilder: captureMap,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('selected-coordinates')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('choose-test-point')));
      await tester.pump();
      expect(find.textContaining('±'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await source.events.close();
    },
  );
}

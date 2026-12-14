// Opt-in widget captures. No API, native GPS, database or scientific writes.
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:geonity/screens/create_organization_screen.dart';
import '../test/organization_final_ux_test.dart' as organizations;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/screens/add_observation_screen.dart';
import 'package:geonity/screens/adjust_observation_location_screen.dart';
import 'package:geonity/services/observation_location_controller.dart';
import 'package:geonity/theme/app_icons.dart';
import '../test/observation_capture_test.dart' as fixture;

void main() {
  testWidgets('capture final UX fixtures without API writes or native location', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final shadows = debugDisableShadows;
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = shadows);
    await tester.runAsync(() async {
      final bytes = await File(
        const String.fromEnvironment('REVIEW_FONT'),
      ).readAsBytes();
      for (final name in ['Roboto', 'Ahem']) {
        final font = FontLoader(name)
          ..addFont(Future.value(ByteData.sublistView(bytes)));
        await font.load();
      }
      for (final icon in [
        (AppIcons.image, 'Phosphor.ttf'),
        (AppIcons.favoriteSelected, 'Phosphor-Fill.ttf'),
      ]) {
        final font =
            FontLoader('packages/${icon.$1.fontPackage}/${icon.$1.fontFamily}')
              ..addFont(
                rootBundle.load('packages/phosphor_icons/lib/fonts/${icon.$2}'),
              );
        await font.load();
      }
      final font = FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await font.load();
    });
    final boundary = GlobalKey();
    final base = AppTheme.light;
    final reviewTheme = base.copyWith(
      textTheme: base.textTheme.apply(fontFamily: 'Roboto'),
      appBarTheme: base.appBarTheme.copyWith(
        titleTextStyle: const TextStyle(
          fontFamily: 'Roboto',
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: base.filledButtonTheme.style?.copyWith(
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontFamily: 'Roboto', fontSize: 14),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: base.elevatedButtonTheme.style?.copyWith(
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontFamily: 'Roboto', fontSize: 14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: base.outlinedButtonTheme.style?.copyWith(
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontFamily: 'Roboto', fontSize: 14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: base.textButtonTheme.style?.copyWith(
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontFamily: 'Roboto', fontSize: 14),
          ),
        ),
      ),
    );
    late ObservationLocationController location;
    Widget map(
      BuildContext context,
      ObservationLocationController value,
      bool satellite,
    ) {
      location = value;
      return ColoredBox(
        color: const Color(0xFFE5ECF0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                AppIcons.location,
                size: 34,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 12),
              const Text(
                'MAPA SIMULADO · PRUEBA DE INTERFAZ',
                style: TextStyle(fontSize: 10),
              ),
              Text(
                '${value.selection.latitude.toStringAsFixed(5)}, ${value.selection.longitude.toStringAsFixed(5)}',
              ),
            ],
          ),
        ),
      );
    }

    Future<void> save(String name) async {
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.runAsync(() async {
        final rendered =
            await (boundary.currentContext!.findRenderObject()
                    as RenderRepaintBoundary)
                .toImage(pixelRatio: 2);
        final data = await rendered.toByteData(format: ui.ImageByteFormat.png);
        final file = File('build/final-ux/$name.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(data!.buffer.asUint8List());
        rendered.dispose();
      });
    }

    Future<void> show(Widget page) async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: MaterialApp(
            theme: reviewTheme,
            debugShowCheckedModeBanner: false,
            locale: const Locale('es'),
            localizationsDelegates: [
              ...AppLocalizations.localizationsDelegates,
              FlutterQuillLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: page,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final source = fixture.CapturePositions();
    await show(
      AddObservationScreen(
        fieldFormId: 1,
        projectId: 1,
        latitude: 41,
        longitude: -1,
        initialPosition: fixture.captureFix(accuracy: 26),
        positionSource: source,
        mapBuilder: map,
        observationService: fixture.CaptureUploads(),
        connectionCheck: () async => false,
        offlineService: fixture.CaptureOffline(),
        fields: [
          fixture.captureField(1, 'STR', required: true, label: 'Código'),
          fixture.captureField(
            2,
            'STR',
            required: true,
            label: 'Nombre',
            help: 'Nombre del punto observado.',
          ),
        ],
      ),
    );
    final saved = location.confirm();
    await save('fixture-confirmed-form');
    source.events.add(fixture.captureFix(latitude: 43, accuracy: 3));
    await tester.pump(const Duration(seconds: 1));
    expect(location.selection.latitude, 41);
    await save('fixture-after-new-gps');
    await show(
      AdjustObservationLocationScreen(
        initial: saved,
        positionSource: source,
        mapBuilder: map,
      ),
    );
    await save('fixture-adjust-location');
    await show(
      CreateOrganizationScreen(
        organizationService: organizations.OrganizationFixtureService(),
      ),
    );
    await save('fixture-create-organization');
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -520),
    );
    await save('fixture-create-organization-details');
    await tester.pumpWidget(const SizedBox());
    await source.events.close();
    debugDisableShadows = shadows;
  });
}

// Opt-in widget captures. No API, native GPS, database or scientific writes.
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:geonity/screens/organizations_screen.dart';
import 'package:geonity/models/organization.dart';
import 'package:geonity/widgets/organization_content.dart';
import '../test/organization_final_ux_test.dart' as organizations;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/screens/add_observation_screen.dart';
import 'package:geonity/services/observation_location_controller.dart';
import 'package:geonity/theme/app_icons.dart';
import '../test/observation_capture_test.dart' as fixture;

void main() {
  testWidgets('capture organization refinement and GPS copy without API writes', (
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
        final file = File('build/organization-refinement/$name.png');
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
        initialPosition: fixture.captureFix(),
        positionSource: source,
        mapBuilder: map,
        observationService: fixture.CaptureUploads(),
        offlineService: fixture.CaptureOffline(),
        fields: [
          fixture.captureField(1, 'STR', required: true, label: 'Código'),
        ],
      ),
    );
    await save('fixture-gps-live');
    location.confirm();
    await save('fixture-gps-confirmed');
    await tester.pumpWidget(const SizedBox());
    await source.events.close();
    await show(
      OrganizationsPage(
        organizationService: organizations.OrganizationFixtureService(),
        isSignedIn: () async => true,
        onOpen: (_) {},
      ),
    );
    await save('fixture-directory');
    await tester.tap(find.byKey(const ValueKey('organization-type-filter')));
    await tester.pumpAndSettle();
    await save('fixture-type-panel');
    await tester.tap(find.widgetWithText(ListTile, 'Association'));
    await save('fixture-directory-filtered');
    await show(
      Scaffold(
        body: OrganizationProfileContent(
          organization: Organization(
            id: 991,
            principalName: 'Entidad de prueba sin portada',
            description:
                '<p>${'Una descripción extensa con información sobre los objetivos de la entidad. ' * 10}</p><p><strong>Contenido enriquecido conservado.</strong></p>',
          ),
          projects: const [],
          types: 'Tipo del servicio de prueba',
          memberCount: 1,
          website: 'https://example.org/investigacion',
          email: 'contact@example.org',
          onBack: () {},
          onLink: (_) {},
        ),
      ),
    );
    await save('fixture-profile-collapsed');
    await tester.tap(find.text('Ver más'));
    await save('fixture-profile-expanded');
    await show(
      Scaffold(
        body: OrganizationProfileContent(
          organization: Organization(
            id: 992,
            principalName: 'Entidad sin datos opcionales',
            description: '<p>Descripción breve.</p>',
          ),
          projects: const [],
          types: '',
          memberCount: 0,
          onBack: () {},
          onLink: (_) {},
        ),
      ),
    );
    await save('fixture-profile-empty');
    await tester.pumpWidget(const SizedBox());
    debugDisableShadows = shadows;
  });
}

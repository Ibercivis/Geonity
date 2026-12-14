// Opt-in widget captures. No API, native GPS, database or scientific writes.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/models/project_detail.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/screens/add_observation_screen.dart';
import 'package:geonity/screens/adjust_observation_location_screen.dart';
import 'package:geonity/services/observation_location_controller.dart';
import 'package:geonity/theme/app_icons.dart';
import 'package:geonity/widgets/project_detail_content.dart';
import '../test/observation_capture_test.dart' as fixture;

void main() {
  testWidgets(
    'capture observation redesign widgets without native location or API',
    (tester) async {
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
              FontLoader(
                'packages/${icon.$1.fontPackage}/${icon.$1.fontFamily}',
              )..addFont(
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
      Widget map(
        BuildContext context,
        ObservationLocationController location,
        bool satellite,
      ) => ColoredBox(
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
              const SizedBox(height: 10),
              const Text(
                'Vista de layout · mapa nativo',
                style: TextStyle(fontSize: 11, color: Color(0xFF526170)),
              ),
            ],
          ),
        ),
      );
      Future<void> save(String name) async {
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.runAsync(() async {
          final image =
              await (boundary.currentContext!.findRenderObject()
                      as RenderRepaintBoundary)
                  .toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          final file = File('build/observation-redesign-previews/$name.png');
          await file.parent.create(recursive: true);
          await file.writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
        });
      }

      Future<void> show(Widget page, String name) async {
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: MaterialApp(
              theme: reviewTheme,
              debugShowCheckedModeBanner: false,
              locale: const Locale('es'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: page,
            ),
          ),
        );
        await save(name);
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
          connectionCheck: () async => false,
          offlineService: fixture.CaptureOffline(),
          fields: [
            fixture.captureField(
              1,
              'IMG',
              required: true,
              label: 'Sube una imagen con la ubicación de la trampa',
              help: 'Para facilitar su revisión',
            ),
            fixture.captureField(2, 'IMG', label: 'Sube una imagen del foco'),
            fixture.captureField(
              3,
              'IMG',
              label: 'Sube una imagen del entorno inspeccionado',
            ),
          ],
        ),
        '01-nueva-observacion',
      );
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -260),
      );
      await save('02-preguntas-imagen');
      await show(
        AdjustObservationLocationScreen(
          initial: const ObservationLocationSelection(41, -1, manual: true),
          positionSource: source,
          mapBuilder: map,
        ),
        '03-ajustar-ubicacion-manual',
      );
      await show(
        Scaffold(
          body: ProjectDetailContent(
            project: ProjectDetail(
              id: 8811,
              authenticated: true,
              data: {
                'name': 'Observatorio de biodiversidad',
                'draft': false,
                'ended': false,
                'description':
                    '<p>${'Registra observaciones de flora y fauna para conocer mejor la biodiversidad local. ' * 12}</p>',
                'creator': {'username': 'Equipo del proyecto'},
                'contributions': 0,
                'total_likes': 0,
              },
            ),
            categories: const [],
            organizations: const [],
            liked: false,
            onBack: () {},
            onShare: () {},
            onOptions: () {},
            onLike: () {},
            onMap: () {},
            onOrganization: (_) {},
          ),
        ),
        '04-ficha-sin-portada',
      );
      await tester.tap(find.text('Ver más'));
      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -700),
      );
      await save('05-ficha-compacta');
      await tester.pumpWidget(const SizedBox());
      await source.events.close();
      await tester.runAsync(
        () async => File('build/observation-redesign-previews/index.html')
            .writeAsString(
              '''<!doctype html><html lang="es"><meta charset="utf-8"><title>Geonity · Revisión UX/UI</title><style>body{font:16px system-ui;background:#f5f6f8;color:#111827;margin:24px}main{display:flex;gap:24px;flex-wrap:wrap}figure{margin:0;width:390px}img{width:100%;border-radius:16px}figcaption{padding:12px 0}</style><h1>Geonity · Revisión UX/UI</h1><p>Widgets Flutter reales con datos locales de ejemplo. Los mapas nativos se sustituyen por una superficie identificada para revisar la composición. La ficha muestra el estado sin portada; la app utiliza la fotografía real cuando existe. No se enviaron registros.</p><main>${['01-nueva-observacion', '02-preguntas-imagen', '03-ajustar-ubicacion-manual', '04-ficha-sin-portada', '05-ficha-compacta'].map((name) => '<figure><img src="$name.png"><figcaption>$name</figcaption></figure>').join()}</main></html>''',
            ),
      );
      debugDisableShadows = shadows;
    },
  );
}

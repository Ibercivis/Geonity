// Opt-in offline captures using actual widgets and explicitly simulated Home data.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/models/home_projects.dart';
import 'package:geonity/models/project.dart';
import 'package:geonity/theme/app_icons.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/widgets/brand_header.dart';
import 'package:geonity/widgets/home_projects.dart';
import 'package:geonity/widgets/mobile_navigation.dart';

void main() {
  testWidgets('capture three Home states with local fixtures', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final shadows = debugDisableShadows;
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = shadows);
    await tester.runAsync(() async {
      final bytes = await File(
        'C:/Windows/Fonts/Roboto_Regular.ttf',
      ).readAsBytes();
      for (final name in ['Roboto', 'Ahem']) {
        final font = FontLoader(name)
          ..addFont(Future.value(ByteData.sublistView(bytes)));
        await font.load();
      }
      for (final (icon, file) in [
        (AppIcons.discover, 'Phosphor.ttf'),
        (AppIcons.spaceSelected, 'Phosphor-Fill.ttf'),
      ]) {
        final loader = FontLoader(
          'packages/${icon.fontPackage}/${icon.fontFamily}',
        )..addFont(rootBundle.load('packages/phosphor_icons/lib/fonts/$file'));
        await loader.load();
      }
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    });
    final boundary = GlobalKey();
    final project = Project(
      id: 1,
      name: 'Biodiversidad · proyecto de prueba',
      description: 'Observa la naturaleza y comparte tus hallazgos.',
      contributions: 120,
      topics: [1],
    );
    final second = Project(
      id: 2,
      name: 'Agua · proyecto de prueba',
      description: 'Conoce los ecosistemas de tu entorno.',
      topics: [2],
    );
    for (final state in ['guide', 'hidden', 'participating']) {
      final participating = state == 'participating';
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light.copyWith(
              textTheme: AppTheme.light.textTheme.apply(fontFamily: 'Roboto'),
            ),
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Column(
                children: [
                  BrandHeader(
                    actions: [
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(AppIcons.notifications),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(AppIcons.profile),
                      ),
                    ],
                  ),
                  Expanded(
                    child: HomeProjectsView(
                      key: ValueKey(state),
                      selection: HomeProjectSelection(
                        continuing: participating
                            ? [
                                HomeParticipation(
                                  project: project,
                                  observationCount: 7,
                                ),
                              ]
                            : [],
                        discover: participating ? [second] : [project, second],
                      ),
                      categories: const {1: 'Biodiversidad', 2: 'Agua'},
                      showGettingStarted: state == 'guide',
                      onHideGettingStarted: () {},
                      onOpen: (_) {},
                      onAddObservation: (_) {},
                      onExplore: () {},
                      onAllContinuing: () {},
                      onRetry: () {},
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: MobileNavigationBar(
                selectedIndex: 0,
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => precacheImage(
          const AssetImage('Icon-geonity.png'),
          tester.element(find.byType(BrandHeader)),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.runAsync(() async {
        final image =
            await (boundary.currentContext!.findRenderObject()
                    as RenderRepaintBoundary)
                .toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          'audit/onboarding-2026-11-24/home-$state-fixture.png',
        ).writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }
    await tester.pumpWidget(const SizedBox());
    debugDisableShadows = shadows;
  });
}

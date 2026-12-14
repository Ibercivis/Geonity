import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/widgets/splash/geonity_splash.dart';
import 'package:geonity/widgets/splash/geonity_splash_artwork.dart';
import 'package:geonity/widgets/splash/geonity_splash_vectors.dart';
import 'package:geonity/widgets/splash/startup_splash_gate.dart';

Widget app(Widget child, {bool reduced = false}) => MaterialApp(
  locale: const Locale('es'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, body) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
    child: body!,
  ),
  home: child,
);

double angle(WidgetTester tester) => math.atan2(
  tester
      .widget<Transform>(find.byKey(const ValueKey('splash-blue-rotation')))
      .transform
      .entry(1, 0),
  tester
      .widget<Transform>(find.byKey(const ValueKey('splash-blue-rotation')))
      .transform
      .entry(0, 0),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('geonity/startup'),
          (_) async => null,
        );
  });
  testWidgets(
    'native animation fades into the painted destination without restarting Flutter motion',
    (tester) async {
      final initialized = Completer<void>();
      final releases = <bool>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('geonity/startup'), (
            call,
          ) async {
            if (call.method == 'waitForNativeSplash')
              return {'nativeOwnsSplash': true};
            expect(call.method, 'releaseNativeSplash');
            expect(find.byType(GeonitySplash), findsNothing);
            expect(find.text('Native destination'), findsOneWidget);
            releases.add((call.arguments as Map)['animate'] as bool);
            return null;
          });
      await tester.pumpWidget(
        app(
          StartupSplashGate(
            initialize: () => initialized.future,
            child: const Scaffold(body: Text('Native destination')),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(releases, isEmpty);
      initialized.complete();
      await tester.pumpAndSettle();
      expect(releases, [true]);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Flutter splash waits for the native window to disappear before fading',
    (tester) async {
      final visible = Completer<void>();
      var starts = 0;
      await tester.pumpWidget(
        app(
          StartupSplashGate(
            initialize: () async {},
            waitUntilVisible: () => visible.future,
            onReady: () => starts++,
            child: const Scaffold(body: Text('Native handoff destination')),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(GeonitySplash), findsOneWidget);
      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
        1,
      );
      expect(starts, 0);
      visible.complete();
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 241));
      await tester.pump();
      expect(find.byType(GeonitySplash), findsNothing);
      expect(starts, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'ready startup exits even when ancestor TickerMode mutes animation callbacks',
    (tester) async {
      final initialized = Completer<void>();
      var starts = 0;
      await tester.pumpWidget(
        app(
          TickerMode(
            enabled: false,
            child: StartupSplashGate(
              initialize: () => initialized.future,
              onReady: () => starts++,
              child: const Scaffold(body: Text('Destino sin animaciones')),
            ),
          ),
        ),
      );
      initialized.complete();
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(find.byType(GeonitySplash), findsNothing);
      expect(starts, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'immediate initialization above a real Navigator removes the splash and preserves routes',
    (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      var starts = 0;
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          builder: (context, child) => StartupSplashGate(
            initialize: () async {},
            onReady: () => starts++,
            child: child!,
          ),
          home: const Scaffold(body: Text('Real navigator destination')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(GeonitySplash), findsNothing);
      expect(find.text('Real navigator destination'), findsOneWidget);
      expect(starts, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  test(
    'o geometry, even-odd ring and all text paths come from the original SVG',
    () {
      expect(
        GeonitySplashVectors.path1.getBounds(),
        const Rect.fromLTRB(212, 352, 282, 422),
      );
      expect(
        GeonitySplashVectors.path1.getBounds().center,
        GeonitySplashVectors.rotationCenter,
      );
      expect(GeonitySplashVectors.path1.fillType, PathFillType.evenOdd);
      expect(GeonitySplashVectors.wordmark.length, 18);
      final source = File('assets/splash/Splash iOS.svg').readAsStringSync();
      expect(source, contains('viewBox="0 0 390 844"'));
      expect(source, contains('fill="#2152FF"'));
    },
  );

  test(
    'one smooth acceleration, CCW, constant cruise and no turn-boundary pauses',
    () {
      double phase(int micros) =>
          GeonitySplashMotion.angleAt(Duration(microseconds: micros));
      const omega = 2 * math.pi / 1.2;
      expect(phase(0), 0);
      expect(phase(100000), lessThan(0));
      final initialVelocity = -(phase(10) - phase(0)) / .00001;
      expect(initialVelocity, closeTo(omega * .04, .0001));
      final before = -(phase(800000) - phase(799990)) / .00001;
      final after = -(phase(800010) - phase(800000)) / .00001;
      expect(before, closeTo(after, .00001));
      expect(after, closeTo(omega, .00001));
      expect(phase(2000000) - phase(800000), closeTo(-2 * math.pi, 1e-10));
      expect(phase(3200000) - phase(2000000), closeTo(-2 * math.pi, 1e-10));
    },
  );

  testWidgets(
    'only blue pixels move; G, white ring shadow and wordmarks stay fixed',
    (tester) async {
      Future<List<int>> pixels(double angle) async {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        canvas.drawRect(
          const Rect.fromLTWH(0, 0, 390, 844),
          Paint()..color = GeonitySplashVectors.background,
        );
        const GeonitySplashLogoPainter().paint(canvas, const Size(390, 844));
        canvas.save();
        canvas.translate(247, 387);
        canvas.rotate(angle);
        canvas.translate(-247, -387);
        const GeonitySplashBluePainter().paint(canvas, const Size(390, 844));
        canvas.restore();
        const GeonitySplashWordmarkPainter().paint(
          canvas,
          const Size(390, 844),
        );
        final picture = recorder.endRecording();
        final result = await tester.runAsync(() async {
          final image = await picture.toImage(390, 844);
          final bytes = await image.toByteData();
          final copy = List<int>.from(bytes!.buffer.asUint8List());
          image.dispose();
          return copy;
        });
        picture.dispose();
        return result!;
      }

      final first = await pixels(0);
      final rotated = await pixels(-1.1);
      var differences = 0;
      for (var y = 0; y < 844; y++) {
        for (var x = 0; x < 390; x++) {
          final offset = (y * 390 + x) * 4;
          if (first[offset] != rotated[offset] ||
              first[offset + 1] != rotated[offset + 1] ||
              first[offset + 2] != rotated[offset + 2]) {
            differences++;
            expect(
              x >= 211 && x <= 283 && y >= 351 && y <= 423,
              true,
              reason: 'Static artwork changed at $x,$y',
            );
          }
        }
      }
      expect(differences, greaterThan(100));
    },
  );

  for (final reduced in [false, true]) {
    testWidgets('exits on readiness without minimum delay, reduced=$reduced', (
      tester,
    ) async {
      final initialized = Completer<void>();
      var ready = 0;
      var taps = 0;
      await tester.pumpWidget(
        app(
          StartupSplashGate(
            initialize: () => initialized.future,
            onReady: () => ready++,
            child: Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => taps++,
                  child: const Text('Destino'),
                ),
              ),
            ),
          ),
          reduced: reduced,
        ),
      );
      expect(find.byType(GeonitySplash), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      expect(angle(tester), reduced ? 0 : lessThan(0));
      initialized.complete();
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 241));
      await tester.pump();
      expect(find.byType(GeonitySplash), findsNothing);
      expect(ready, 1);
      await tester.tap(find.text('Destino'));
      expect(taps, 1);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'initialization error stops motion and retries without resetting routes or data',
    (tester) async {
      var attempts = 0;
      await tester.pumpWidget(
        app(
          StartupSplashGate(
            initialize: () async {
              if (++attempts == 1) throw StateError('fixture-only');
            },
            child: const Scaffold(body: Text('Ruta conservada')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Reintentar'), findsOneWidget);
      expect(
        tester.widget<GeonitySplash>(find.byType(GeonitySplash)).animate,
        false,
      );
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.byType(GeonitySplash), findsNothing);
      expect(find.text('Ruta conservada'), findsOneWidget);
    },
  );

  testWidgets('a stalled initializer has a bounded, static recovery state', (
    tester,
  ) async {
    final stalled = Completer<void>();
    await tester.pumpWidget(
      app(
        StartupSplashGate(
          initialize: () => stalled.future,
          child: const SizedBox(),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Reintentar'), findsOneWidget);
    stalled.complete();
    await tester.pumpAndSettle();
    expect(find.text('Reintentar'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'motion pauses in background, resumes at the saved phase and disposes',
    (tester) async {
      await tester.pumpWidget(app(const GeonitySplash()));
      await tester.pump(const Duration(milliseconds: 200));
      final before = angle(tester);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 4));
      expect(angle(tester), before);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
      expect(angle(tester), lessThan(before));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    },
  );

  for (final size in [
    const Size(320, 640),
    const Size(390, 844),
    const Size(844, 390),
    const Size(800, 600),
  ]) {
    for (final android in [false, true]) {
      testWidgets(
        'artwork fits $size, Android-centered=$android, no system text scaling of paths',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.pumpWidget(
            app(GeonitySplash(androidCentered: android, animate: false)),
          );
          await tester.pumpAndSettle();
          final pivot = tester.getCenter(
            find.byKey(const ValueKey('splash-blue-rotation')),
          );
          if (android)
            expect(
              pivot,
              Offset(size.width / 2 + 51.5, size.height / 2 + 17.5),
            );
          expect(pivot.dx, inInclusiveRange(0, size.width));
          expect(pivot.dy, inInclusiveRange(0, size.height));
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        },
      );
    }
  }
}

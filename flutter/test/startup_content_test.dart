import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/widgets/splash/geonity_splash.dart';
import 'package:geonity/widgets/splash/startup_content_ready.dart';
import 'package:geonity/widgets/splash/startup_splash_gate.dart';

Widget shell(Widget home, {GlobalKey<NavigatorState>? navigator}) =>
    MaterialApp(
      navigatorKey: navigator,
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (_, child) => StartupSplashGate(
        initialize: () async {},
        waitForInitialContent: true,
        child: child!,
      ),
      home: home,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final releases = <bool>[];
  setUp(() {
    releases.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('geonity/startup'), (
          call,
        ) async {
          if (call.method == 'waitForNativeSplash') {
            return {'nativeOwnsSplash': true};
          }
          if (call.method == 'releaseNativeSplash') {
            releases.add((call.arguments as Map)['animate'] as bool);
          }
          return null;
        });
  });

  testWidgets(
    'native animation covers slow initial data, then reveals painted content without a second spinner',
    (tester) async {
      var ready = false;
      late StateSetter change;
      await tester.pumpWidget(
        shell(
          StatefulBuilder(
            builder: (_, update) {
              change = update;
              return StartupContentReady(
                ready: ready,
                child: Scaffold(
                  body: ready
                      ? const Text('Projects loaded')
                      : const CircularProgressIndicator(),
                ),
              );
            },
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 7));
      expect(releases, isEmpty);
      expect(find.byType(GeonitySplash), findsOneWidget);
      expect(find.text('Reintentar'), findsNothing);
      change(() => ready = true);
      await tester.pumpAndSettle();
      expect(releases, [true]);
      expect(find.byType(GeonitySplash), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Projects loaded'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'a hidden Home cannot dismiss splash above a pending project route',
    (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      var homeReady = false;
      var projectReady = false;
      late StateSetter changeHome;
      late StateSetter changeProject;
      await tester.pumpWidget(
        shell(
          StatefulBuilder(
            builder: (_, update) {
              changeHome = update;
              return StartupContentReady(
                ready: homeReady,
                child: const Scaffold(body: Text('Home')),
              );
            },
          ),
          navigator: navigator,
        ),
      );
      unawaited(
        navigator.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => StatefulBuilder(
              builder: (_, update) {
                changeProject = update;
                return StartupContentReady(
                  ready: projectReady,
                  child: Scaffold(
                    body: Text(
                      projectReady ? 'Project loaded' : 'Project pending',
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      changeHome(() => homeReady = true);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(releases, isEmpty);
      changeProject(() => projectReady = true);
      await tester.pumpAndSettle();
      expect(releases, [true]);
      expect(find.text('Project loaded'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'offline or error content can end startup without successful network data',
    (tester) async {
      await tester.pumpWidget(
        shell(
          const StartupContentReady(
            ready: true,
            child: Scaffold(body: Text('Sin conexión · Reintentar carga')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(releases, [true]);
      expect(find.byType(GeonitySplash), findsNothing);
      expect(find.text('Sin conexión · Reintentar carga'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'stalled initial data releases native overlay into bounded recovery and can retry',
    (tester) async {
      var ready = false;
      late StateSetter change;
      await tester.pumpWidget(
        shell(
          StatefulBuilder(
            builder: (_, update) {
              change = update;
              return StartupContentReady(
                ready: ready,
                child: const Scaffold(body: Text('Recovered data')),
              );
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      expect(releases, [false]);
      expect(find.text('Reintentar'), findsOneWidget);
      change(() => ready = true);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.byType(GeonitySplash), findsNothing);
      expect(find.text('Recovered data'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'a ready private-access dialog can release splash above an unready page',
    (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        shell(
          const StartupContentReady(
            ready: false,
            child: Scaffold(body: Text('Private project')),
          ),
          navigator: navigator,
        ),
      );
      unawaited(
        showDialog<void>(
          context: navigator.currentContext!,
          builder: (_) => const StartupContentReady(
            ready: true,
            child: AlertDialog(title: Text('Project password')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(releases, [true]);
      expect(find.text('Project password'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}

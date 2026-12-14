import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/models/home_projects.dart';
import 'package:geonity/models/project.dart';
import 'package:geonity/screens/onboarding_screen.dart';
import 'package:geonity/services/welcome_preferences.dart';
import 'package:geonity/services/home_projects_service.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/widgets/home_getting_started.dart';
import 'package:geonity/widgets/home_projects.dart';
import 'package:geonity/widgets/welcome_flow.dart';

Widget app(
  Widget child, {
  double scale = 1,
  bool reduce = false,
  TargetPlatform platform = TargetPlatform.android,
}) => MaterialApp(
  theme: AppTheme.light.copyWith(platform: platform),
  locale: const Locale('es'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: reduce),
    child: child!,
  ),
  home: child,
);

Widget art(BuildContext context, int index) => const SizedBox();
Finder get primary => find.byKey(const ValueKey('onboarding-primary'));
Finder get skip => find.byKey(const ValueKey('onboarding-skip'));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('history uses summary evidence without another request', () async {
    final service = HomeProjectsService(
      personalObservationCount: () async =>
          throw StateError('must not request'),
    );
    expect(
      await service.hasPersonalHistory([
        HomeParticipation(
          project: Project(id: 1, name: 'Known'),
          observationCount: 2,
        ),
      ]),
      isTrue,
    );
  });
  for (final count in [0, 3]) {
    test('empty bounded summary uses personal count=$count', () async {
      var calls = 0;
      final service = HomeProjectsService(
        personalObservationCount: () async {
          calls++;
          return count;
        },
      );
      expect(await service.hasPersonalHistory([]), count > 0);
      expect(calls, 1);
    });
  }
  test('failed personal history remains unknown rather than zero', () async {
    final service = HomeProjectsService(
      personalObservationCount: () async => throw StateError('offline'),
    );
    await expectLater(service.hasPersonalHistory([]), throwsStateError);
  });
  test(
    'new installation persists started but not completed on interruption',
    () async {
      final prefs = WelcomePreferences();
      expect(await prefs.shouldShowOnboarding(), isTrue);
      final local = await SharedPreferences.getInstance();
      expect(local.getString(WelcomePreferences.resultKey), isNull);
      await local.setString('last_seen_version', '1.3.1');
      expect(await WelcomePreferences().shouldShowOnboarding(), isTrue);
    },
  );
  for (final skipped in [false, true]) {
    test(
      'completed/skipped=$skipped survives new service and logout',
      () async {
        final p = WelcomePreferences();
        await p.shouldShowOnboarding();
        await p.completeOnboarding(skipped: skipped);
        final local = await SharedPreferences.getInstance();
        await local.remove('auth_key');
        expect(await WelcomePreferences().shouldShowOnboarding(), isFalse);
        expect(
          local.getString(WelcomePreferences.resultKey),
          skipped ? 'skipped' : 'completed',
        );
      },
    );
  }
  for (final evidence in [
    {'last_seen_version': '1.3.0'},
    {'selected_locale': 'es'},
    {'theme_mode': 'dark'},
    {'auth_key': 'fixture-token'},
    {'project_editor_v1_7_draft': '{}'},
  ]) {
    test(
      'existing installation skips with evidence ${evidence.keys.first}',
      () async {
        SharedPreferences.setMockInitialValues(evidence);
        expect(await WelcomePreferences().shouldShowOnboarding(), isFalse);
      },
    );
  }
  test(
    'guide is independent of welcome, per account, stable after fresh login',
    () async {
      String? token;
      int? id;
      final p = WelcomePreferences(
        token: () async => token,
        userId: () async => id,
      );
      final guest = (await p.loadHomeGuide())!;
      expect(guest.hidden, isFalse);
      await p.hideHomeGuide(guest.scope);
      await p.completeOnboarding(skipped: false);
      expect((await p.loadHomeGuide())!.hidden, isTrue);
      token = 'account-a';
      id = 7;
      final first = (await p.loadHomeGuide())!;
      expect(first.hidden, isFalse);
      await p.hideHomeGuide(first.scope);
      token = 'account-b';
      id = 8;
      expect((await p.loadHomeGuide())!.hidden, isFalse);
      token = 'fresh-account-a-token';
      id = 7;
      expect((await p.loadHomeGuide())!.hidden, isTrue);
      token = null;
      expect((await p.loadHomeGuide())!.hidden, isTrue);
    },
  );
  test('unknown offline identity does not borrow guest preference', () async {
    final p = WelcomePreferences(
      token: () async => 'signed-in',
      userId: () async => throw StateError('offline'),
    );
    expect(await p.loadHomeGuide(), isNull);
    expect(await p.shouldShowOnboarding(), isTrue);
  });
  test('account change during resolution discards stale result', () async {
    var token = 'a';
    final identity = Completer<int?>();
    final p = WelcomePreferences(
      token: () async => token,
      userId: () => identity.future,
    );
    final pending = p.loadHomeGuide();
    await Future<void>.delayed(Duration.zero);
    token = 'b';
    identity.complete(7);
    expect(await pending, isNull);
  });
  test('finished participation remains history but cannot be continued', () {
    final selection = HomeProjectSelection.from(
      catalog: [],
      participation: [
        HomeParticipation(
          project: Project(id: 1, name: 'Ended', isFinished: true),
          observationCount: 3,
        ),
      ],
    );
    expect(selection.hasParticipated, isTrue);
    expect(selection.continuing, isEmpty);
  });
  testWidgets(
    'four pages, button debounce, final Home and no back into welcome',
    (tester) async {
      var homeBuilds = 0;
      await tester.pumpWidget(
        app(
          WelcomeFlow(
            isSignedIn: () async => true,
            illustrationBuilder: art,
            child: Builder(
              builder: (_) {
                homeBuilds++;
                return const Scaffold(body: Text('Home fixture'));
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('La ciencia ciudadana empieza contigo'), findsOneWidget);
      for (var page = 1; page <= 3; page++) {
        await tester.tap(primary);
        await tester.tap(primary, warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.byKey(ValueKey('onboarding-title-$page')), findsOneWidget);
      }
      expect(skip, findsNothing);
      expect(find.text('Empezar a explorar'), findsOneWidget);
      await tester.tap(primary);
      await tester.pumpAndSettle();
      expect(find.text('Home fixture'), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);
      expect(await tester.binding.handlePopRoute(), isFalse);
      expect(await WelcomePreferences().shouldShowOnboarding(), isFalse);
      expect(homeBuilds, greaterThan(0));
    },
  );
  testWidgets('swipe forward/back synchronizes indicator, skip exits', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        WelcomeFlow(
          isSignedIn: () async => true,
          illustrationBuilder: art,
          child: const Scaffold(body: Text('Home fixture')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final pages = find.byType(PageView);
    await tester.drag(pages, const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(find.text('Explora proyectos'), findsOneWidget);
    expect(
      tester
          .widget<Container>(find.byKey(const ValueKey('onboarding-dot-1')))
          .constraints!
          .maxWidth,
      22,
    );
    await tester.drag(pages, const Offset(700, 0));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('onboarding-title-0')), findsOneWidget);
    await tester.tap(skip);
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(
      (await SharedPreferences.getInstance()).getString(
        WelcomePreferences.resultKey,
      ),
      'skipped',
    );
  });
  testWidgets('saving failure retains welcome, double finish cannot race', (
    tester,
  ) async {
    final pending = Completer<void>();
    var calls = 0;
    await tester.pumpWidget(
      app(
        OnboardingScreen(
          illustrationBuilder: art,
          onFinish: (_) {
            calls++;
            return pending.future;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(skip);
    await tester.pump();
    await tester.tap(skip, warnIfMissed: false);
    await tester.pump();
    expect(calls, 1);
    pending.completeError(StateError('storage failure'));
    await tester.pumpAndSettle();
    expect(
      find.text('No se ha podido guardar. Vuelve a intentarlo.'),
      findsOneWidget,
    );
    expect(tester.widget<FilledButton>(primary).onPressed, isNotNull);
  });
  testWidgets(
    'reduced motion jumps instantly with no running entry animation',
    (tester) async {
      final controller = PageController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(
          OnboardingScreen(
            pageController: controller,
            illustrationBuilder: art,
            onFinish: (_) async {},
          ),
          reduce: true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(primary);
      await tester.pump();
      expect(controller.page, 1);
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    },
  );
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    for (final size in [
      const Size(320, 568),
      const Size(390, 844),
      const Size(844, 390),
    ]) {
      testWidgets('responsive welcome $platform $size at 200% text', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          app(
            OnboardingScreen(illustrationBuilder: art, onFinish: (_) async {}),
            scale: 2,
            platform: platform,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(primary.hitTestable(), findsOneWidget);
        await tester.tap(primary);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
  for (final participated in [false, true]) {
    testWidgets(
      'Home guide conditional, real empty state, history=$participated',
      (tester) async {
        var hidden = false;
        await tester.pumpWidget(
          app(
            Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) => HomeProjectsView(
                  selection: HomeProjectSelection(
                    continuing: [],
                    discover: [],
                    hasParticipationHistory: participated,
                  ),
                  categories: const {},
                  showGettingStarted: !hidden,
                  onHideGettingStarted: () => setState(() => hidden = true),
                  onOpen: (_) {},
                  onAddObservation: (_) {},
                  onExplore: () {},
                  onAllContinuing: () {},
                  onRetry: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Descubrir proyectos'), findsOneWidget);
        expect(find.text('Continuar participando'), findsNothing);
        expect(
          find.byType(HomeGettingStarted),
          participated ? findsNothing : findsOneWidget,
        );
        if (!participated) {
          expect(find.text('Crea proyectos'), findsOneWidget);
          await tester.tap(find.text('Ocultar'));
          await tester.pumpAndSettle();
          expect(find.byType(HomeGettingStarted), findsNothing);
          expect(find.byType(HomeDiscoveryItem), findsNothing);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
}

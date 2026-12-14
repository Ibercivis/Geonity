import 'package:geonity/theme/app_icons.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/models/home_projects.dart';
import 'package:geonity/models/project.dart';
import 'package:geonity/services/home_projects_service.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/widgets/home_projects.dart';

HomeParticipation contribution(
  int id, {
  int count = 1,
  bool ended = false,
  bool draft = false,
  String? date,
}) => HomeParticipation(
  project: Project(
    id: id,
    name: 'Proyecto $id',
    isFinished: ended,
    isDraft: draft,
  ),
  observationCount: count,
  lastObservation: DateTime.tryParse(date ?? ''),
);

Widget homeApp(Widget child, {double scale = 1, bool dark = false}) =>
    MaterialApp(
      theme: dark ? AppTheme.dark : AppTheme.light,
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(body: child),
    );

void main() {
  for (final paginated in [false, true]) {
    test(
      'Home retains real embedded category labels, paginated=$paginated',
      () async {
        SharedPreferences.setMockInitialValues({});
        var calls = 0;
        final rows = [
          {
            'id': 1,
            'name': 'Proyecto',
            'topic': [
              {'id': 8, 'topic': 'Salud'},
              {'id': 2, 'topic': 'Biodiversidad'},
            ],
          },
          {'id': 2, 'name': 'Sin categoría', 'topic': []},
          {
            'id': 3,
            'name': 'Formato de IDs',
            'topic': [2],
          },
        ];
        final client = MockClient((request) async {
          calls++;
          expect(request.url.path, '/api/project/');
          return http.Response.bytes(
            utf8.encode(jsonEncode(paginated ? {'results': rows} : rows)),
            200,
          );
        });
        addTearDown(client.close);
        final catalog = await HomeProjectsService(client: client).getCatalog();
        expect(calls, 1);
        expect(catalog.projects.map((p) => p.id), [1, 2, 3]);
        expect(catalog.projects.first.topics, [8, 2]);
        expect(catalog.categoryLabels({8: 'Salud y medicina'}), {
          1: 'Salud y medicina',
          3: 'Biodiversidad',
        });
        expect(catalog.categoryLabels({})[1], 'Salud');
      },
    );
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'two columns align titles, statistics and actions at scale=$scale',
      (tester) async {
        tester.view.physicalSize = const Size(320, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        Widget content({int? busy}) => homeApp(
          HomeProjectsView(
            selection: HomeProjectSelection(
              continuing: [
                contribution(1, count: 1),
                HomeParticipation(
                  project: Project(
                    id: 2,
                    name:
                        'Un título mucho más largo que debe truncarse elegantemente',
                  ),
                  observationCount: 31,
                ),
              ],
              discover: [],
            ),
            categories: const {},
            projectCategories: const {
              2: 'Categoría real con un nombre extenso',
            },
            startingProjectId: busy,
            onOpen: (_) {},
            onAddObservation: (_) {},
            onExplore: () {},
            onAllContinuing: () {},
            onRetry: () {},
          ),
          scale: scale,
        );
        await tester.pumpWidget(content());
        await tester.pumpAndSettle();
        final first = find.byKey(const ValueKey('home-add-observation-1'));
        final second = find.byKey(const ValueKey('home-add-observation-2'));
        await tester.scrollUntilVisible(first, 200);
        await tester.pumpAndSettle();
        final left = tester.getRect(
          find.byKey(const ValueKey('home-resume-1')),
        );
        final right = tester.getRect(
          find.byKey(const ValueKey('home-resume-2')),
        );
        expect(left.width, right.width);
        expect(left.height, right.height);
        expect(left.top, right.top);
        expect(right.left, greaterThan(left.right));
        expect(tester.getTopLeft(first).dy, tester.getTopLeft(second).dy);
        expect(
          tester.getTopLeft(find.text('Tus observaciones: 1')).dy,
          tester.getTopLeft(find.text('Tus observaciones: 31')).dy,
        );
        expect(tester.getSize(first).height, greaterThanOrEqualTo(48));
        expect(find.byIcon(AppIcons.passwordVisible), findsNothing);
        expect(find.text('Categoría real con un nombre extenso'), findsNothing);
        final button = tester.widget<FilledButton>(first);
        final colors = Theme.of(tester.element(first)).colorScheme;
        expect(
          button.style!.backgroundColor!.resolve({}),
          colors.primaryContainer,
        );
        final previousHeight = tester.getSize(first).height;
        await tester.pumpWidget(content(busy: 1));
        await tester.pump();
        expect(tester.widget<FilledButton>(first).onPressed, isNull);
        expect(tester.widget<FilledButton>(second).onPressed, isNull);
        expect(tester.getSize(first).height, previousHeight);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'participation hides its category while discovery keeps the real category',
    (tester) async {
      await tester.pumpWidget(
        homeApp(
          HomeProjectsView(
            selection: HomeProjectSelection(
              continuing: [contribution(1)],
              discover: [Project(id: 2, name: 'Proyecto nuevo')],
            ),
            categories: const {},
            projectCategories: const {
              1: 'Temática solo de participación',
              2: 'Biodiversidad',
            },
            onOpen: (_) {},
            onAddObservation: (_) {},
            onExplore: () {},
            onAllContinuing: () {},
            onRetry: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(HomeResumeCard), findsOneWidget);
      expect(find.text('Temática solo de participación'), findsNothing);
      expect(
        tester.widget<HomeResumeCard>(find.byType(HomeResumeCard)).wide,
        isTrue,
      );
      await tester.scrollUntilVisible(find.text('Biodiversidad'), 200);
      await tester.pumpAndSettle();
      expect(find.text('Biodiversidad'), findsOneWidget);
      expect(find.byIcon(AppIcons.image), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'only personal observations count as evidence, not global totals or membership',
    () {
      final entry = HomeParticipation.fromJson({
        'id': 1,
        'name': 'Solo miembro',
        'observations_count': 900,
        'is_member': true,
        'is_creator': true,
      });
      expect(entry.observationCount, 0);
      final selection = HomeProjectSelection.from(
        catalog: [],
        participation: [entry, contribution(2, count: 3)],
      );
      expect(selection.continuing.map((e) => e.project.id), [2]);
    },
  );

  test(
    'finished and draft projects are excluded using both summary and catalog state',
    () {
      final selection = HomeProjectSelection.from(
        catalog: [
          Project(id: 1, name: 'Actualizado', isFinished: true),
          Project(id: 4, name: 'Borrador', isDraft: true),
        ],
        participation: [
          contribution(1),
          contribution(2, ended: true),
          contribution(3, draft: true),
          contribution(4),
          contribution(5),
        ],
      );
      expect(selection.continuing.map((e) => e.project.id), [5]);
    },
  );

  test(
    'personal recency orders contributed projects, including owned projects',
    () {
      final selection = HomeProjectSelection.from(
        catalog: [Project(id: 1, name: 'Propio', isCreator: true)],
        participation: [
          contribution(1, date: '2026-11-06T09:00:00Z'),
          contribution(2, date: '2026-11-05T23:00:00Z'),
          contribution(3),
        ],
      );
      expect(selection.continuing.map((e) => e.project.id), [1, 2, 3]);
    },
  );

  test(
    'discovery shows four active, unobserved projects with topic variety and no duplicates',
    () {
      final catalog = [
        Project(id: 1, name: 'Observado', topics: [1]),
        Project(id: 2, name: 'Finalizado', isFinished: true),
        Project(id: 3, name: 'Borrador', isDraft: true),
        Project(id: 4, name: 'Tema A', topics: [1]),
        Project(id: 5, name: 'Tema A 2', topics: [1]),
        Project(id: 6, name: 'Tema B', topics: [2]),
        Project(id: 6, name: 'Repetido', topics: [2]),
        Project(id: 7, name: 'Tema C', topics: [3]),
        Project(id: 8, name: 'Tema A 3', topics: [1]),
      ];
      final selection = HomeProjectSelection.from(
        catalog: catalog,
        participation: [contribution(1)],
      );
      expect(selection.discover.map((p) => p.id), [4, 6, 7, 5]);
      expect(
        HomeProjectSelection.from(catalog: [], participation: []).discover,
        isEmpty,
      );
      expect(
        HomeProjectSelection.from(
          catalog: [catalog[3]],
          participation: [],
        ).discover.length,
        1,
      );
    },
  );

  test(
    'home summary uses authenticated endpoint and its personal count/date fields',
    () async {
      SharedPreferences.setMockInitialValues({'auth_key': 'test-only'});
      var calls = 0;
      final client = MockClient((request) async {
        calls++;
        expect(request.url.path, '/api/home/continue/');
        expect(request.headers['authorization'], isNotNull);
        return http.Response.bytes(
          utf8.encode(
            jsonEncode([
              {
                'id': 7,
                'name': 'Ciencia',
                'my_observations_count': 2,
                'observations_count': 900,
                'my_last_observation': '2026-11-06T10:00:00Z',
              },
            ]),
          ),
          200,
        );
      });
      addTearDown(client.close);
      final entries = await HomeProjectsService(
        client: client,
      ).getParticipation();
      expect(calls, 1);
      expect(entries.single.observationCount, 2);
      expect(entries.single.lastObservation, DateTime.utc(2026, 11, 6, 10));
    },
  );

  test('guest home does not request personal data', () async {
    SharedPreferences.setMockInitialValues({});
    final client = MockClient(
      (_) async => throw StateError('No guest request allowed'),
    );
    addTearDown(client.close);
    expect(
      await HomeProjectsService(client: client).getParticipation(),
      isEmpty,
    );
  });

  test(
    'unavailable personal summary is an error, never fabricated participation',
    () async {
      SharedPreferences.setMockInitialValues({'auth_key': 'test-only'});
      final client = MockClient((_) async => http.Response('{}', 503));
      addTearDown(client.close);
      await expectLater(
        HomeProjectsService(client: client).getParticipation(),
        throwsA(isA<HttpException>()),
      );
    },
  );

  for (final scale in [1.0, 2.0]) {
    for (final dark in [false, true]) {
      testWidgets('Home stays usable at 320px, text scale=$scale, dark=$dark', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final added = <int>[];
        final opened = <int>[];
        final selection = HomeProjectSelection.from(
          catalog: List.generate(
            6,
            (index) => Project(
              id: index + 10,
              name: 'Descubrir proyecto ${index + 10}',
              description:
                  '<p>Una descripción breve &amp; útil para comprender el proyecto.</p>',
              organization: 'Organización no prioritaria',
              topics: [1],
            ),
          ),
          participation: [contribution(1), contribution(2), contribution(3)],
        );
        await tester.pumpWidget(
          homeApp(
            HomeProjectsView(
              selection: selection,
              categories: const {1: 'Biodiversidad y ciencia ciudadana'},
              onOpen: (p) => opened.add(p.id),
              onAddObservation: (p) => added.add(p.id),
              onAllContinuing: () {},
              onExplore: () {},
              onRetry: () {},
            ),
            scale: scale,
            dark: dark,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          find.text(
            'Participa, observa y contribuye al conocimiento científico',
          ),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('home-add-observation-3')),
          findsNothing,
        );
        expect(find.byIcon(AppIcons.favoriteSelected), findsNothing);
        final add = find.byKey(const ValueKey('home-add-observation-1'));
        await tester.scrollUntilVisible(add, 200);
        await tester.pumpAndSettle();
        await Scrollable.ensureVisible(tester.element(add), alignment: 0.5);
        await tester.pumpAndSettle();
        expect(find.byType(HomeResumeCard), findsNWidgets(2));
        await tester.tap(add);
        await tester.pumpAndSettle();
        expect(added, [1]);
        expect(opened, isEmpty);
        await tester.ensureVisible(find.text('Proyecto 1'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Proyecto 1'));
        expect(opened, [1]);
        // The fourth discovery item must remain reachable by vertical scrolling.
        final last = find.byKey(const ValueKey('home-discover-item-13'));
        await tester.scrollUntilVisible(last, 300);
        await tester.pumpAndSettle();
        await tester.tap(last);
        expect(opened.last, 13);
        expect(added, [1]);
        expect(find.text('Organización no prioritaria'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets(
    'no contributions means no continuation section; empty discovery and retry are functional',
    (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        homeApp(
          HomeProjectsView(
            selection: const HomeProjectSelection(continuing: [], discover: []),
            categories: const {},
            participationUnavailable: true,
            onOpen: (_) {},
            onAddObservation: (_) {},
            onExplore: () {},
            onAllContinuing: () {},
            onRetry: () => retries++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Continuar participando'), findsNothing);
      expect(find.byType(HomeResumeCard), findsNothing);
      expect(find.text('Gestiona tus proyectos'), findsNothing);
      await tester.tap(find.text('Reintentar').first);
      expect(retries, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('discovery uses organization only when description is absent', (
    tester,
  ) async {
    await tester.pumpWidget(
      homeApp(
        HomeDiscoveryItem(
          project: Project(
            id: 1,
            name: 'Proyecto',
            organization: 'Organización fallback',
          ),
          onOpen: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Organización fallback'), findsOneWidget);
  });
}

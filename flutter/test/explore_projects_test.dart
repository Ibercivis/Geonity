import 'package:geonity/theme/app_icons.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/models/explore_projects.dart';
import 'package:geonity/screens/explore_projects_screen.dart';
import 'package:geonity/services/explore_projects_service.dart';
import 'package:geonity/services/locale_service.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/widgets/explore_project_card.dart';

Map<String, dynamic> row(
  int id, {
  String? name,
  int topic = 1,
  bool global = false,
  bool ended = false,
  String country = 'ES',
  String? published,
}) => {
  'id': id,
  'name': name ?? 'Proyecto $id',
  'description':
      '<p>Una descripción científica extensa para observar y participar en iniciativas de ciencia ciudadana.</p>',
  'topic': [
    {'id': topic, 'topic': topic == 1 ? 'Educación' : 'Biodiversidad'},
  ],
  'countries': [country],
  'is_global': global,
  'ended': ended,
  'contributions': id,
  'total_likes': 0,
  'is_private': id == 1,
  'is_member': id == 1,
  if (published != null) 'published_at': published,
};

Widget app(Widget child, {double scale = 1, bool dark = false}) => MaterialApp(
  theme: dark ? AppTheme.dark : AppTheme.light,
  locale: const Locale('es'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: Scaffold(body: child),
);

void main() {
  test(
    'private projects require membership or management, including partial catalogs',
    () {
      final rows = [
        {...row(1), 'is_member': false},
        row(2),
        {...row(3), 'is_private': true, 'is_admin': true},
        {...row(4), 'draft': true},
      ];
      for (final partial in [false, true]) {
        final catalog = ExploreCatalog.fromJson(
          partial ? {'results': rows, 'count': 20, 'next': '/next'} : rows,
        );
        expect(ExploreFilters().apply(catalog, {}).map((e) => e.project.id), [
          2,
          3,
        ]);
      }
    },
  );
  test(
    'recommendations use past topics and prefer unseen projects at equal affinity',
    () {
      final entries = [
        ExploreProject.fromJson(row(1, topic: 1)),
        ExploreProject.fromJson(row(2, topic: 2)),
        ExploreProject.fromJson(row(3, topic: 1)),
        ExploreProject.fromJson(row(4, topic: 2)),
      ];
      final ranked = exploreRecommended(entries, contributedIds: {1});
      expect(ranked.map((e) => e.project.id), [3, 1, 2, 4]);
      final general = exploreRecommended(entries, contributedIds: {});
      expect(general.map((e) => e.project.id), [1, 2, 3, 4]);
      final historical = exploreRecommended(
        entries.sublist(1),
        contributedIds: {1},
        participation: [entries.first.project],
      );
      expect(historical.first.project.id, 3);
    },
  );

  for (final controlName in ['Dónde participar', 'Ordenar']) {
    testWidgets('$controlName hides discovery until filters are cleared', (
      tester,
    ) async {
      final catalog = ExploreCatalog.fromJson([row(1, global: true), row(2)]);
      await tester.pumpWidget(
        app(
          ExploreProjectsPanel(
            catalog: catalog,
            onRefresh: () async {},
            onOpen: (_) async {},
            onFavorite: (_) async => true,
            onOrganizations: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Te puede interesar'), findsOneWidget);
      final control = find.widgetWithText(ActionChip, controlName);
      await tester.ensureVisible(control);
      await tester.pumpAndSettle();
      await tester.tap(control);
      await tester.pumpAndSettle();
      if (controlName == 'Dónde participar') {
        await tester.tap(find.widgetWithText(ListTile, 'Proyectos globales'));
        await tester.tap(find.text('Aplicar'));
      } else {
        await tester.tap(find.widgetWithText(ListTile, 'Más observaciones'));
      }
      await tester.pumpAndSettle();
      expect(find.text('Te puede interesar'), findsNothing);
      expect(find.text('Todos los proyectos'), findsOneWidget);
      await tester.tap(find.text('Limpiar filtros'));
      await tester.pumpAndSettle();
      expect(find.text('Te puede interesar'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'visual cards align and expose compact accessible metrics at scale=$scale',
      (tester) async {
        tester.view.physicalSize = const Size(320, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final semantics = tester.ensureSemantics();
        try {
          final catalog = ExploreCatalog.fromJson([
            row(1, global: true, name: 'Breve'),
            {
              ...row(
                2,
                global: true,
                name:
                    'Un proyecto con un nombre muy largo para comprobar el truncamiento',
              ),
              'contributions': 123456789,
              'total_likes': 987654321,
            },
          ]);
          await tester.pumpWidget(
            app(
              ExploreProjectsPanel(
                catalog: catalog,
                contributedIds: const {1},
                onRefresh: () async {},
                onOpen: (_) async {},
                onFavorite: (_) async => true,
                onOrganizations: () {},
              ),
              scale: scale,
            ),
          );
          await tester.pumpAndSettle();
          final first = find.byKey(const ValueKey('explore-card-visual-1'));
          final second = find.byKey(const ValueKey('explore-card-visual-2'));
          await tester.scrollUntilVisible(
            first,
            250,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          expect(tester.getSize(first).width, tester.getSize(second).width);
          expect(tester.getSize(first).height, tester.getSize(second).height);
          expect(
            tester.getBottomLeft(first).dy,
            tester.getBottomLeft(second).dy,
          );
          expect(find.byIcon(AppIcons.observations), findsWidgets);
          expect(find.bySemanticsLabel(RegExp('1 observación')), findsWidgets);
          expect(find.text('1 observación'), findsNothing);
          expect(
            find.textContaining('Global', findRichText: true),
            findsNothing,
          );
          expect(find.byType(ExploreProjectCard), findsWidgets);
          expect(tester.takeException(), isNull);
        } finally {
          semantics.dispose();
        }
      },
    );
  }

  testWidgets(
    'category sheet combines selections, clears them and switches to finished',
    (tester) async {
      final catalog = ExploreCatalog.fromJson([
        row(1),
        row(2, topic: 2),
        {...row(3), 'topic': []},
        row(4, ended: true),
      ]);
      await tester.pumpWidget(
        app(
          ExploreProjectsPanel(
            catalog: catalog,
            onRefresh: () async {},
            onOpen: (_) async {},
            onFavorite: (_) async => true,
            onOrganizations: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ActionChip, 'Temáticas'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(CheckboxListTile, 'Educación'));
      await tester.tap(find.widgetWithText(CheckboxListTile, 'Biodiversidad'));
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();
      expect(find.text('2 resultados'), findsOneWidget);
      expect(find.text('Te puede interesar'), findsNothing);
      expect(find.widgetWithText(InputChip, 'Educación'), findsOneWidget);
      expect(find.widgetWithText(InputChip, 'Biodiversidad'), findsOneWidget);
      await tester.tap(find.text('Limpiar filtros'));
      await tester.pumpAndSettle();
      expect(find.text('3 resultados'), findsOneWidget);
      expect(find.text('Te puede interesar'), findsOneWidget);
      await tester.tap(find.widgetWithText(ActionChip, 'Estado: Activos'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Finalizado'));
      await tester.pumpAndSettle();
      expect(find.text('1 resultado'), findsOneWidget);
      expect(find.text('Te puede interesar'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'new projects require a publication date; favorites fail without fabricating counts',
    (tester) async {
      final catalog = ExploreCatalog.fromJson([row(1)]);
      await tester.pumpWidget(
        app(
          ExploreProjectsPanel(
            catalog: catalog,
            onRefresh: () async {},
            onOpen: (_) async {},
            onFavorite: (_) async => false,
            onOrganizations: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nuevos'));
      await tester.pumpAndSettle();
      expect(
        find.text('No hay proyectos disponibles en esta selección.'),
        findsOneWidget,
      );
      final favorite = find.byKey(const ValueKey('explore-favorite-list-1'));
      await tester.scrollUntilVisible(
        favorite,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(favorite);
      await tester.pumpAndSettle();
      expect(
        find.text('No se ha podido actualizar el favorito.'),
        findsOneWidget,
      );
      expect(find.text('1 me gusta'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'search normalizes accents, case, HTML and spaces; ranks by field precedence',
    () {
      final catalog = ExploreCatalog.fromJson([
        {
          ...row(1, name: 'Análisis de árboles'),
          'topic': [
            {'id': 1, 'topic': 'Salud'},
          ],
        },
        {...row(2), 'description': 'Análisis de árboles', 'topic': []},
        {
          ...row(3),
          'organizations': [
            {'principalName': 'Análisis de árboles'},
          ],
          'topic': [],
        },
        {
          ...row(4),
          'topic': [
            {'id': 7, 'topic': 'Análisis de árboles'},
          ],
        },
      ]);
      final filters = ExploreFilters()..search = '  ANALISIS   de ARBOLES  ';
      expect(filters.apply(catalog, {}).map((p) => p.project.id), [1, 4, 2, 3]);
      expect(normalizeExploreText(' E\u0301DUCACIÓN '), 'educacion');
      expect(explorePlainText('<p>Ciencia &amp; salud</p>'), 'Ciencia & salud');
      filters.search = 'inexistente';
      expect(filters.apply(catalog, {}), isEmpty);
    },
  );

  test(
    'available translations are searchable and an empty active translation falls back',
    () {
      LocaleService.activeLocale = const Locale('es');
      addTearDown(() => LocaleService.activeLocale = null);
      final catalog = ExploreCatalog.fromJson([
        {
          ...row(1),
          'name': {'es': '', 'default': 'Aves', 'en': 'Birds'},
          'description': jsonEncode({'es': 'Ciencia', 'en': 'Science'}),
        },
      ]);
      expect(catalog.projects.single.project.name, 'Aves');
      expect(
        (ExploreFilters()..search = 'birds science').apply(catalog, {}),
        hasLength(1),
      );
    },
  );

  test(
    'multi-category OR combines with status, geography and search using AND',
    () {
      final catalog = ExploreCatalog.fromJson([
        row(1),
        row(2, topic: 2),
        row(3, topic: 3),
        row(4, global: true),
        row(5, country: 'FR'),
        row(6, ended: true),
        {...row(7), 'draft': true},
      ]);
      final filters = ExploreFilters()
        ..topics = {1, 2}
        ..location = ExploreLocation.country
        ..country = 'ES';
      expect(filters.apply(catalog, {}).map((p) => p.project.id), [1, 2]);
      filters.includeGlobal = true;
      expect(filters.apply(catalog, {}).map((p) => p.project.id).toSet(), {
        1,
        2,
        4,
      });
      filters.status = ExploreStatus.finished;
      expect(filters.apply(catalog, {}).map((p) => p.project.id), [6]);
      filters
        ..status = ExploreStatus.all
        ..location = ExploreLocation.global;
      expect(filters.apply(catalog, {}).map((p) => p.project.id), [4]);
    },
  );

  test(
    'publication order never uses draft creation time; recommendation is stable and active first',
    () {
      final catalog = ExploreCatalog.fromJson([
        row(1, published: '2025-01-01'),
        row(2, topic: 2, published: '2026-01-01'),
        {...row(3), 'created_at': '2027-01-01'},
        row(4, ended: true),
      ]);
      final filters = ExploreFilters()..order = ExploreOrder.newest;
      expect(filters.apply(catalog, {}).map((p) => p.project.id), [2, 1, 3]);
      filters.order = ExploreOrder.oldest;
      expect(filters.apply(catalog, {}).map((p) => p.project.id), [1, 2, 3]);
      filters
        ..order = ExploreOrder.recommended
        ..status = ExploreStatus.all;
      final first = filters
          .apply(catalog, {})
          .map((p) => p.project.id)
          .toList();
      expect(first, [1, 2, 3, 4]);
      expect(filters.apply(catalog, {}).map((p) => p.project.id), first);
      filters.order = ExploreOrder.observations;
      expect(filters.apply(catalog, {}).first.project.id, 4);
    },
  );

  test('an incomplete page is never passed off as global search results', () {
    final catalog = ExploreCatalog.fromJson({
      'results': [row(1), row(2, ended: true)],
      'count': 3,
      'next': '?page=2',
    });
    final filters = ExploreFilters()
      ..search = 'missing'
      ..topics = {999};
    expect(catalog.complete, isFalse);
    expect(filters.apply(catalog, {}), hasLength(2));
    final complete = catalog.append(
      ExploreCatalog.fromJson({
        'results': [row(3)],
        'count': 3,
        'next': null,
      }),
    );
    expect(complete.complete, isTrue);
    expect(filters.apply(complete, {}), isEmpty);
  });

  test(
    'pagination follows same endpoint links and never sends auth to a foreign origin',
    () async {
      SharedPreferences.setMockInitialValues({'auth_key': 'test-only'});
      var calls = 0;
      final client = MockClient((request) async {
        calls++;
        expect(request.url.path, '/api/project/');
        expect(request.url.queryParameters['page'], '2');
        expect(request.headers['authorization'], isNotNull);
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'results': [row(2)],
              'count': 2,
              'next': null,
            }),
          ),
          200,
        );
      });
      addTearDown(client.close);
      final service = ExploreProjectsService(client: client);
      await expectLater(
        service.nextPage('https://foreign.example/api/project/?page=2'),
        throwsFormatException,
      );
      await expectLater(
        service.nextPage('/api/observations/'),
        throwsFormatException,
      );
      expect(calls, 0);
      expect((await service.nextPage('?page=2')).projects.single.project.id, 2);
      expect(calls, 1);
    },
  );

  for (final scale in [1.0, 2.0]) {
    for (final dark in [false, true]) {
      testWidgets(
        'Explore fits 320px and separates favorite/details, scale=$scale dark=$dark',
        (tester) async {
          tester.view.physicalSize = const Size(320, 750);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          var opened = 0;
          var favorites = 0;
          var organizations = 0;
          final catalog = ExploreCatalog.fromJson(
            List.generate(
              18,
              (i) => row(
                i + 1,
                name: i == 0
                    ? 'Investigación científica con un título extraordinariamente extenso'
                    : null,
                topic: i % 2 + 1,
                published: '2026-01-01',
              ),
            ),
          );
          await tester.pumpWidget(
            app(
              ExploreProjectsPanel(
                catalog: catalog,
                contributedIds: const {1},
                onRefresh: () async {},
                onOpen: (_) async {
                  opened++;
                },
                onFavorite: (_) async {
                  favorites++;
                  return true;
                },
                onOrganizations: () {
                  organizations++;
                },
              ),
              scale: scale,
              dark: dark,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.tap(find.byKey(const ValueKey('explore-organizations')));
          expect(organizations, 1);
          final scroll = find.byType(Scrollable).first;
          final favorite = find.byKey(
            const ValueKey('explore-favorite-list-1'),
          );
          await tester.scrollUntilVisible(favorite, 300, scrollable: scroll);
          await tester.pumpAndSettle();
          await tester.tap(favorite);
          await tester.pumpAndSettle();
          expect(favorites, 1);
          expect(opened, 0);
          expect(
            find.descendant(of: favorite, matching: find.text('1')),
            findsOneWidget,
          );
          final card = find.byKey(const ValueKey('explore-card-list-1'));
          final title = find.descendant(
            of: card,
            matching: find.text(catalog.projects.first.project.name),
          );
          await tester.ensureVisible(title);
          await tester.pumpAndSettle();
          await tester.tap(title);
          expect(opened, 1);
          expect(
            find.textContaining('Ya has participado', findRichText: true),
            findsWidgets,
          );
          expect(
            find.textContaining('Privado', findRichText: true),
            findsWidgets,
          );
          expect(find.byIcon(AppIcons.passwordVisible), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'debounced query hides discovery, clearing restores it; filter state survives rebuilds',
    (tester) async {
      final catalog = ExploreCatalog.fromJson([
        row(1, name: 'Árboles'),
        row(2, name: 'Aves'),
      ]);
      Widget panel({bool loading = false}) => app(
        ExploreProjectsPanel(
          catalog: catalog,
          loading: loading,
          onRefresh: () async {},
          onOpen: (_) async {},
          onFavorite: (_) async => true,
          onOrganizations: () {},
        ),
      );
      await tester.pumpWidget(panel());
      await tester.pumpAndSettle();
      final search = find.byKey(const ValueKey('explore-search'));
      await tester.enterText(search, 'aves');
      await tester.pump(const Duration(milliseconds: 299));
      expect(find.text('Te puede interesar'), findsNothing);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('1 resultado'), findsOneWidget);
      await tester.enterText(search, 'inexistente');
      await tester.enterText(search, 'ARBÓLES');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('1 resultado'), findsOneWidget);
      await tester.pumpWidget(panel(loading: true));
      await tester.pump();
      expect(tester.widget<TextField>(search).controller!.text, 'ARBÓLES');
      await tester.pumpWidget(panel());
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(AppIcons.close));
      await tester.pumpAndSettle();
      expect(find.text('Te puede interesar'), findsOneWidget);
      expect(find.text('2 resultados'), findsOneWidget);
    },
  );

  testWidgets('partial catalogs disable global controls; errors retain retry', (
    tester,
  ) async {
    final catalog = ExploreCatalog.fromJson({
      'results': [row(1)],
      'count': 5,
      'next': '?page=2',
    });
    var retries = 0;
    Widget panel(ExploreCatalog? data) => app(
      ExploreProjectsPanel(
        catalog: data,
        onRefresh: () async {
          retries++;
        },
        onOpen: (_) async {},
        onFavorite: (_) async => true,
        onOrganizations: () {},
      ),
    );
    await tester.pumpWidget(panel(catalog));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    expect(find.text('1 proyecto cargado'), findsOneWidget);
    expect(find.text('Te puede interesar'), findsNothing);
    await tester.pumpWidget(panel(null));
    await tester.pumpAndSettle();
    final retry = find.text('Reintentar');
    await tester.scrollUntilVisible(
      retry,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(retries, 1);
  });
}

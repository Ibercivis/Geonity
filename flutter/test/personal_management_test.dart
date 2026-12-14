import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/models/project.dart';
import 'package:geonity/screens/personal_management_screen.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/widgets/personal_project_row.dart';

Widget app(Widget child, double scale) => MaterialApp(
  theme: AppTheme.light,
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
  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'management is a compact list and preserves creation, draft and search actions at scale=$scale',
      (tester) async {
        tester.view.physicalSize = const Size(320, 750);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var created = 0;
        final opened = <int>[];
        final edited = <int>[];
        final projects = [
          Project(
            id: 1,
            name:
                'Proyecto propio de nombre largo para comprobar el truncamiento',
            isCreator: true,
            isAdmin: true,
            contributions: 25,
            totalLikes: 4,
          ),
          Project(
            id: 2,
            name: 'Gestionado por permiso',
            isAdmin: true,
            isPrivate: true,
          ),
          Project(
            id: 4,
            name: 'Histórico terminado',
            isAdmin: true,
            isFinished: true,
          ),
        ];
        final drafts = [
          Project(
            id: 3,
            name: 'Borrador propio',
            isCreator: true,
            isDraft: true,
          ),
        ];
        Widget panel({bool loading = false}) => app(
          PersonalManagementPanel(
            projects: projects,
            drafts: drafts,
            loading: loading,
            onCreate: () {
              created++;
            },
            onRefresh: () async {},
            onOpen: (p) async {
              opened.add(p.id);
            },
            onOpenDraft: (p) async {
              edited.add(p.id);
            },
          ),
          scale,
        );
        await tester.pumpWidget(panel());
        await tester.pumpAndSettle();
        expect(
          find.text('Creados por mí: 2 · Administrados: 2'),
          findsOneWidget,
        );
        expect(find.byType(SliverGrid), findsNothing);
        await tester.tap(find.byKey(const ValueKey('space-new-project')));
        expect(created, 1);
        final row = find.byKey(const ValueKey('personal-project-1'));
        await tester.scrollUntilVisible(
          row,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(of: row, matching: find.text(projects.first.name)),
        );
        expect(opened, [1]);
        final search = find.byKey(const ValueKey('space-management-search'));
        await tester.scrollUntilVisible(
          search,
          -250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.enterText(search, 'sin coincidencias');
        await tester.pumpAndSettle();
        expect(
          find.text('No hay proyectos que coincidan con tu búsqueda.'),
          findsOneWidget,
        );
        expect(find.byType(PersonalProjectRow), findsNothing);
        await tester.enterText(search, 'Borrador');
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Borradores'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Borradores'));
        await tester.pumpAndSettle();
        final draft = find.byKey(const ValueKey('personal-project-3'));
        await tester.scrollUntilVisible(
          draft,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(of: draft, matching: find.text('Borrador propio')),
        );
        expect(edited, [3]);
        await tester.scrollUntilVisible(
          search,
          -250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.pumpWidget(panel(loading: true));
        await tester.pump();
        expect(tester.widget<TextField>(search).controller!.text, 'Borrador');
        await tester.pumpWidget(panel());
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('personal-project-3')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'management empty/error states keep retry and new-project access',
    (tester) async {
      var retries = 0;
      var created = 0;
      Widget panel(bool error) => app(
        PersonalManagementPanel(
          projects: const [],
          drafts: const [],
          hasError: error,
          onCreate: () {
            created++;
          },
          onRefresh: () async {
            retries++;
          },
          onOpen: (_) async {},
          onOpenDraft: (_) async {},
        ),
        1,
      );
      await tester.pumpWidget(panel(false));
      await tester.pumpAndSettle();
      expect(find.byType(PersonalProjectRow), findsNothing);
      await tester.tap(find.byKey(const ValueKey('space-new-project')));
      expect(created, 1);
      await tester.pumpWidget(panel(true));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('space-role-summary')), findsNothing);
      final retry = find.text('Reintentar');
      await tester.scrollUntilVisible(
        retry,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(retries, 1);
      expect(tester.takeException(), isNull);
    },
  );
}

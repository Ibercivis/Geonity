import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/models/project.dart';
import 'package:geonity/services/project_service.dart';
import 'package:geonity/widgets/managed_project_actions.dart';
import 'package:geonity/screens/personal_management_screen.dart';
import 'package:geonity/theme/app_theme.dart';

class _Projects extends ProjectService {
  bool creator = true;
  int deletes = 0;
  @override
  Future<Map<String, dynamic>?> getProjectDetail(int id) async => {
    'id': id,
    'name': 'Borrador remoto',
    'is_creator': creator,
    'is_admin': true,
    'draft': true,
  };
  @override
  Future<bool> deleteProject(int id) async {
    deletes++;
    return true;
  }
}

Widget app(Widget content) => MaterialApp(
  locale: const Locale('es'),
  theme: AppTheme.light,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: content),
);
Future<void> choose(WidgetTester tester, String action) async {
  await tester.tap(find.byType(PopupMenuButton<String>));
  await tester.pumpAndSettle();
  await tester.tap(
    find.byWidgetPredicate(
      (w) => w is PopupMenuItem<String> && w.value == action,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets(
    'administrators can share and edit but cannot delete the project',
    (tester) async {
      await tester.pumpWidget(
        app(
          ManagedProjectActions(
            project: Project(
              id: 9,
              name: 'Administrado',
              isAdmin: true,
              isDraft: true,
            ),
            onEdit: () async {},
            onChanged: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      expect(find.text('Compartir enlace'), findsOneWidget);
      expect(find.text('Administradores'), findsOneWidget);
      expect(find.text('Copiar enlace'), findsOneWidget);
      expect(find.text('Eliminar proyecto'), findsNothing);
    },
  );
  testWidgets(
    'remote deletion requires confirmation and refreshes only on success',
    (tester) async {
      final projects = _Projects();
      var refreshed = 0;
      await tester.pumpWidget(
        app(
          ManagedProjectActions(
            project: Project(
              id: 9,
              name: 'Borrador remoto',
              isCreator: true,
              isDraft: true,
            ),
            service: projects,
            onEdit: () async {},
            onChanged: () async {
              refreshed++;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      await choose(tester, 'delete');
      expect(projects.deletes, 0);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(projects.deletes, 0);
      await choose(tester, 'delete');
      await tester.tap(find.widgetWithText(FilledButton, 'Borrar'));
      await tester.pumpAndSettle();
      expect(projects.deletes, 1);
      expect(refreshed, 1);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'a stale creator flag does not allow deletion after a permission change',
    (tester) async {
      final projects = _Projects()..creator = false;
      await tester.pumpWidget(
        app(
          ManagedProjectActions(
            project: Project(
              id: 9,
              name: 'Borrador remoto',
              isCreator: true,
              isDraft: true,
            ),
            service: projects,
            onEdit: () async {},
            onChanged: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await choose(tester, 'delete');
      expect(find.byType(AlertDialog), findsNothing);
      expect(projects.deletes, 0);
    },
  );
  testWidgets(
    'management excludes foreign drafts and includes administrator drafts',
    (tester) async {
      await tester.pumpWidget(
        app(
          PersonalManagementPanel(
            projects: const [],
            drafts: [
              Project(id: 1, name: 'Ajeno', isDraft: true),
              Project(
                id: 2,
                name: 'De mi equipo',
                isDraft: true,
                isAdmin: true,
              ),
            ],
            onCreate: () {},
            onRefresh: () async {},
            onOpen: (_) async {},
            onOpenDraft: (_) async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Borradores'));
      await tester.pumpAndSettle();
      expect(find.text('Ajeno'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('De mi equipo'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('De mi equipo'), findsOneWidget);
    },
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/models/project_editor.dart';
import 'package:geonity/screens/project_workspace_screen.dart';
import 'package:geonity/screens/project_form_builder_screen.dart';
import 'package:geonity/screens/project_question_editor_screen.dart';
import 'package:geonity/services/project_editor_controller.dart';
import 'package:geonity/services/project_editor_service.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/widgets/brand_header.dart';
import 'package:geonity/widgets/local_project_drafts.dart';

Widget app(Widget content, {double scale = 1, bool dark = false}) =>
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
      home: content,
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets(
    'local drafts require confirmation and delete only the chosen draft',
    (tester) async {
      final store = ProjectDraftStore(4);
      final first = ProjectEditorDocument.create('Borrador de prueba', 'es');
      final second = ProjectEditorDocument(
        localId: 'keep',
        data: ProjectEditorDocument.create('Conservar', 'es').data,
      );
      await store.save(first);
      await store.save(second);
      await tester.pumpWidget(
        app(Scaffold(body: LocalProjectDrafts(store: store))),
      );
      await tester.pumpAndSettle();
      final trash = find.descendant(
        of: find.ancestor(
          of: find.text('Borrador de prueba'),
          matching: find.byType(ListTile),
        ),
        matching: find.byType(IconButton),
      );
      await tester.tap(trash);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar borrador local'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect((await store.list()).length, 2);
      await tester.tap(trash);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar borrador local'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Borrar'));
      await tester.pumpAndSettle();
      expect((await store.list()).single.name, 'Conservar');
      expect(find.text('Borrador de prueba'), findsNothing);
      expect(find.text('Conservar'), findsOneWidget);
    },
  );
  testWidgets('long question and keyboard keep the save action usable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 750);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    final q = ProjectQuestion.empty(ProjectQuestionType.text);
    q.data['question_text'] = {'default': 'Pregunta científica extensa. ' * 12};
    await tester.pumpWidget(
      app(
        ProjectQuestionEditorScreen(
          question: q,
          onChanged: (_) {},
          onSave: () async {},
        ),
        scale: 2,
      ),
    );
    await tester.pumpAndSettle();
    final save = tester.getRect(find.widgetWithText(FilledButton, 'Guardar'));
    expect(save.height, greaterThanOrEqualTo(48));
    expect(save.bottom, lessThanOrEqualTo(750 - 280));
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'name and introduction share one screen and create a durable local draft',
    (tester) async {
      await tester.pumpWidget(
        app(ProjectWorkspaceScreen(store: ProjectDraftStore(4))),
      );
      await tester.pumpAndSettle();
      expect(find.text('Vamos a crear tu proyecto'), findsOneWidget);
      expect(find.byKey(const ValueKey('editor-project-name')), findsOneWidget);
      expect(find.byType(BrandHeader), findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('editor-project-name')),
        'Proyecto del colegio',
      );
      await tester.tap(find.text('Crear borrador y continuar'));
      await tester.pumpAndSettle();
      expect(find.byType(ProjectEditorHub), findsOneWidget);
      expect(
        (await ProjectDraftStore(4).list()).single.name,
        'Proyecto del colegio',
      );
      expect(find.text('Borrador'), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        app(ProjectWorkspaceScreen(store: ProjectDraftStore(4))),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Proyecto del colegio'),
        140,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final recovered = (await ProjectDraftStore(4).list()).single;
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        app(
          ProjectWorkspaceScreen(
            store: ProjectDraftStore(4),
            localDraftId: recovered.localId,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ProjectEditorHub), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final scale in [1.0, 2.0]) {
    for (final dark in [false, true]) {
      testWidgets('workspace fits 320px, scale=$scale, dark=$dark', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final d = ProjectEditorDocument.create(
          'Proyecto de biodiversidad con un nombre largo',
          'es',
        );
        final c = ProjectEditorController(
          document: d,
          store: ProjectDraftStore(5),
          service: ProjectEditorService(),
        );
        await tester.pumpWidget(
          app(
            ProjectEditorHub(controller: c),
            scale: scale,
            dark: dark,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
          find.text('Formulario de observaciones'),
          140,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Formulario de observaciones'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Añadir pregunta'),
          140,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Añadir pregunta'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Selección única'),
          180,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.pumpAndSettle();
        expect(find.text('Selección única'), findsOneWidget);
        expect(find.text('Selección múltiple'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('QR / Código de barras'),
          180,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.pumpAndSettle();
        expect(find.text('QR / Código de barras'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        c.dispose();
      });
    }
  }

  testWidgets(
    'question edits auto-save partial work and retain choices and translations',
    (tester) async {
      final question = ProjectQuestion.empty(ProjectQuestionType.single);
      question.data['question_text'] = {'default': 'Especie', 'en': 'Species'};
      question.data['choices'] = [
        {
          'value': 'bird',
          'label': {'default': 'Ave', 'en': 'Bird'},
        },
      ];
      var current = question;
      await tester.pumpWidget(
        app(
          ProjectQuestionEditorScreen(
            question: question,
            onChanged: (q) => current = q,
            onSave: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Especie observada');
      expect(current.data['question_text']['en'], 'Species');
      expect(current.data['question_text']['default'], 'Especie observada');
      expect(current.choices.single['value'], 'bird');
      expect(current.choices.single['label']['en'], 'Bird');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('published form is read-only even with no observations', (
    tester,
  ) async {
    final d = ProjectEditorDocument.create('Publicado', 'es')..serverId = 12;
    d.data['draft'] = false;
    d.data['is_creator'] = true;
    final q = ProjectQuestion.empty(ProjectQuestionType.text);
    q.data['question_text'] = 'Especie';
    d.questions.add(q);
    final c = ProjectEditorController(
      document: d,
      store: ProjectDraftStore(7),
      service: ProjectEditorService(),
    );
    await tester.pumpWidget(app(ProjectFormBuilderScreen(controller: c)));
    await tester.pumpAndSettle();
    expect(find.text('Añadir pregunta'), findsNothing);
    expect(find.textContaining('El formulario está protegido'), findsOneWidget);
    c.setQuestions([]);
    expect(d.questions.length, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    c.dispose();
  });
}

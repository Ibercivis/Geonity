import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/models/project_editor.dart';
import 'package:geonity/models/project_detail.dart';
import 'package:geonity/services/project_cover_service.dart';
import 'package:geonity/services/project_map_preferences.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/theme/app_icons.dart';
import 'package:geonity/widgets/own_profile_content.dart';
import 'package:geonity/widgets/map_context_header.dart';
import 'package:geonity/widgets/project_validation.dart';
import 'package:geonity/widgets/project_detail_content.dart';
import 'package:geonity/widgets/project_topic_selector.dart';
import 'package:geonity/models/organization.dart';
import 'package:geonity/services/organization_service.dart';
import 'package:geonity/services/project_editor_controller.dart';
import 'package:geonity/services/project_editor_service.dart';
import 'package:geonity/services/project_service.dart';
import 'package:geonity/screens/project_workspace_screen.dart';

class _Topics extends ProjectService {
  @override
  Future<List<Map<String, dynamic>>> getTopics() async => [];
}

class _Organizations extends OrganizationService {
  int calls = 0;
  @override
  Future<List<Organization>> getMyOrganizations({
    bool throwOnError = false,
  }) async {
    if (++calls == 1) throw const HttpException('offline');
    return [];
  }
}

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
      home: Scaffold(body: content),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('organization failure can retry into an honest empty state', (
    tester,
  ) async {
    final c = ProjectEditorController(
      document: ProjectEditorDocument.create('Proyecto', 'es'),
      store: ProjectDraftStore(999),
      service: ProjectEditorService(),
    );
    final service = _Organizations();
    await tester.pumpWidget(
      app(ProjectOrganizationsPickerScreen(controller: c, service: service)),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Reintentar'));
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(service.calls, 2);
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('No hay organizaciones disponibles'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    c.dispose();
  });
  testWidgets('review focuses the exact topics field at large text size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 750);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final c = ProjectEditorController(
      document: ProjectEditorDocument.create('Proyecto', 'es'),
      store: ProjectDraftStore(999),
      service: ProjectEditorService(),
    );
    await tester.pumpWidget(
      app(
        ProjectInformationScreen(
          controller: c,
          service: _Topics(),
          initialIssue: const ProjectValidationIssue(
            0,
            'topics',
            'Temáticas pendientes',
          ),
        ),
        scale: 2,
      ),
    );
    await tester.pumpAndSettle();
    final focused = find.byWidgetPredicate(
      (w) => w is EditorFieldFocus && w.selected,
    );
    expect(focused, findsOneWidget);
    expect(
      tester.getRect(focused).overlaps(const Rect.fromLTWH(0, 0, 320, 650)),
      true,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      app(ProjectSettingsScreen(controller: c), scale: 2, dark: true),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Configuración avanzada'), 200);
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Configuración avanzada'));
    await tester.pumpAndSettle();
    final l = AppLocalizations.of(
      tester.element(find.byType(ProjectSettingsScreen)),
    )!;
    await tester.scrollUntilVisible(find.text(l.projectEnded), 250);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    c.dispose();
  });
  test('cover rejects a truncated JPEG and decodes valid PNG bytes', () async {
    final directory = await Directory.systemTemp.createTemp('geonity-cover-');
    addTearDown(() => directory.delete(recursive: true));
    final bad = File('${directory.path}/bad.jpg');
    await bad.writeAsBytes([0xff, 0xd8, 0xff, 0xe0, 0, 0]);
    await expectLater(validateProjectCover(bad), throwsFormatException);
    final png = File('${directory.path}/valid.png');
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawColor(Colors.blue, BlendMode.src);
    final picture = recorder.endRecording();
    final image = await picture.toImage(8, 8);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await png.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
    picture.dispose();
    await validateProjectCover(png);
    final empty = File('${directory.path}/empty.jpg');
    await empty.writeAsBytes([]);
    await expectLater(validateProjectCover(empty), throwsFormatException);
  });
  test(
    'base map preferences are isolated per project and survive reload',
    () async {
      expect(await ProjectMapPreferences.satellite(12), false);
      await ProjectMapPreferences.setSatellite(12, true);
      expect(await ProjectMapPreferences.satellite(12), true);
      expect(await ProjectMapPreferences.satellite(13), false);
    },
  );
  testWidgets('review identifies fields, corrupt cover, options and settings', (
    tester,
  ) async {
    final d = ProjectEditorDocument.create('', 'es');
    d.data['_cover_error'] = true;
    d.data['is_private'] = true;
    d.data['is_global'] = false;
    final q = ProjectQuestion.empty(ProjectQuestionType.single);
    q.data['question_text'] = {'default': 'Especie'};
    d.questions.add(q);
    late AppLocalizations l;
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) {
            l = AppLocalizations.of(context)!;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final issues = projectValidationIssues(d, l);
    expect(
      issues.map((i) => i.field),
      containsAll([
        'name',
        'cover',
        'description',
        'topics',
        'options',
        'countries',
        'privacy',
      ]),
    );
    expect(issues.singleWhere((i) => i.field == 'cover').error, true);
    expect(
      issues.singleWhere((i) => i.field == 'options').questionKey,
      q.localKey,
    );
    expect(
      issues.any((i) => i.field == 'form'),
      false,
    ); // One question is enough.
  });
  testWidgets('topic search keeps selected topics while filtering', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        ProjectTopicSelector(
          topics: const [
            {'id': 1, 'topic': 'Agua'},
            {'id': 2, 'topic': 'Bosques'},
          ],
          selected: const {1},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('project-topic-search')),
      'Bos',
    );
    await tester.pumpAndSettle();
    expect(find.text('Agua'), findsNothing);
    await tester.tap(find.text('Bosques'));
    await tester.enterText(
      find.byKey(const ValueKey('project-topic-search')),
      '',
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
          .every((w) => w.value == true),
      true,
    );
  });
  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'own profile has real counts and no null placeholders at $scale',
      (tester) async {
        tester.view.physicalSize = const Size(320, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var opened = false;
        await tester.pumpWidget(
          app(
            OwnProfileContent(
              data: const {
                'first_name': 'Ana',
                'last_name': 'null',
                'username': 'ana',
                'biography': 'undefined',
              },
              observations: 42,
              createdProjects: 3,
              onBack: () {},
              onEdit: () {},
              onSettings: () {},
              onSpace: () => opened = true,
              onCommunity: () {},
            ),
            scale: scale,
            dark: scale == 2,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Ana'), findsOneWidget);
        expect(find.text('null'), findsNothing);
        expect(find.text('undefined'), findsNothing);
        await tester.scrollUntilVisible(find.text('Mi espacio'), 250);
        await Scrollable.ensureVisible(
          tester.element(find.text('Mi espacio')),
          alignment: .5,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mi espacio'));
        expect(opened, true);
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets(
      'map header supports long names, zero counts and back at $scale',
      (tester) async {
        tester.view.physicalSize = const Size(320, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var back = false;
        await tester.pumpWidget(
          app(
            Align(
              alignment: Alignment.topCenter,
              child: MapContextHeader(
                name:
                    'Un proyecto con un nombre muy extenso para comprobar el mapa',
                count: 0,
                pending: 2,
                onBack: () => back = true,
                onRefresh: () {},
              ),
            ),
            scale: scale,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('0 observaciones'), findsOneWidget);
        await tester.tap(find.byIcon(AppIcons.back));
        expect(back, true);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('detail keeps contextual controls and pins title after cover', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var shared = 0;
    await tester.pumpWidget(
      app(
        ProjectDetailContent(
          project: ProjectDetail(
            id: 982,
            authenticated: true,
            data: {
              'name':
                  'Proyecto de seguimiento de biodiversidad en entornos naturales y urbanos',
              'draft': false,
              'ended': false,
              'description': '<p>${'Contenido científico. ' * 100}</p>',
            },
          ),
          categories: const [],
          organizations: const [],
          liked: false,
          onBack: () {},
          onShare: () => shared++,
          onOptions: () {},
          onLike: () {},
          onMap: () {},
          onOrganization: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('project-pinned-title')), findsNothing);
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('project-pinned-title')), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.share));
    expect(shared, 1);
    expect(tester.takeException(), isNull);
  });
}

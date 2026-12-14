// Run with flutter test tool/capture_project_editor_test.dart
// --dart-define=REVIEW_FONT=<Flutter SDK>/bin/cache/artifacts/material_fonts/roboto-regular.ttf
// Only local example documents are rendered. This tool never submits API data.
import 'dart:io';
import 'package:geonity/screens/explore_projects_screen.dart';
import 'package:geonity/screens/personal_activity_screen.dart';
import 'package:geonity/services/personal_activity_service.dart';
import 'package:geonity/services/organization_service.dart';
import 'package:geonity/services/project_service.dart';
import 'package:geonity/models/organization.dart';
import 'package:geonity/models/project_detail.dart';
import 'package:geonity/models/explore_projects.dart';
import 'package:geonity/widgets/brand_header.dart';
import 'package:geonity/widgets/brand_wash.dart';
import 'package:geonity/widgets/mobile_navigation.dart';
import 'package:geonity/widgets/own_profile_content.dart';
import 'package:geonity/widgets/project_detail_content.dart';
import 'package:geonity/widgets/map_context_header.dart';

import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/models/project_editor.dart';
import 'package:geonity/screens/project_workspace_screen.dart';
import 'package:geonity/screens/project_form_builder_screen.dart';
import 'package:geonity/screens/project_question_editor_screen.dart';
import 'package:geonity/services/project_editor_controller.dart';
import 'package:geonity/services/project_editor_service.dart';
import 'package:geonity/theme/app_icons.dart';
import 'package:geonity/theme/app_theme.dart';

class _PreviewTopics extends ProjectService {
  @override
  Future<List<Map<String, dynamic>>> getTopics() async => [
    {'id': 1, 'topic': 'Biodiversidad'},
    {'id': 20, 'topic': 'Ecología'},
  ];
}

class _PreviewOrganizations extends OrganizationService {
  @override
  Future<List<Organization>> getMyOrganizations({
    bool throwOnError = false,
  }) async => [];
}

void main() {
  testWidgets('capture real project editor widgets with local example data', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // Explicit flutter_test harness outside test/ so captures are opt-in.
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final previousShadows = debugDisableShadows;
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = previousShadows);
    await tester.runAsync(() async {
      final font = FontLoader('Roboto');
      font.addFont(
        File(
          const String.fromEnvironment('REVIEW_FONT'),
        ).readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
      );
      await font.load();
      // Explicit button styles can fall back to the test engine's Ahem font.
      // Register the same real Roboto font for that fallback in captures only.
      final fallback = FontLoader('Ahem');
      fallback.addFont(
        File(
          const String.fromEnvironment('REVIEW_FONT'),
        ).readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
      );
      await fallback.load();
      for (final pair in [
        (AppIcons.profile, 'Phosphor.ttf'),
        (AppIcons.favoriteSelected, 'Phosphor-Fill.ttf'),
      ]) {
        final loader = FontLoader(
          'packages/${pair.$1.fontPackage}/${pair.$1.fontFamily}',
        );
        loader.addFont(
          rootBundle.load('packages/phosphor_icons/lib/fonts/${pair.$2}'),
        );
        await loader.load();
      }
    });
    await tester.runAsync(() async {
      final material = FontLoader('MaterialIcons');
      material.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await material.load();
    });
    final boundary = GlobalKey();
    final base = AppTheme.light;
    final theme = base.copyWith(
      textTheme: base.textTheme.apply(fontFamily: 'Roboto'),
      chipTheme: base.chipTheme.copyWith(
        labelStyle:
            base.chipTheme.labelStyle?.copyWith(fontFamily: 'Roboto') ??
            const TextStyle(fontFamily: 'Roboto'),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: base.elevatedButtonTheme.style?.copyWith(
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontFamily: 'Roboto', fontSize: 14),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          textStyle: const TextStyle(fontFamily: 'Roboto', fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          textStyle: const TextStyle(fontFamily: 'Roboto', fontSize: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(fontFamily: 'Roboto', fontSize: 14),
        ),
      ),
    );
    Future<void> capture(
      Widget page,
      String name, {
      bool scrolled = false,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(name),
          theme: theme,
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => const SizedBox.shrink()),
          onGenerateInitialRoutes: (_) => [
            MaterialPageRoute<void>(builder: (_) => const SizedBox.shrink()),
            MaterialPageRoute<void>(
              builder: (_) => RepaintBoundary(key: boundary, child: page),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() => precacheImage(const AssetImage('Icon-geonity.png'), boundary.currentContext!));
      await tester.pumpAndSettle();
      if (scrolled) {
        await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -140));
        await tester.pumpAndSettle();
        if (find.text('Ver más').evaluate().isNotEmpty) {
          await tester.tap(find.text('Ver más'));
          await tester.pumpAndSettle();
        }
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, -700),
        );
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
      await tester.runAsync(() async {
        final image =
            await (boundary.currentContext!.findRenderObject()
                    as RenderRepaintBoundary)
                .toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('build/ux-iteration-previews/$name.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }

    await capture(
      ProjectWorkspaceScreen(store: ProjectDraftStore(999)),
      '01-inicio',
    );
    final d = ProjectEditorDocument.create(
      'Observatorio de biodiversidad',
      'es',
    );
    for (final (type, text) in [
      (ProjectQuestionType.single, 'Especie observada'),
      (ProjectQuestionType.number, 'Número de individuos'),
      (ProjectQuestionType.image, 'Fotografía'),
    ]) {
      final q = ProjectQuestion.empty(type);
      q.data['question_text'] = {'default': text};
      q.data['mandatory'] = type != ProjectQuestionType.number;
      if (type == ProjectQuestionType.single) {
        q.data['choices'] = [
          {
            'value': 'bird',
            'label': {'default': 'Ave'},
          },
        ];
      }
      d.questions.add(q);
    }
    d.questions.last.data['question_help'] = {
      'default': 'Añade una imagen clara de la especie observada.',
    };
    final c = ProjectEditorController(
      document: d,
      store: ProjectDraftStore(999),
      service: ProjectEditorService(),
    )..state = ProjectSaveState.local;
    await capture(ProjectEditorHub(controller: c), '02-editor');
    await capture(ProjectFormBuilderScreen(controller: c), '03-formulario');
    await capture(
      ProjectQuestionEditorScreen(
        question: d.questions.last,
        onChanged: (_) {},
        onSave: () async {},
      ),
      '04-pregunta',
    );
    await capture(ProjectReviewScreen(controller: c), '05-revision');
    await capture(
      ProjectInformationScreen(controller: c, service: _PreviewTopics()),
      '06-informacion',
    );
    await capture(ProjectSettingsScreen(controller: c), '07-configuracion');
    await capture(
      ProjectOrganizationsPickerScreen(
        controller: c,
        service: _PreviewOrganizations(),
      ),
      '08-organizaciones',
    );
    await capture(ProjectMapSettingsScreen(controller: c), '09-mapa-basico');
    Widget primary(Widget panel, int section) => Scaffold(
      body: Column(
        children: [
          BrandHeader(
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(AppIcons.notifications),
              ),
              IconButton(onPressed: () {}, icon: const Icon(AppIcons.profile)),
            ],
          ),
          Expanded(child: panel),
        ],
      ),
      bottomNavigationBar: MobileNavigationBar(
        selectedIndex: section,
        onSelected: (_) {},
      ),
    );
    final rows = [
      {
        'id': 991,
        'name': 'Observatorio de biodiversidad',
        'description': 'Registra observaciones de flora y fauna en tu entorno.',
        'draft': false,
        'ended': false,
        'topic': [1],
        'contributions': 42,
        'total_likes': 3,
      },
      {
        'id': 992,
        'name': 'Calidad del agua',
        'description': 'Participa en el seguimiento de nuestros ríos.',
        'draft': false,
        'ended': false,
        'topic': [25],
        'contributions': 16,
        'total_likes': 2,
      },
    ];
    final catalog = ExploreCatalog.fromJson(rows);
    await capture(
      primary(
        ExploreProjectsPanel(
          catalog: catalog,
          onRefresh: () async {},
          onOpen: (_) async {},
          onFavorite: (_) async => true,
          onOrganizations: () {},
        ),
        1,
      ),
      '10-explorar',
    );
    final activity = PersonalActivityService()
      ..loaded = true
      ..observationCount = 42
      ..recent = [
        {
          'id': 998,
          'project_id': 991,
          'project_name': 'Observatorio de biodiversidad',
          'created_at': '2026-11-20T10:00:00Z',
        },
      ]
      ..participating = catalog.projects.map((e) => e.project).toList();
    await capture(
      primary(
        BrandWash(
          child: Column(
            children: [
              PersonalSpaceHeader(onChanged: (_) {}),
              Expanded(
                child: PersonalActivityPanel(
                  activity: activity,
                  onExplore: () {},
                ),
              ),
            ],
          ),
        ),
        2,
      ),
      '11-mi-espacio',
    );
    activity.dispose();
    Widget detail() => Scaffold(
      body: ProjectDetailContent(
        project: ProjectDetail(
          id: 991,
          authenticated: true,
          data: {
            ...rows.first,
            'name': 'Observatorio de biodiversidad y seguimiento del entorno',
            'creator_name': 'Equipo científico',
            'description':
                '<p>${'Registra observaciones de especies de flora y fauna para conocer la biodiversidad local. Consulta los objetivos y participa desde el mapa. ' * 5}</p>',
          },
        ),
        categories: const [],
        organizations: const [],
        liked: false,
        onBack: () {},
        onShare: () {},
        onOptions: () {},
        onLike: () {},
        onMap: () {},
        onOrganization: (_) {},
      ),
    );
    await capture(detail(), '12-ficha');
    tester.view.physicalSize = const Size(390, 600);
    await capture(detail(), '13-ficha-scroll', scrolled: true);
    tester.view.physicalSize = const Size(390, 844);
    await capture(
      Scaffold(
        body: OwnProfileContent(
          data: const {
            'first_name': 'Ana',
            'last_name': 'Ruiz',
            'username': 'ana.ruiz',
            'biography': 'Participo en proyectos de ciencia ciudadana.',
          },
          observations: 42,
          createdProjects: 3,
          onBack: () {},
          onEdit: () {},
          onSettings: () {},
          onSpace: () {},
          onCommunity: () {},
        ),
      ),
      '14-perfil',
    );
    await capture(
      Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Align(
              alignment: Alignment.topCenter,
              child: MapContextHeader(
                name: 'Observatorio de biodiversidad',
                count: 42,
                onBack: () {},
                onRefresh: () {},
              ),
            ),
          ),
        ),
      ),
      '15-cabecera-mapa',
    );
    await tester.pumpWidget(const SizedBox.shrink());
    c.dispose();
    debugDisableShadows = previousShadows;
  });
}

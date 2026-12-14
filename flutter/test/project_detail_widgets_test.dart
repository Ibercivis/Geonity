import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/theme/app_icons.dart';
import 'package:geonity/models/category.dart';
import 'package:geonity/models/organization.dart';
import 'package:geonity/models/project_detail.dart';
import 'package:geonity/services/category_service.dart';
import 'package:geonity/services/project_service.dart';
import 'package:geonity/services/project_links.dart';
import 'package:geonity/services/screen_routes.dart';
import 'package:geonity/screens/project_detail_screen.dart';
import 'package:geonity/widgets/project_detail_content.dart';

class _DetailProjects extends ProjectService {
  final Map<String, dynamic> data;
  int deletes = 0;
  int validations = 0;
  int likes = 0;
  _DetailProjects(this.data);
  @override
  Future<Map<String, dynamic>?> getProjectDetail(int projectId) async => data;
  @override
  Future<bool> deleteProject(int projectId) async {
    deletes++;
    return false;
  }

  @override
  Future<bool> validatePassword(int projectId, String password) async {
    validations++;
    return false;
  }

  @override
  Future<bool> toggleLike(int projectId) async {
    likes++;
    return true;
  }
}

class _DetailCategories extends CategoryService {
  @override
  Future<List<Category>> getCategories() async => [];
}

Widget _app(Widget content, {double scale = 1}) => MaterialApp(
  navigatorObservers: [screenRouteObserver],
  locale: const Locale('es'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: AppTheme.light,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: Scaffold(body: content),
);

ProjectDetail _detail(Map<String, dynamic> data) =>
    ProjectDetail(id: 220, data: data, authenticated: true);

void main() {
  testWidgets(
    'participation floats, compacts on scroll and stays compact on revisit',
    (tester) async {
      tester.view.physicalSize = const Size(390, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Widget content(int id) => _app(
        ProjectDetailContent(
          key: ValueKey(id),
          project: ProjectDetail(
            id: 9000,
            data: {
              'name': 'Proyecto de prueba',
              'description': '<p>Descripci?n del proyecto.</p>',
              'creator': {'username': 'Investigadora'},
            },
            authenticated: true,
          ),
          categories: [],
          organizations: [
            Organization(id: 1, principalName: 'Organizacion cientifica'),
            Organization(id: 2, principalName: 'Instituto de investigacion'),
          ],
          liked: false,
          onBack: () {},
          onShare: () {},
          onLike: () {},
          onMap: () {},
          onOrganization: (_) {},
        ),
      );
      await tester.pumpWidget(content(1));
      await tester.pumpAndSettle();
      expect(
        tester.widget<ProjectMapAction>(find.byType(ProjectMapAction)).compact,
        isFalse,
      );
      expect(find.byKey(const ValueKey('project-active-dot')), findsOneWidget);
      final cover = tester.getRect(find.byKey(const ValueKey('project-cover')));
      expect(cover.left, 0);
      expect(cover.top, 0);
      expect(cover.width, 390);
      final surface = tester.getRect(
        find.byKey(const ValueKey('project-editorial-surface')),
      );
      expect(surface.top, lessThan(cover.bottom));
      expect(surface.left, 0);
      expect(surface.width, cover.width);
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -140),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<ProjectMapAction>(find.byType(ProjectMapAction)).compact,
        isTrue,
      );
      await tester.pumpWidget(content(2));
      await tester.pumpAndSettle();
      expect(
        tester.widget<ProjectMapAction>(find.byType(ProjectMapAction)).compact,
        isTrue,
      );
      expect(
        tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position
            .pixels,
        0,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('detail resets on route return and excludes primary navigation', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'auth_key': 'test-session'});
    await tester.pumpWidget(
      _app(
        ProjectDetailScreen(
          projectId: 9100,
          projectService: _DetailProjects({
            'name': 'Proyecto de prueba',
            'description': List.filled(
              16,
              '<p>Long project description.</p>',
            ).join(),
          }),
          categoryService: _DetailCategories(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.byTooltip('Perfil'), findsNothing);
    await tester.tap(find.text('Ver más'));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels,
      greaterThan(0),
    );
    final navigator = Navigator.of(
      tester.element(find.byType(ProjectDetailContent)),
    );
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Mapa de prueba')),
      ),
    );
    await tester.pumpAndSettle();
    navigator.pop();
    await tester.pumpAndSettle();
    expect(
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels,
      0,
    );
    expect(
      tester.widget<ProjectMapAction>(find.byType(ProjectMapAction)).compact,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  test('shared links keep the stable route without private data', () {
    final link = ProjectLinks.shareUrl(220);
    expect(link.path, '/projects/220');
    expect(link.queryParameters, {'app': '1'});
    expect(ProjectLinks.projectId(link.toString()), 220);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('long detail content at text scale $scale', (tester) async {
      tester.view.physicalSize = const Size(320, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var maps = 0;
      final organizations = List.generate(
        4,
        (i) => Organization(
          id: i + 1,
          principalName: 'Organización científica con un nombre largo ${i + 1}',
        ),
      );
      await tester.pumpWidget(
        _app(
          ProjectDetailContent(
            project: _detail({
              'name':
                  'Proyecto de ciencia ciudadana con un título muy largo para pantallas pequeñas',
              'description':
                  '<p>Primera explicación del proyecto. ${'Descripción extensa con información científica. ' * 12}</p><p>Segundo párrafo sin modificar.</p>',
              'contributions': 799,
              'total_likes': 35,
            }),
            categories: List.generate(
              5,
              (i) => Category(
                id: i + 1,
                name: 'Temática científica ${i + 1}',
                icon: '',
              ),
            ),
            organizations: organizations,
            liked: false,
            onBack: () {},
            onShare: () {},
            onOptions: () {},
            onLike: () {},
            onMap: () => maps++,
            onOrganization: (_) {},
          ),
          scale: scale,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Activo'), findsOneWidget);
      expect(find.byIcon(AppIcons.observations), findsOneWidget);
      expect(find.text('Ver más'), findsOneWidget);
      await tester.ensureVisible(find.text('Ver más'));
      await tester.tap(find.text('Ver más'));
      await tester.pumpAndSettle();
      expect(find.text('Ver menos'), findsOneWidget);
      await tester.ensureVisible(find.text('Ver menos'));
      await tester.tap(find.text('Ver menos'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('+3'));
      await tester.tap(find.text('+3'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Temática científica 5'),
        150,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Temática científica 5'), findsOneWidget);
      Navigator.of(tester.element(find.text('Temática científica 5'))).pop();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Ver mapa y participar'));
      await tester.tap(find.text('Ver mapa y participar'));
      await tester.pumpAndSettle();
      expect(maps, 1);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'short description has no expander and finished project offers consultation',
    (tester) async {
      var maps = 0;
      await tester.pumpWidget(
        _app(
          ProjectDetailContent(
            project: _detail({
              'name': 'Finalizado',
              'ended': true,
              'is_private': true,
              'description': '<p>Descripción breve.</p>',
              'contributions': 342,
              'total_likes': 65,
            }),
            categories: [],
            organizations: [],
            liked: true,
            onBack: () {},
            onShare: () {},
            onLike: () {},
            onMap: () => maps++,
            onOrganization: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ver más'), findsNothing);
      expect(find.text('Privado'), findsOneWidget);
      expect(find.text('Ver mapa y participar'), findsNothing);
      expect(find.text('Consultar observaciones'), findsOneWidget);
      expect(find.byIcon(AppIcons.favoriteSelected), findsOneWidget);
      final favorite = tester.widget<TextButton>(
        find
            .ancestor(
              of: find.byIcon(AppIcons.favoriteSelected),
              matching: find.byType(TextButton),
            )
            .first,
      );
      expect(
        favorite.style?.foregroundColor?.resolve({}),
        Theme.of(
          tester.element(find.byIcon(AppIcons.favoriteSelected)),
        ).colorScheme.primary,
      );
      await tester.ensureVisible(find.text('Consultar observaciones'));
      await tester.tap(find.text('Consultar observaciones'));
      expect(maps, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('creator menu protects deletion and like updates once', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'auth_key': 'test-session'});
    final service = _DetailProjects({
      'id': 220,
      'name': 'Proyecto de prueba',
      'is_creator': true,
      'total_likes': 2,
      'contributions': 18,
      'private_data': true,
    });
    await tester.pumpWidget(
      _app(
        ProjectDetailScreen(
          projectId: 220,
          projectService: service,
          categoryService: _DetailCategories(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Editar proyecto'), findsNothing);
    await tester.tap(find.byTooltip('Opciones del proyecto'));
    await tester.pumpAndSettle();
    expect(find.text('Editar proyecto'), findsOneWidget);
    expect(find.text('Invitar administradores'), findsOneWidget);
    expect(find.text('Descargar datos del proyecto'), findsOneWidget);
    expect(find.text('Descargar para uso sin conexión'), findsOneWidget);
    await tester.tap(find.text('Eliminar proyecto'));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar «Proyecto de prueba»?'), findsOneWidget);
    expect(service.deletes, 0);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(service.deletes, 0);
    await tester.ensureVisible(find.byIcon(AppIcons.favorite));
    await tester.tap(find.byIcon(AppIcons.favorite));
    await tester.pumpAndSettle();
    expect(service.likes, 1);
    expect(find.text('3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('invited admin cannot delete; locked project requires password', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'auth_key': 'test-session'});
    final admin = _DetailProjects({
      'name': 'Administrado',
      'is_admin': true,
      'is_private': true,
    });
    await tester.pumpWidget(
      _app(
        ProjectDetailScreen(
          projectId: 220,
          projectService: admin,
          categoryService: _DetailCategories(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Opciones del proyecto'));
    await tester.pumpAndSettle();
    expect(find.text('Editar proyecto'), findsOneWidget);
    expect(find.text('Eliminar proyecto'), findsNothing);
    Navigator.of(tester.element(find.text('Editar proyecto'))).pop();
    await tester.pumpAndSettle();
    final locked = _DetailProjects({'name': 'Privado', 'is_private': true});
    await tester.pumpWidget(
      _app(
        ProjectDetailScreen(
          key: const ValueKey('private'),
          projectId: 221,
          projectService: locked,
          categoryService: _DetailCategories(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.byTooltip('Opciones del proyecto'), findsNothing);
    expect(locked.validations, 0);
    await tester.enterText(find.byType(TextField), 'incorrecta');
    await tester.tap(find.text('Aceptar'));
    await tester.pumpAndSettle();
    expect(locked.validations, 1);
    expect(tester.takeException(), isNull);
  });
}

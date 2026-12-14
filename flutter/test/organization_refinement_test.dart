import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:geonity/models/organization.dart';
import 'package:geonity/models/project.dart';
import 'package:geonity/screens/organizations_screen.dart';
import 'package:geonity/screens/organization_detail_screen.dart';
import 'package:geonity/widgets/organization_content.dart';
import 'package:geonity/widgets/project_card.dart';
import 'package:geonity/widgets/project_detail_content.dart';
import 'organization_final_ux_test.dart' as f;
import 'observation_capture_test.dart' as gps;
import 'package:geonity/screens/add_observation_screen.dart';
import 'package:geonity/services/observation_location_controller.dart';

class _MembersOnly extends f.OrganizationFixtureService {
  @override
  Future<Map<String, dynamic>?> getOrganizationDetail(int id) async => {
    ...?await super.getOrganizationDetail(id),
    'members': [
      {'id': 3},
      {'id': 3},
    ],
  };
}

void main() {
  testWidgets(
    'GPS instructions reflect explicit confirmation, not just an available fix',
    (tester) async {
      final source = gps.CapturePositions();
      late ObservationLocationController location;
      await tester.pumpWidget(
        gps.captureApp(
          AddObservationScreen(
            fieldFormId: 1,
            projectId: 1,
            latitude: 41,
            longitude: -1,
            initialPosition: gps.captureFix(),
            positionSource: source,
            fields: [gps.captureField(1, 'STR', label: 'Código')],
            mapBuilder: (context, controller, satellite) {
              location = controller;
              return gps.captureMap(context, controller, satellite);
            },
            observationService: gps.CaptureUploads(),
            offlineService: gps.CaptureOffline(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(location.fresh, true);
      expect(location.confirmed, false);
      expect(
        find.text(
          'Tu ubicación puede variar mientras se ajusta la señal GPS. Espera a conseguir una precisión adecuada y, cuando estés conforme, abre el mapa y pulsa “Usar esta ubicación” para fijar el punto.',
        ),
        findsOneWidget,
      );
      await tester.enterText(
        find.byType(TextFormField).first,
        'Preserved answer',
      );
      location.confirm();
      await tester.pump();
      source.events.add(gps.captureFix(latitude: 43, accuracy: 2));
      await tester.pump(const Duration(seconds: 1));
      expect(
        find.text(
          'Ubicación confirmada. El punto permanecerá fijo hasta que decidas cambiarlo.',
        ),
        findsOneWidget,
      );
      expect(find.text('Preserved answer'), findsOneWidget);
      expect(location.selection.latitude, 41);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await source.events.close();
    },
  );

  testWidgets(
    'directory remains usable at narrow width and doubled text size',
    (tester) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        f.organizationTestApp(
          OrganizationsPage(
            organizationService: f.OrganizationFixtureService(),
            isSignedIn: () async => true,
          ),
          scale: 2,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Organizaciones'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('organization-type-filter')),
      );
      await tester.tap(find.byKey(const ValueKey('organization-type-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Association'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Mis organizaciones (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mis organizaciones (1)'));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(OrganizationDirectoryTile, 'Beta'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'compact directory filters combine, cancel and clear without losing search',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        f.organizationTestApp(
          OrganizationsPage(
            organizationService: f.OrganizationFixtureService(),
            isSignedIn: () async => true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final filter = find.byKey(const ValueKey('organization-type-filter'));
      expect(
        tester.getRect(filter).left,
        greaterThan(tester.getRect(find.byType(TextField)).right),
      );
      expect(find.text('Todas (2)'), findsOneWidget);
      expect(find.text('Mis organizaciones (1)'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Beta');
      await tester.tap(filter);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Research'));
      await tester.pumpAndSettle();
      expect(
        find.text('No hay organizaciones con estos filtros.'),
        findsOneWidget,
      );
      await tester.tap(filter);
      await tester.pumpAndSettle();
      // Dismissing the panel is not a new filter selection.
      await tester.tapAt(const Offset(10, 30));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('organization-active-type')),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Limpiar filtros'));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(OrganizationDirectoryTile, 'Beta'),
        findsOneWidget,
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Beta',
      );
      await tester.tap(filter);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Association'));
      await tester.pumpAndSettle();
      await tester.tap(filter);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Todos los tipos'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('organization-active-type')),
        findsNothing,
      );
      expect(
        find.widgetWithText(OrganizationDirectoryTile, 'Beta'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'member statistics count only deduplicated server members, not extra admin or creator roles',
    (tester) async {
      await tester.pumpWidget(
        f.organizationTestApp(
          OrganizationDetailScreen(
            organizationId: 1,
            organizationService: _MembersOnly(),
            projectService: f.OrganizationFixtureProjects(),
            userIdProvider: () async => null,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('organization-member-count')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      expect(find.text('Miembro'), findsOneWidget);
      expect(
        find.text('Esta organización todavía no tiene proyectos asociados.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final contacts in [
    (false, false),
    (true, false),
    (false, true),
    (true, true),
  ]) {
    testWidgets(
      'contact condition ${contacts.$1}/${contacts.$2} stays bounded and opens the exact URI',
      (tester) async {
        tester.view.physicalSize = const Size(320, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final opened = <Uri>[];
        final website = 'https://${'longdomain' * 5}.org/path';
        final email = '${'address' * 5}@example.org';
        await tester.pumpWidget(
          f.organizationTestApp(
            Scaffold(
              body: OrganizationProfileContent(
                organization: Organization(
                  id: 1,
                  principalName: 'An organisation with a long name',
                ),
                projects: const [],
                types: 'Research · Association',
                memberCount: contacts.$1 ? 1 : 0,
                website: contacts.$1 ? website : null,
                email: contacts.$2 ? email : null,
                onBack: () {},
                onLink: opened.add,
              ),
            ),
            scale: 2,
          ),
        );
        await tester.pumpAndSettle();
        final projectCount = tester.getRect(
          find.byKey(const ValueKey('organization-project-count')),
        );
        final memberCount = tester.getRect(
          find.byKey(const ValueKey('organization-member-count')),
        );
        expect(projectCount.size, memberCount.size);
        expect(find.text(contacts.$1 ? 'Miembro' : 'Miembros'), findsOneWidget);
        expect(
          find.text('Contacto'),
          contacts.$1 || contacts.$2 ? findsOneWidget : findsNothing,
        );
        expect(
          find.byKey(const ValueKey('organization-website')),
          contacts.$1 ? findsOneWidget : findsNothing,
        );
        expect(
          find.byKey(const ValueKey('organization-email')),
          contacts.$2 ? findsOneWidget : findsNothing,
        );
        if (contacts.$1) {
          final link = find.byKey(const ValueKey('organization-website'));
          await tester.ensureVisible(link);
          await tester.pumpAndSettle();
          await tester.tap(link);
          expect(opened.last, Uri.parse(website));
        }
        if (contacts.$2) {
          final link = find.byKey(const ValueKey('organization-email'));
          await tester.ensureVisible(link);
          await tester.pumpAndSettle();
          await tester.tap(link);
          expect(opened.last, Uri(scheme: 'mailto', path: email));
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets(
    'rich description expands and collapses without losing HTML or expansion on scrolling',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final html =
          '<p><strong>Rich description</strong><br>${'A long description with enough detail. ' * 18}</p><p><a href="https://example.org/research">Research link</a></p>';
      await tester.pumpWidget(
        f.organizationTestApp(
          Scaffold(
            body: OrganizationProfileContent(
              organization: Organization(
                id: 1,
                principalName: 'Research organisation',
                description: html,
              ),
              projects: [
                Project(
                  id: 1,
                  name: 'Associated project',
                  contributions: 7,
                  totalLikes: 2,
                ),
              ],
              types: 'Association',
              memberCount: 2,
              onBack: () {},
              onLink: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final description = find.byType(ProjectDescription);
      final collapsed = tester.getSize(description).height;
      expect(find.text('Ver más'), findsOneWidget);
      await tester.ensureVisible(find.text('Ver más'));
      await tester.tap(find.text('Ver más'));
      await tester.pumpAndSettle();
      expect(tester.getSize(description).height, greaterThan(collapsed + 100));
      expect(tester.widget<HtmlWidget>(find.byType(HtmlWidget)).html, html);
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ver menos'), findsOneWidget);
      final lastLine = tester.getRect(description).bottom;
      final stats = tester
          .getRect(find.byKey(const ValueKey('organization-project-count')))
          .top;
      expect(stats, greaterThanOrEqualTo(lastLine));
      await tester.ensureVisible(find.text('Ver menos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver menos'));
      await tester.pumpAndSettle();
      expect(tester.getSize(description).height, collapsed);
      expect(find.byType(ProjectCard), findsOneWidget);
      expect(
        find.text('Esta organización todavía no tiene proyectos asociados.'),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'short description has no expand action and cover remains within compact limits',
    (tester) async {
      await tester.pumpWidget(
        f.organizationTestApp(
          Scaffold(
            body: OrganizationProfileContent(
              organization: Organization(
                id: 1,
                principalName: 'Short name',
                description: '<p>Short text.</p>',
              ),
              projects: const [],
              types: '',
              memberCount: 0,
              onBack: () {},
              onLink: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ver más'), findsNothing);
      final height = tester
          .getSize(find.byKey(const ValueKey('organization-cover')))
          .height;
      expect(height, inInclusiveRange(180, 220));
      expect(tester.takeException(), isNull);
    },
  );
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/models/organization.dart';
import 'package:geonity/screens/organizations_screen.dart';
import 'package:geonity/screens/create_organization_screen.dart';
import 'package:geonity/screens/organization_detail_screen.dart';
import 'package:geonity/services/project_service.dart';
import 'package:geonity/models/project.dart';
import 'package:geonity/services/organization_service.dart';
import 'package:geonity/widgets/organization_content.dart';
import 'package:geonity/widgets/html_rich_editor.dart';
import 'package:geonity/theme/app_theme.dart';

class OrganizationFixtureService extends OrganizationService {
  int? viewerId;
  @override
  Future<Map<String, dynamic>?> getOrganizationDetail(
    int organizationId,
  ) async => {
    'id': organizationId,
    'principalName': 'Public organization',
    'creator': 1,
    'administrators': [2],
    'members': [
      {'id': 1},
      {'id': 2},
      {'id': 3},
    ],
    'is_creator': viewerId == 1,
    'is_admin': viewerId == 2,
    'is_member': viewerId != null,
    'contactName': 'PRIVATE CONTACT',
    'type': [1],
  };
  int creates = 0;
  String? submittedName;
  String? submittedDescription;
  String? submittedContactName;
  bool failDirectory = false;
  @override
  Future<List<Organization>> getOrganizations({
    bool throwOnError = false,
  }) async {
    if (failDirectory) throw const HttpException('fixture');
    return [
      Organization(id: 1, principalName: 'Alpha', typeIds: [1]),
      Organization(id: 2, principalName: 'Beta', typeIds: [2]),
    ];
  }

  @override
  Future<List<Organization>> getMyOrganizations({
    bool throwOnError = false,
  }) async => [
    Organization(id: 2, principalName: 'Beta', typeIds: [2]),
  ];
  @override
  Future<List<Map<String, dynamic>>> getOrganizationTypes() async => [
    {'id': 1, 'type': 'Research'},
    {'id': 2, 'type': 'Association'},
  ];
  @override
  Future<bool> createOrganization({
    required String principalName,
    String? description,
    String? url,
    String? contactName,
    String? contactMail,
    List<int>? typeIds,
    bool isGlobal = true,
    List<String>? countries,
    File? logo,
    File? cover,
  }) async {
    creates++;
    submittedName = principalName;
    submittedDescription = description;
    submittedContactName = contactName;
    lastFieldErrors = {'principalName': 'Server rejected name'};
    lastError = 'Server rejected name';
    return false;
  }
}

class OrganizationFixtureProjects extends ProjectService {
  @override
  Future<List<Project>> getProjectsByOrganization(
    int organizationId, {
    bool throwOnError = false,
  }) async => [];
}

Widget organizationTestApp(Widget page, {double scale = 1}) => MaterialApp(
  locale: const Locale('es'),
  theme: AppTheme.light,
  localizationsDelegates: [
    ...AppLocalizations.localizationsDelegates,
    FlutterQuillLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: page,
);

void main() {
  for (final id in [1, 2, 3]) {
    testWidgets(
      'organization actions respect server permissions for viewer $id and omit private contact name',
      (tester) async {
        final service = OrganizationFixtureService()..viewerId = id;
        await tester.pumpWidget(
          organizationTestApp(
            OrganizationDetailScreen(
              organizationId: 10,
              organizationService: service,
              projectService: OrganizationFixtureProjects(),
              userIdProvider: () async => id,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('PRIVATE CONTACT'), findsNothing);
        expect(find.text('3'), findsOneWidget);
        final l = AppLocalizations.of(
          tester.element(find.byType(OrganizationProfileContent)),
        )!;
        await tester.tap(find.byTooltip(l.optionsLabel));
        await tester.pumpAndSettle();
        expect(find.text(l.delete), id == 1 ? findsOneWidget : findsNothing);
        expect(
          find.text(l.editOrganizationTitle),
          id <= 2 ? findsOneWidget : findsNothing,
        );
        expect(find.text(l.leave), id == 1 ? findsNothing : findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
  test(
    'organization parser keeps real type IDs, embedded labels and safe image URLs',
    () {
      final org = Organization.fromJson({
        'id': 1,
        'principalName': 'Alpha',
        'logo': '/media/wide.png',
        'cover': '',
        'type': [
          1,
          {
            'id': 2,
            'type': {'default': 'Association'},
          },
        ],
      });
      expect(org.typeIds, [1, 2]);
      expect(org.typeNames, ['Association']);
      expect(org.logo, endsWith('/media/wide.png'));
      expect(org.cover, isNull);
      expect(Organization.imageUrl('file:///secret'), isNull);
    },
  );

  testWidgets(
    'directory combines search, type and actual membership; rows remain navigable',
    (tester) async {
      final service = OrganizationFixtureService();
      int? opened;
      await tester.pumpWidget(
        organizationTestApp(
          OrganizationsPage(
            organizationService: service,
            isSignedIn: () async => true,
            onOpen: (org) => opened = org.id,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BottomNavigationBar), findsNothing);
      expect(find.text('Organizaciones'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('organization-type-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Association').last);
      await tester.pumpAndSettle();
      expect(find.text('Alpha'), findsNothing);
      await tester.enterText(find.byType(TextField), 'Beta');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mis organizaciones (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(OrganizationDirectoryTile, 'Beta'));
      expect(opened, 2);
      await tester.enterText(find.byType(TextField), 'absent');
      await tester.pumpAndSettle();
      expect(
        find.text('No hay organizaciones con estos filtros.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'organization profile bounds logo away from a long title at scale $scale',
      (tester) async {
        tester.view.physicalSize = const Size(320, 680);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          organizationTestApp(
            Scaffold(
              body: OrganizationProfileContent(
                organization: Organization(
                  id: 1,
                  principalName: 'A long organization name with multiple lines',
                  description: '<p>Real description.</p>',
                ),
                projects: const [],
                types: 'Research',
                onBack: () {},
                onLink: (_) {},
              ),
            ),
            scale: scale,
          ),
        );
        await tester.pumpAndSettle();
        final logo = tester.getRect(
          find.byKey(const ValueKey('organization-logo')),
        );
        final title = tester.getRect(
          find.byKey(const ValueKey('organization-name')),
        );
        expect(logo.width, lessThanOrEqualTo(104));
        expect(title.top, greaterThanOrEqualTo(logo.bottom));
        final surface = tester.widget<Container>(
          find.byKey(const ValueKey('organization-editorial-surface')),
        );
        final radii =
            (surface.decoration as BoxDecoration).borderRadius! as BorderRadius;
        expect(radii.bottomLeft, Radius.zero);
        expect(radii.bottomRight, Radius.zero);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets(
    'create validates real required fields and preserves answers after server rejection without writing private contact name',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      final service = OrganizationFixtureService();
      await tester.pumpWidget(
        organizationTestApp(
          CreateOrganizationScreen(organizationService: service),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Crear organización'));
      await tester.pumpAndSettle();
      expect(service.creates, 0);
      expect(
        find.text('Por favor ingresa el nombre de la organización'),
        findsOneWidget,
      );
      final name = find.byType(TextFormField).first;
      await tester.enterText(name, 'Unchanged answer');
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(
        tester
            .getRect(find.widgetWithText(FilledButton, 'Crear organización'))
            .bottom,
        lessThanOrEqualTo(544),
      );
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      final editor = find.byType(HtmlRichEditor);
      await tester.ensureVisible(editor);
      await tester.pumpAndSettle();
      tester
          .widget<QuillEditor>(find.byType(QuillEditor))
          .controller
          .replaceText(
            0,
            0,
            'Meaningful description',
            const TextSelection.collapsed(offset: 22),
          );
      await tester.pumpAndSettle();
      final typeButton = find.widgetWithText(
        OutlinedButton,
        'Tipo de organización',
      );
      await tester.ensureVisible(typeButton);
      await tester.tap(typeButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Research'));
      await tester.tap(find.text('Aceptar'));
      await tester.pumpAndSettle();
      expect(
        tester
            .state<FormState>(find.byType(Form))
            .validateGranularly()
            .map((state) => state.errorText),
        isEmpty,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Crear organización'));
      await tester.pumpAndSettle();
      expect(service.creates, 1);
      expect(service.submittedName, 'Unchanged answer');
      expect(service.submittedDescription, contains('Meaningful description'));
      expect(service.submittedContactName, isNull);
      expect(
        find.descendant(
          of: find.byType(TextFormField).first,
          matching: find.text('Server rejected name'),
        ),
        findsOneWidget,
      );
      expect(find.text('Unchanged answer'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}

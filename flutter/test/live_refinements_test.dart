import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/models/home_projects.dart';
import 'package:geonity/models/project.dart';
import 'package:geonity/models/explore_projects.dart';
import 'package:geonity/screens/organization_detail_screen.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/widgets/brand_wash.dart';
import 'package:geonity/widgets/home_projects.dart';
import 'package:geonity/widgets/explore_project_card.dart';
import 'package:geonity/widgets/mobile_navigation.dart';
import 'package:geonity/widgets/topic_action.dart';
import 'package:geonity/widgets/project_detail_content.dart';
import 'organization_final_ux_test.dart' as org;

Widget shell(Widget child, {bool dark = false, double scale = 1}) {
  final base = dark ? AppTheme.dark : AppTheme.light;
  final realFonts = Platform.environment['GEONITY_REFINEMENT_FONTS'] == '1';
  return MaterialApp(
    theme: realFonts
        ? base.copyWith(
            textTheme: base.textTheme.apply(fontFamily: 'Roboto'),
            primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Roboto'),
          )
        : base,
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
}

class NamedMembers extends org.OrganizationFixtureService {
  @override
  Future<Map<String, dynamic>?> getOrganizationDetail(int id) async => {
    ...?await super.getOrganizationDetail(id),
    'members': [
      {
        'id': 11,
        'name': 'Synthetic member',
        'email': 'private@example.invalid',
      },
      {'id': 12},
    ],
  };
}

Future<void> capture(WidgetTester tester, GlobalKey key, String name) async {
  final dir = Platform.environment['GEONITY_REFINEMENT_CAPTURES'];
  if (dir == null) return;
  await tester.runAsync(() async {
    await Directory(dir).create(recursive: true);
    final image =
        await (key.currentContext!.findRenderObject() as RenderRepaintBoundary)
            .toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('$dir/$name.png').writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  for (final dark in [false, true]) {
    final scale = dark ? 2.0 : 1.0;
    testWidgets(
      'Home keeps embedded topic IDs and an independent overflow pill, dark=$dark',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final catalog = HomeCatalog.fromJson([
          {
            'id': 1,
            'name': 'Synthetic project',
            'topic': [
              {'id': 4, 'topic': 'Synthetic first topic'},
              {'id': 7, 'topic': 'Synthetic second topic'},
              {'id': 9, 'topic': 'Synthetic third topic'},
            ],
          },
        ]);
        expect(catalog.projects.single.topics, [4, 7, 9]);
        var opens = 0;
        final boundary = GlobalKey();
        await tester.pumpWidget(
          shell(
            RepaintBoundary(
              key: boundary,
              child: HomeDiscoveryItem(
                project: catalog.projects.single,
                category: 'Synthetic first topic',
                topics: catalog.topicLabels,
                onOpen: () => opens++,
              ),
            ),
            dark: dark,
            scale: scale,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TopicPill), findsNWidgets(2));
        expect(find.text('+2'), findsOneWidget);
        final pills = find.byType(TopicPill);
        expect(
          tester.getRect(pills.first).overlaps(tester.getRect(pills.last)),
          isFalse,
        );
        await capture(tester, boundary, 'home-topics-$dark');
        await tester.tap(find.text('+2'));
        await tester.pumpAndSettle();
        expect(find.text('Synthetic second topic'), findsOneWidget);
        expect(find.text('Synthetic third topic'), findsOneWidget);
        expect(opens, 0);
        expect(tester.takeException(), isNull);
      },
    );

    for (final visual in [false, true]) {
      testWidgets(
        'Explore paints separate topic/overflow surfaces, visual=$visual dark=$dark',
        (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final boundary = GlobalKey();
          await tester.pumpWidget(
            shell(
              SingleChildScrollView(
                child: RepaintBoundary(
                  key: boundary,
                  child: ExploreProjectCard(
                    entry: ExploreProject(
                      project: Project(
                        id: 1,
                        name: 'Synthetic project',
                        topics: [4, 7, 9, 12],
                      ),
                    ),
                    category: 'Synthetic first topic',
                    topics: const {
                      4: 'Synthetic first topic',
                      7: 'Second',
                      9: 'Third',
                      12: 'Fourth',
                    },
                    visual: visual,
                    onOpen: () {},
                    onFavorite: () {},
                  ),
                ),
              ),
              dark: dark,
              scale: scale,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(TopicPill), findsNWidgets(2));
          expect(find.text('+3'), findsOneWidget);
          final pills = find.byType(TopicPill);
          expect(
            tester.getRect(pills.first).overlaps(tester.getRect(pills.last)),
            isFalse,
          );
          await capture(tester, boundary, 'explore-$visual-$dark');
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('personal-space wash starts at its header, dark=$dark', (
      tester,
    ) async {
      final boundary = GlobalKey();
      await tester.pumpWidget(
        shell(
          Column(
            children: [
              RepaintBoundary(
                key: boundary,
                child: PersonalSpaceHeader(onChanged: (_) {}),
              ),
              const Expanded(
                child: Center(child: Text('Synthetic personal-space content')),
              ),
            ],
          ),
          dark: dark,
          scale: scale,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(BrandWash)).dy,
        tester.getTopLeft(find.byType(PersonalSpaceHeader)).dy,
      );
      await capture(tester, boundary, 'space-header-$dark');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'three complete HTML lines have no false expansion; four lines still expand',
    (tester) async {
      await tester.pumpWidget(
        shell(
          const SingleChildScrollView(
            child: ProjectDescription(
              html: '<p>First line<br>Second line<br>Third line</p>',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ver más'), findsNothing);
      await tester.pumpWidget(
        shell(
          const SingleChildScrollView(
            child: ProjectDescription(
              html:
                  '<p>First line<br>Second line<br>Third line<br>Fourth line</p>',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ver más'), findsOneWidget);
      final before = tester.getSize(find.byType(ProjectDescription)).height;
      await tester.tap(find.text('Ver más'));
      await tester.pumpAndSettle();
      expect(find.text('Ver menos'), findsOneWidget);
      expect(
        tester.getSize(find.byType(ProjectDescription)).height,
        greaterThan(before),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'member count opens existing public names without contact emails',
    (tester) async {
      final boundary = GlobalKey();
      await tester.pumpWidget(
        shell(
          RepaintBoundary(
            key: boundary,
            child: OrganizationDetailScreen(
              organizationId: 1,
              organizationService: NamedMembers(),
              projectService: org.OrganizationFixtureProjects(),
              userIdProvider: () async => null,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final members = find.byKey(const ValueKey('organization-members-open'));
      await tester.ensureVisible(members);
      await tester.tap(members);
      await tester.pumpAndSettle();
      expect(find.text('Synthetic member'), findsOneWidget);
      expect(find.text('#12'), findsOneWidget);
      expect(find.text('private@example.invalid'), findsNothing);
      expect(find.text('PRIVATE CONTACT'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

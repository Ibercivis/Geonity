import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/models/category.dart';
import 'package:geonity/models/explore_projects.dart';
import 'package:geonity/models/home_projects.dart';
import 'package:geonity/models/observation.dart';
import 'package:geonity/models/project.dart';
import 'package:geonity/models/map_observation_data.dart';
import 'package:geonity/screens/edit_profile_screen.dart';
import 'package:geonity/screens/topic_explore_screen.dart';
import 'package:geonity/screens/explore_projects_screen.dart';
import 'package:geonity/services/auth_service.dart';
import 'package:geonity/services/project_map_preferences.dart';
import 'package:geonity/theme/map_point_style.dart';
import 'package:geonity/widgets/brand_wash.dart';
import 'package:geonity/widgets/home_projects.dart';
import 'package:geonity/widgets/own_profile_content.dart';
import 'package:geonity/widgets/topic_action.dart';
import 'explore_projects_test.dart' as fixture;

class ProfileStub implements AuthService {
  int calls = 0;
  final Map<String, Object?> saved = {};
  Completer<bool> result = Completer<bool>();
  @override
  Future<bool> updateProfile({
    required String firstName,
    required String lastName,
    String biography = '',
    bool visibility = true,
    String? countryCode,
    File? cover,
  }) {
    calls++;
    saved.addAll({
      'first_name': firstName,
      'last_name': lastName,
      'biography': biography,
      'country': countryCode,
      'cover': cover,
      'visibility': visibility,
    });
    return result.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('Unexpected auth operation');
}

Observation point(int id, {bool? mine, bool anonymous = false}) => Observation(
  id: id,
  latitude: 40.123456789,
  longitude: -3.987654321,
  createdAt: DateTime.utc(2026),
  fieldFormId: 120,
  isMine: mine,
  isAnonymous: anonymous,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets(
    'short header decoration ends its fade inside the scrolling header',
    (tester) async {
      await tester.pumpWidget(
        fixture.app(
          ListView(
            children: const [
              BrandWash(child: SizedBox(height: 140)),
              SizedBox(height: 900),
            ],
          ),
        ),
      );
      final decoration = find.descendant(
        of: find.byType(BrandWash),
        matching: find.byType(DecoratedBox),
      );
      final box = tester.renderObject<RenderDecoratedBox>(decoration.first);
      expect(box.size.height, 140);
      expect(tester.getSize(find.byType(BrandWash)).height, 140);
      expect(tester.takeException(), isNull);
    },
  );
  test(
    'basemap preference preserves legacy choices and project scope; light defaults without writing',
    () async {
      SharedPreferences.setMockInitialValues({
        'project_map_satellite_10': true,
        'project_map_satellite_20': false,
      });
      expect(await ProjectMapPreferences.basemap(10), ProjectBasemap.satellite);
      expect(await ProjectMapPreferences.basemap(20), ProjectBasemap.streets);
      expect(await ProjectMapPreferences.basemap(30), ProjectBasemap.light);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('project_map_style_30'), false);
      await ProjectMapPreferences.setBasemap(10, ProjectBasemap.light);
      expect(await ProjectMapPreferences.basemap(10), ProjectBasemap.light);
      expect(await ProjectMapPreferences.satellite(10), false);
      expect(await ProjectMapPreferences.basemap(20), ProjectBasemap.streets);
      await ProjectMapPreferences.setSatellite(10, true);
      expect(await ProjectMapPreferences.basemap(10), ProjectBasemap.satellite);
      await ProjectMapPreferences.setSatellite(10, false);
      expect(await ProjectMapPreferences.basemap(10), ProjectBasemap.streets);
    },
  );
  test(
    'ownership respects unknown, explicit false and anonymous points without guessing an author',
    () async {
      final data = MapObservationData(
        [
          point(1, mine: true),
          point(2),
          point(3, mine: false),
          point(4, mine: true, anonymous: true),
          point(5),
        ],
        knownOwnIds: {2, 3, 4},
      );
      final features = jsonDecode(await data.encoded())['features'] as List;
      expect(features.map((f) => f['properties']['isMine']), [
        true,
        true,
        false,
        false,
        false,
      ]);
      expect(features.first['geometry']['coordinates'], [
        -3.987654321,
        40.123456789,
      ]);
      expect(data.byId.keys, [1, 2, 3, 4, 5]);
    },
  );
  test('packed ownership keeps signed 64-bit IDs and exact coordinates', () {
    final bytes = ByteData(48)
      ..setInt64(0, 9007199254740993, Endian.little)
      ..setFloat64(8, -3.987654321, Endian.little)
      ..setFloat64(16, 40.123456789, Endian.little)
      ..setInt64(24, 2, Endian.little)
      ..setFloat64(32, 0, Endian.little)
      ..setFloat64(40, 0, Endian.little);
    final decoded = jsonDecode(
      encodeOwnedPackedObservationPoints((
        TransferableTypedData.fromList([bytes.buffer.asUint8List()]),
        {9007199254740993},
      )),
    );
    expect(decoded['features'][0]['properties'], {
      'id': 9007199254740993,
      'isMine': true,
    });
    expect(decoded['features'][1]['properties'], {'id': 2, 'isMine': false});
  });
  test(
    'native layers separate general, known ownership, mixed clusters and selection',
    () {
      final layers = MapPointStyle.layers(42);
      expect(layers.map((l) => l.id), MapPointStyle.layerIds);
      final cluster = layers.whereType<CircleLayer>().firstWhere(
        (l) => l.id == 'clusters',
      );
      expect(cluster.circleColor, 0xFF2463EB);
      final own = layers.whereType<CircleLayer>().firstWhere(
        (l) => l.id == 'own-cluster-ring',
      );
      expect(own.circleStrokeColor, 0xFFF26B5B);
      expect(jsonEncode(own.filter), contains('own_count'));
      expect(MapPointStyle.ownership['own_count'], [
        '+',
        [
          'case',
          [
            '==',
            ['get', 'isMine'],
            true,
          ],
          1,
          0,
        ],
      ]);
      expect(
        jsonEncode(
          layers
              .whereType<CircleLayer>()
              .firstWhere((l) => l.id == 'own-point-ring')
              .filter,
        ),
        contains('42'),
      );
      expect(layers.whereType<SymbolLayer>().single.textColor, 0xFFFFFFFF);
    },
  );
  for (final dark in [false, true]) {
    testWidgets('header wash belongs to native scrolling content, dark=$dark', (
      tester,
    ) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        fixture.app(
          HomeProjectsView(
            selection: HomeProjectSelection(
              continuing: [
                HomeParticipation(project: fixtureProject, observationCount: 2),
              ],
              discover: List.filled(10, fixtureProject),
            ),
            scrollController: scroll,
            categories: const {},
            onOpen: (_) {},
            onAddObservation: (_) {},
            onExplore: () {},
            onAllContinuing: () {},
            onRetry: () {},
          ),
          dark: dark,
        ),
      );
      final wash = find.byType(BrandWash).first;
      final before = tester.getTopLeft(wash).dy;
      scroll.jumpTo(450);
      await tester.pump();
      expect(tester.getTopLeft(wash).dy, closeTo(before - 450, .1));
      expect(tester.takeException(), isNull);
    });
    testWidgets(
      'nullable profile editing preserves attributes and uses the theme action, dark=$dark',
      (tester) async {
        final auth = ProfileStub();
        await tester.pumpWidget(
          fixture.app(
            EditProfileScreen(
              authService: auth,
              profileData: const {
                'username': 'not-a-first-name',
                'biography': 'null',
                'country': 'null',
              },
            ),
            dark: dark,
            scale: 1.5,
          ),
        );
        final fields = tester
            .widgetList<TextFormField>(find.byType(TextFormField))
            .toList();
        expect(fields.map((f) => f.controller!.text), ['', '', '']);
        final l = AppLocalizations.of(
          tester.element(find.byType(EditProfileScreen)),
        )!;
        expect(find.text(l.profileCountrySelect), findsOneWidget);
        await tester.enterText(find.byType(TextFormField).at(0), 'Synthetic');
        await tester.enterText(find.byType(TextFormField).at(1), 'Profile');
        final save = find.widgetWithText(ElevatedButton, l.profileSaveChanges);
        await tester.ensureVisible(save);
        await tester.tap(save);
        await tester.tap(save);
        await tester.pump();
        expect(auth.calls, 1);
        expect(auth.saved['biography'], '');
        expect(auth.saved['country'], isNull);
        expect(auth.saved['cover'], isNull);
        auth.result.complete(false);
        await tester.pumpAndSettle();
        expect(find.text(l.profileUpdateError), findsOneWidget);
        expect(fields[0].controller!.text, 'Synthetic');
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'topic navigation uses its ID, defaults, cached catalog and back without opening the card',
    (tester) async {
      final data = ExploreTopicContext(
        catalog: ExploreCatalog.fromJson([
          fixture.row(1),
          fixture.row(2, topic: 2),
        ]),
        categories: [
          Category.fromJson({'id': 1, 'topic': 'Education'}),
          Category.fromJson({'id': 2, 'topic': 'Biodiversity'}),
        ],
      );
      var parent = 0;
      await tester.pumpWidget(
        fixture.app(
          Provider<ExploreTopicContext?>.value(
            value: data,
            child: InkWell(
              onTap: () => parent++,
              child: const TopicAction(
                id: 2,
                label: 'Biodiversity',
                child: Text('Topic link'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Topic link'));
      await tester.pumpAndSettle();
      expect(parent, 0);
      expect(find.byType(ExploreProjectsPanel), findsOneWidget);
      expect(find.widgetWithText(InputChip, 'Biodiversity'), findsOneWidget);
      expect(find.text('Proyecto 1'), findsNothing);
      expect(find.text('Proyecto 2'), findsWidgets);
      await tester.tap(
        find
            .descendant(
              of: find.byType(InputChip).first,
              matching: find.byType(Icon),
            )
            .last,
      );
      await tester.pumpAndSettle();
      expect(find.byType(InputChip), findsNothing);
      expect(find.text('Proyecto 1'), findsWidgets);
      await tester.tap(find.byType(BackButton).first);
      await tester.pumpAndSettle();
      expect(find.text('Topic link'), findsOneWidget);
    },
  );
  testWidgets(
    'profile without cover removes the empty banner, stored cover remains',
    (tester) async {
      Widget profile(Map<String, dynamic> data) => OwnProfileContent(
        data: data,
        onBack: () {},
        onEdit: () {},
        onSettings: () {},
        onSpace: () {},
        onCommunity: () {},
      );
      await tester.pumpWidget(
        fixture.app(profile(const {'username': 'synthetic', 'cover': null})),
      );
      final short = tester.getTopLeft(find.text('synthetic')).dy;
      await tester.pumpWidget(
        fixture.app(
          profile(const {
            'username': 'synthetic',
            'cover': '/synthetic-cover.png',
          }),
        ),
      );
      await tester.pump();
      expect(tester.getTopLeft(find.text('synthetic')).dy, greaterThan(short));
      expect(find.byType(CircleAvatar), findsOneWidget);
    },
  );
  testWidgets(
    'profile validates, cancels without saving, and reports confirmed save success',
    (tester) async {
      final auth = ProfileStub();
      bool? returned;
      await tester.pumpWidget(
        fixture.app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                returned = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditProfileScreen(
                      authService: auth,
                      profileData: const {'username': 'synthetic'},
                    ),
                  ),
                );
              },
              child: const Text('Open editor'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open editor'));
      await tester.pumpAndSettle();
      var l = AppLocalizations.of(
        tester.element(find.byType(EditProfileScreen)),
      )!;
      var save = find.widgetWithText(ElevatedButton, l.profileSaveChanges);
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(auth.calls, 0);
      expect(find.text(l.profileFirstNameRequired), findsOneWidget);
      await tester.tap(
        find
            .byTooltip(
              MaterialLocalizations.of(
                tester.element(find.byType(EditProfileScreen)),
              ).backButtonTooltip,
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(auth.calls, 0);
      expect(returned, isNull);
      await tester.tap(find.text('Open editor'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'Synthetic');
      await tester.enterText(find.byType(TextFormField).at(1), 'Profile');
      l = AppLocalizations.of(tester.element(find.byType(EditProfileScreen)))!;
      save = find.widgetWithText(ElevatedButton, l.profileSaveChanges);
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pump();
      auth.result.complete(true);
      await tester.pumpAndSettle();
      expect(auth.calls, 1);
      expect(returned, true);
      expect(find.text('Open editor'), findsOneWidget);
    },
  );
}

final Project fixtureProject = ExploreCatalog.fromJson([
  fixture.row(30),
]).projects.first.project;

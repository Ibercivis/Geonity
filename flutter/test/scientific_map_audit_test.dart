// Audit tests only: synthetic values and in-memory preferences; no app launch.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/models/map_observation_data.dart';
import 'package:geonity/models/observation.dart';
import 'package:geonity/models/project.dart';
import 'package:geonity/models/project_editor.dart';
import 'package:geonity/screens/project_workspace_screen.dart';
import 'package:geonity/services/project_editor_controller.dart';
import 'package:geonity/services/project_editor_service.dart';
import 'package:geonity/services/project_map_preferences.dart';
import 'package:geonity/theme/app_icons.dart';
import 'package:geonity/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'observation model retains scientific zero, null, booleans and public team result',
    () {
      final o = Observation.fromJson({
        'id': 990001,
        'field_form': 990160,
        'geoposition': 'POINT (-2.7 41)',
        'is_mine': true,
        'data': [
          {'key': '990101', 'value': 0},
          {'key': '990102', 'value': null},
          {'key': '990104', 'value': false},
        ],
        'admin_values': [
          {'key': 'lab_result', 'label': 'Synthetic lab result', 'value': 0},
        ],
      });
      expect(o.data!['990101'], 0);
      expect(o.data!['990102'], isNull);
      expect(o.data!['990104'], false);
      expect(o.adminValues!.single['value'], 0);
      expect(o.isMine, true);
    },
  );

  test(
    'native point encoding contains identities and ownership, not scientific styles or values',
    () {
      final o = Observation(
        id: 990001,
        latitude: 41,
        longitude: -2.7,
        createdAt: DateTime.utc(2026, 12, 1),
        fieldFormId: 990160,
        data: {'990101': 0},
        adminValues: [
          {'key': 'lab_result', 'value': 12},
        ],
        isMine: true,
      );
      final json = jsonDecode(encodeObservationPoints([o])) as Map;
      final properties = json['features'][0]['properties'] as Map;
      expect(properties, {'id': 990001, 'isMine': true});
      expect(properties.containsKey('scienceColor'), false);
      expect(jsonEncode(json).contains('lab_result'), false);
      expect(MapObservationData([o]).byId[990001]!.data!['990101'], 0);
    },
  );

  test(
    'H3 parser passes only polygon and count; extra synthetic scientific values are discarded',
    () {
      final data = parseHexMapData(
        jsonEncode({
          'features': [
            {
              'geometry': {
                'type': 'Point',
                'coordinates': [-2.2, 41],
              },
              'properties': {
                'count': 8,
                'hex_polygon': [
                  [-2.3, 41],
                  [-2.2, 41.2],
                  [-2.1, 41],
                  [-2.3, 41],
                ],
                'nitrate': 0,
                'admin_values': {'secret': 3},
              },
            },
          ],
        }),
      );
      expect(data.total, 8);
      expect(data.polygons.contains('nitrate'), false);
      expect(data.polygons.contains('admin_values'), false);
    },
  );

  test(
    'basemap is a device preference, independent of server science configuration',
    () async {
      final p = Project.fromJson({
        'id': 990013,
        'name': 'Synthetic',
        'map_config': {
          'initialBasemap': 'satellite',
          'science': {'fieldId': '990101'},
        },
      });
      expect(p.id, 990013);
      expect(await ProjectMapPreferences.basemap(p.id), ProjectBasemap.light);
      await ProjectMapPreferences.setBasemap(p.id, ProjectBasemap.satellite);
      expect(
        await ProjectMapPreferences.basemap(p.id),
        ProjectBasemap.satellite,
      );
      expect(await ProjectMapPreferences.basemap(990014), ProjectBasemap.light);
    },
  );

  testWidgets(
    'actual Flutter map settings show only base preference, not variable/legend authoring',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final requests = <String>[];
      final client = MockClient((request) async {
        requests.add(request.method);
        return http.Response('{}', 403);
      });
      final service = ProjectEditorService(
        client: client,
        headers: () async => {},
      );
      final controller = ProjectEditorController(
        document: ProjectEditorDocument(
          localId: 'synthetic_map_audit',
          serverId: 990013,
          data: {'name': 'Synthetic', 'draft': true, 'is_creator': true},
        ),
        store: ProjectDraftStore(990701),
        service: service,
      );
      addTearDown(controller.dispose);
      addTearDown(client.close);
      final fontPath = const String.fromEnvironment('REVIEW_FONT');
      if (fontPath.isNotEmpty) {
        await tester.runAsync(() async {
          final bytes = await File(fontPath).readAsBytes();
          final loader = FontLoader('Roboto')
            ..addFont(Future.value(ByteData.sublistView(bytes)));
          await loader.load();
          final material = FontLoader('MaterialIcons')
            ..addFont(
              File(
                fontPath.replaceFirst(
                  'Roboto-Regular.ttf',
                  'materialicons-regular.otf',
                ),
              ).readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
            );
          await material.load();
          final icon =
              FontLoader(
                'packages/${AppIcons.map.fontPackage}/${AppIcons.map.fontFamily}',
              )..addFont(
                rootBundle.load(
                  'packages/phosphor_icons/lib/fonts/Phosphor.ttf',
                ),
              );
          await icon.load();
        });
      }
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light.copyWith(
            textTheme: AppTheme.light.textTheme.apply(fontFamily: 'Roboto'),
          ),
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RepaintBoundary(
            key: key,
            child: ProjectMapSettingsScreen(controller: controller),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SegmentedButton<bool>), findsOneWidget);
      expect(find.byType(DropdownButton<String>), findsNothing);
      expect(requests, isEmpty);
      final output = const String.fromEnvironment('SCIENTIFIC_AUDIT_CAPTURE');
      if (output.isNotEmpty) {
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(output).writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/models/observation_page.dart';
import 'package:geonity/models/project.dart';
import 'package:geonity/services/observation_service.dart';
import 'package:geonity/services/personal_activity_service.dart';
import 'package:geonity/services/project_service.dart';
import 'package:geonity/screens/personal_activity_screen.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/theme/app_theme.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geonity/theme/app_icons.dart';
import 'package:geonity/widgets/personal_project_row.dart';

class FakeProjects extends ProjectService {
  int participatingCalls = 0;
  int likedCalls = 0;
  @override
  Future<List<Project>> getMyParticipatingProjects({
    bool throwOnError = false,
  }) async {
    participatingCalls++;
    return [
      ...List.generate(
        5,
        (i) => Project(
          id: i + 1,
          name: 'Participado ${i + 1}',
          isFinished: i == 0,
        ),
      ),
      Project(
        id: 77,
        name: 'Miembro sin observaciones',
        hasObservations: true,
        contributions: 500,
      ),
    ];
  }

  @override
  Future<List<Project>> getMyLikedProjects({bool throwOnError = false}) async {
    likedCalls++;
    return [Project(id: 99, name: 'Favorito independiente')];
  }
}

class FakeObservations extends ObservationService {
  int calls = 0;
  bool fail = false;
  final List<Map<String, dynamic>>? records;
  FakeObservations({this.records});
  @override
  Future<ObservationPage> getMyObservationPage({String? nextUrl}) async {
    calls++;
    if (fail) throw StateError('offline');
    final all =
        records ??
        List.generate(
          42,
          (index) => <String, dynamic>{
            'id': index + 1,
            'project_id': index % 5 + 1,
            'project_name': {'default': 'Participado ${index % 5 + 1}'},
            'timestamp': '2026-11-01T12:00:00Z',
          },
        );
    return ObservationPage(
      items: nextUrl == null
          ? all.take(10).toList()
          : [all.first, ...all.skip(10)],
      count: all.length,
      next: nextUrl == null && all.length > 10 ? '?page=2' : null,
    );
  }
}

Widget activityApp(Widget home, {double scale = 1}) => MaterialApp(
  theme: AppTheme.light,
  locale: const Locale('es'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: Scaffold(body: home),
);

void main() {
  test(
    'participation requires personal observations and includes owned and finished projects',
    () async {
      final activity = PersonalActivityService(
        projects: FakeProjects(),
        observations: FakeObservations(
          records: [
            {
              'id': 1,
              'project_id': 10,
              'project_name': {'default': 'Proyecto propio'},
            },
            {'id': 2, 'project_id': 1, 'project_name': 'Finalizado'},
          ],
        ),
        knownProjects: () => [
          Project(
            id: 10,
            name: 'Proyecto propio',
            isCreator: true,
            isAdmin: true,
          ),
        ],
      );
      addTearDown(activity.dispose);
      await activity.ensureLoaded();
      expect(activity.participating.map((p) => p.id), [10, 1]);
      expect(activity.participating.last.isFinished, isTrue);
      expect(
        activity.participating.any((p) => p.id == 77 || p.id == 99),
        isFalse,
      );
      expect(activity.missingProjectMetadata, isEmpty);
      expect(activity.observationCount, 2);
    },
  );

  testWidgets(
    'actual project_name and date identify observations; unknown project metrics are hidden',
    (tester) async {
      final activity = PersonalActivityService(
        projects: FakeProjects(),
        observations: FakeObservations(
          records: [
            {
              'id': 1,
              'project_id': 800,
              'project_name': {'default': 'Proyecto con contexto'},
              'created_at': '2026-11-03T10:00:00Z',
            },
          ],
        ),
      );
      addTearDown(activity.dispose);
      await activity.ensureLoaded();
      expect(activity.participating.single.name, 'Proyecto con contexto');
      expect(activity.missingProjectMetadata, {800});
      await tester.pumpWidget(
        activityApp(
          PersonalActivityPanel(activity: activity, onExplore: () {}),
        ),
      );
      await tester.pumpAndSettle();
      final row = find.byKey(const ValueKey('personal-project-800'));
      expect(
        find.descendant(of: row, matching: find.byIcon(AppIcons.observations)),
        findsNothing,
      );
      await tester.scrollUntilVisible(
        find.byType(PersonalObservationTile),
        200,
      );
      await tester.pumpAndSettle();
      final title = find.descendant(
        of: find.byType(PersonalObservationTile),
        matching: find.text('Proyecto con contexto'),
      );
      expect(title, findsOneWidget);
      expect(find.text('Observación'), findsNothing);
      expect(find.text('Fecha no disponible'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'personal project lists follow API pages and deduplicate project ids',
    () async {
      SharedPreferences.setMockInitialValues({'auth_key': 'test-only'});
      var calls = 0;
      final client = MockClient((request) async {
        calls++;
        expect(request.headers['authorization'], isNotNull);
        return http.Response(
          jsonEncode({
            'count': 2,
            'results': request.url.query.isEmpty
                ? [
                    {'id': 1, 'name': 'Primero'},
                  ]
                : [
                    {'id': 1, 'name': 'Primero'},
                    {'id': 2, 'name': 'Segundo'},
                  ],
            'next': request.url.query.isEmpty ? '?page=2' : null,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      addTearDown(client.close);
      final projects = await ProjectService(
        client: client,
      ).getMyParticipatingProjects(throwOnError: true);
      expect(projects.map((p) => p.id), [1, 2]);
      expect(calls, 2);
    },
  );

  test(
    'personal project pagination rejects a foreign next link before sending headers',
    () async {
      SharedPreferences.setMockInitialValues({'auth_key': 'test-only'});
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response(
          jsonEncode({'results': [], 'next': 'https://example.com/steal'}),
          200,
        );
      });
      addTearDown(client.close);
      await expectLater(
        ProjectService(client: client).getMyLikedProjects(throwOnError: true),
        throwsFormatException,
      );
      expect(calls, 1);
    },
  );
  test('page count comes from the API, not the length of its first page', () {
    final page = ObservationPage.fromJson({
      'count': 42,
      'results': [
        {'id': 1},
      ],
      'next': '?page=2',
    });
    expect(page.count, 42);
    expect(page.items.length, 1);
    expect(page.next, '?page=2');
    expect(
      ObservationPage.fromJson([
        {'id': 1},
      ]).count,
      1,
    );
    expect(
      () => ObservationPage.fromJson({'detail': 'error'}),
      throwsFormatException,
    );
  });

  test('pagination never sends credentials to another origin', () async {
    await expectLater(
      ObservationService().getMyObservationPage(
        nextUrl: 'https://example.com/observation/mine/',
      ),
      throwsFormatException,
    );
  });

  test(
    'initial loads are deduplicated; favorites and participation remain separate',
    () async {
      final projects = FakeProjects();
      final observations = FakeObservations();
      final activity = PersonalActivityService(
        projects: projects,
        observations: observations,
      );
      addTearDown(activity.dispose);
      await Future.wait([activity.ensureLoaded(), activity.ensureLoaded()]);
      await activity.ensureLoaded();
      expect(projects.participatingCalls, 1);
      expect(projects.likedCalls, 1);
      expect(observations.calls, 2);
      expect(activity.participating.map((p) => p.id), isNot(contains(77)));
      expect(activity.participating.map((p) => p.id), isNot(contains(99)));
      expect(activity.liked.single.id, 99);
      expect(activity.observationCount, 42);
      await activity.loadMore();
      expect(
        activity.recent.map((row) => row['id']),
        List.generate(42, (i) => i + 1),
      );
      expect(activity.next, isNull);
    },
  );

  test(
    'a failed first load can be retried without showing fake zero totals',
    () async {
      final observations = FakeObservations()..fail = true;
      final activity = PersonalActivityService(
        projects: FakeProjects(),
        observations: observations,
      );
      addTearDown(activity.dispose);
      await activity.ensureLoaded();
      expect(activity.hasError, isTrue);
      expect(activity.loaded, isFalse);
      observations.fail = false;
      await activity.ensureLoaded();
      expect(activity.hasError, isFalse);
      expect(activity.observationCount, 42);
    },
  );

  for (final scale in [1.0, 2.0]) {
    testWidgets('personal activity fits a small phone at text scale $scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final activity = PersonalActivityService(
        projects: FakeProjects(),
        observations: FakeObservations(),
      );
      addTearDown(activity.dispose);
      await activity.ensureLoaded();
      await tester.pumpWidget(
        activityApp(
          PersonalActivityPanel(activity: activity, onExplore: () {}),
          scale: scale,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('42'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(
        tester.getSize(
          find.byKey(const ValueKey('space-summary-observations')),
        ),
        tester.getSize(find.byKey(const ValueKey('space-summary-projects'))),
      );
      expect(find.byType(CircleAvatar), findsNothing);
      expect(tester.takeException(), isNull);
      // Open the full list from the project summary. No extra API call is needed.
      await tester.tap(find.text('5'));
      await tester.pumpAndSettle();
      expect(find.byType(PersonalProjectsScreen), findsOneWidget);
      expect(find.byType(PersonalProjectRow), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}

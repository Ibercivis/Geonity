import 'package:geonity/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/models/project.dart';
import 'package:geonity/screens/login_screen.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/widgets/discovery_project_card.dart';
import 'package:geonity/widgets/project_discovery_card.dart';

Widget harness(Widget child, {bool dark = false, double scale = 1}) =>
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
      home: child,
    );

void main() {
  testWidgets(
    'continuing hides only the photo favorite and retains like count',
    (tester) async {
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: SizedBox(
              width: 168,
              height: DiscoveryProjectCard.heightFor(168, 1),
              child: DiscoveryProjectCard(
                project: Project(id: 9, name: 'Proyecto', totalLikes: 27),
                categoryLabel: 'Biodiversidad',
                offlineBadge: false,
                showFavorite: false,
                onTap: () {},
                onMap: () {},
                onLike: () => fail('Photo favorite must be hidden'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('project-favorite-9')), findsNothing);
      expect(find.text('27'), findsOneWidget);
      expect(find.text('Biodiversidad'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final scale in [1.0, 2.0]) {
    testWidgets('discovery description and separate actions fit at scale $scale', (
      tester,
    ) async {
      var opened = 0;
      await tester.pumpWidget(
        harness(
          Scaffold(
            body: SizedBox(
              width: 240,
              height: ProjectDiscoveryCard.heightFor(240, scale),
              child: ProjectDiscoveryCard(
                project: Project(
                  id: 7,
                  contributions: 23,
                  totalLikes: 99,
                  name:
                      'Un proyecto de ciencia ciudadana para conocer y participar',
                  organization: 'Universidad de investigación ciudadana',
                  description:
                      '<p>Observa &amp; comparte.</p><p>Ayuda a conocer la biodiversidad.</p>',
                ),
                categoryLabel: 'Biodiversidad',
                onOpen: () => opened++,
              ),
            ),
          ),
          dark: scale == 2,
          scale: scale,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.text('Observa & comparte. Ayuda a conocer la biodiversidad.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('discover-observations-7')),
        findsOneWidget,
      );
      expect(find.text('23'), findsOneWidget);
      expect(find.text('99'), findsNothing);
      expect(find.byIcon(AppIcons.favorite), findsNothing);
      await tester.tap(find.byType(TextButton));
      expect(opened, 1);
    });
  }

  test(
    'liking a private draft preserves permissions and offline form data',
    () {
      final project = Project(
        id: 3,
        name: 'Proyecto',
        isPrivate: true,
        isMember: true,
        isDraft: true,
        isAdmin: true,
        isCreator: true,
        isFinished: true,
        fuzzy: true,
        fuzzyResolution: 7,
        fieldFormId: 42,
        countries: ['ES'],
        isGlobal: false,
        postObservationMessage: 'Gracias',
        showPostMessage: false,
        totalLikes: 4,
      );
      final liked = project.copyWith(isLiked: true, totalLikes: 5);
      expect(liked.isLiked, isTrue);
      expect(liked.totalLikes, 5);
      expect(
        liked.isPrivate &&
            liked.isMember &&
            liked.isDraft &&
            liked.isAdmin &&
            liked.isCreator &&
            liked.isFinished,
        isTrue,
      );
      expect(liked.fuzzy, isTrue);
      expect(liked.fuzzyResolution, 7);
      expect(liked.fieldFormId, 42);
      expect(liked.countries, ['ES']);
      expect(liked.isGlobal, isFalse);
      expect(liked.postObservationMessage, 'Gracias');
      expect(liked.showPostMessage, isFalse);
      expect(project.isLiked, isFalse);
    },
  );

  test(
    'project cards accept the observation count supplied by the React API',
    () {
      final project = Project.fromJson({
        'id': 1,
        'name': 'Proyecto',
        'observations_count': 12,
      });
      expect(project.contributions, 12);
    },
  );

  for (final dark in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('login fits a narrow phone, dark=$dark, text scale=$scale', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          harness(const LoginScreen(), dark: dark, scale: scale),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final submit = find.byType(FilledButton);
        await tester.ensureVisible(submit);
        await tester.tap(submit);
        await tester.pumpAndSettle();
        final context = tester.element(find.byType(LoginScreen));
        final strings = AppLocalizations.of(context)!;
        expect(find.text(strings.loginEmailRequired), findsOneWidget);
        expect(find.text(strings.loginPasswordRequired), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'draft card fits and keeps likes, map and edit actions separate at scale $scale',
      (tester) async {
        var opened = 0;
        var likes = 0;
        var maps = 0;
        var edits = 0;
        final width = scale == 1 ? 168.0 : 320.0;
        final height = DiscoveryProjectCard.heightFor(
          width,
          scale,
          editableDraft: true,
        );
        await tester.pumpWidget(
          harness(
            Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: width,
                  height: height,
                  child: DiscoveryProjectCard(
                    project: Project(
                      id: 1,
                      name: 'Proyecto de observación de biodiversidad',
                      organization: 'Universidad de investigación ciudadana',
                      isDraft: true,
                    ),
                    offlineBadge: true,
                    draftBadge: true,
                    onTap: () => opened++,
                    onLike: () => likes++,
                    onMap: () => maps++,
                    onContinueDraft: () => edits++,
                  ),
                ),
              ),
            ),
            scale: scale,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('project-favorite-1')));
        await tester.pumpAndSettle();
        expect(likes, 1);
        expect(opened, 0);
        await tester.tap(find.byType(OutlinedButton));
        expect(edits, 1);
        expect(opened, 0);
        await tester.tap(find.byType(TextButton));
        expect(maps, 1);
        expect(opened, 0);
        await tester.tap(find.text('Proyecto de observación de biodiversidad'));
        expect(opened, 1);
      },
    );
  }
}

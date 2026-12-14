import 'package:geonity/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/widgets/mobile_navigation.dart';

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'navigation keeps internal sections within their destination at scale $scale',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var destination = 0;
        var management = false;
        var organizations = false;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: StatefulBuilder(
              builder: (context, update) => Scaffold(
                body: Column(
                  children: [
                    if (destination == 2)
                      PersonalSpaceHeader(
                        management: management,
                        onChanged: (value) => update(() => management = value),
                      ),
                    if (destination == 1)
                      ExploreTypeSelector(
                        organizations: organizations,
                        onChanged: (value) =>
                            update(() => organizations = value),
                      ),
                  ],
                ),
                bottomNavigationBar: MobileNavigationBar(
                  selectedIndex: destination,
                  onSelected: (value) => update(() => destination = value),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byIcon(AppIcons.space), findsOneWidget);
        expect(find.byIcon(AppIcons.user), findsNothing);
        expect(
          tester
              .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
              .items
              .length,
          3,
        );
        await tester.tap(find.text('Mi espacio'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<PersonalSpaceTabs>(find.byType(PersonalSpaceTabs))
              .value,
          false,
        );
        await tester.tap(find.text('Gestión'));
        await tester.pumpAndSettle();
        expect(management, isTrue);
        expect(
          tester
              .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
              .currentIndex,
          2,
        );
        await tester.tap(find.text('Explorar'));
        await tester.pumpAndSettle();
        expect(organizations, isFalse);
        await tester.tap(find.text('Organizaciones'));
        await tester.pumpAndSettle();
        expect(organizations, isTrue);
        expect(
          tester
              .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
              .currentIndex,
          1,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}

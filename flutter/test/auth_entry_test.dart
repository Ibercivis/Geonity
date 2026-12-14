import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/main.dart';
import 'package:geonity/screens/home_screen.dart';
import 'package:geonity/screens/login_screen.dart';
import 'package:geonity/screens/onboarding_screen.dart';
import 'package:geonity/screens/register_screen.dart';
import 'package:geonity/services/project_links.dart';
import 'package:geonity/services/welcome_preferences.dart';
import 'package:geonity/widgets/brand_header.dart';
import 'package:geonity/widgets/welcome_flow.dart';

Widget app(Widget child) => MaterialApp(
  locale: const Locale('es'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  for (final started in [false, true]) {
    testWidgets(
      'anonymous entry skips welcome and never builds app content, interrupted=$started',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          if (started) WelcomePreferences.startedKey: true,
        });
        var contentBuilds = 0;
        await tester.pumpWidget(
          app(
            WelcomeFlow(
              child: AuthCheck(
                child: Builder(
                  builder: (_) {
                    contentBuilds++;
                    return const Text('Authenticated content');
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(LoginScreen), findsOneWidget);
        expect(find.byType(HomeScreen), findsNothing);
        expect(find.byType(OnboardingScreen), findsNothing);
        expect(contentBuilds, 0);
        final header = tester.widget<BrandHeader>(find.byType(BrandHeader));
        expect(header.actions, isEmpty);
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString(WelcomePreferences.resultKey), isNull);
        expect(
          prefs.getBool(WelcomePreferences.startedKey),
          started ? true : null,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('login still opens registration and Back returns to login', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(app(const AuthCheck()));
    await tester.pumpAndSettle();
    final strings = AppLocalizations.of(
      tester.element(find.byType(LoginScreen)),
    )!;
    final register = find.widgetWithText(TextButton, strings.loginRegister);
    await tester.ensureVisible(register);
    await tester.tap(register);
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a stored session keeps the authenticated destination', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'auth_key': 'synthetic-session'});
    await tester.pumpWidget(
      app(const AuthCheck(child: Text('Authenticated content'))),
    );
    await tester.pumpAndSettle();
    expect(find.text('Authenticated content'), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'anonymous project link is retained without mounting its detail',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      var detailBuilds = 0;
      await tester.pumpWidget(
        app(
          AuthCheck(
            projectId: 172,
            child: Builder(
              builder: (_) {
                detailBuilds++;
                return const Text('Project detail');
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(detailBuilds, 0);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(await ProjectLinks.takePending(), 172);
      expect(tester.takeException(), isNull);
    },
  );
}

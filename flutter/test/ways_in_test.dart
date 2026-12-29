// Which ways in the sign-in screen shows for each answer of the API, and the
// hidden gesture: pressing and holding the logo adds the Ibercivis button for
// the people who test it, while the other ways in are still open.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_appauth_platform_interface/flutter_appauth_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/screens/login_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'installed_version.dart';

const service = {'issuer': 'https://sign-in.geonity.test/realms/a', 'client_id': 'geonity-app'};

const loginScreen = MaterialApp(
  locale: Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: LoginScreen(),
);

final ibercivisButton = find.text('Sign in with your Ibercivis account');
final googleButton = find.text('Continuar con Google');
final signUp = find.text('Sign up');
final forgotPassword = find.text('Forgot your password?');
final password = find.widgetWithText(TextFormField, 'Password');
final testNote = find.textContaining('being tested');

http.Response options({required bool only, Object? appSignIn = service}) => http.Response(
      jsonEncode({'ibercivis_account_only': only, 'app_sign_in': appSignIn}),
      200,
    );

http.Response notFound() => http.Response('Not found', 404);

http.Response noNetwork() => throw http.ClientException('no route to host');

/// The system browser: records what it is asked to open, and is closed at once.
class ClosedBrowser extends FlutterAppAuthPlatform {
  final opened = <AuthorizationRequest>[];

  @override
  Future<AuthorizationResponse> authorize(AuthorizationRequest request) async {
    opened.add(request);
    throw FlutterAppAuthUserCancelledException(
      code: 'closed',
      platformErrorDetails: FlutterAppAuthPlatformErrorDetails(),
    );
  }
}

/// The system browser: stays open until the test closes it.
class OpenBrowser extends FlutterAppAuthPlatform {
  final _closed = Completer<AuthorizationResponse>();

  @override
  Future<AuthorizationResponse> authorize(AuthorizationRequest request) => _closed.future;

  void close() => _closed.completeError(FlutterAppAuthUserCancelledException(
        code: 'closed',
        platformErrorDetails: FlutterAppAuthPlatformErrorDetails(),
      ));
}

void main() {
  setUp(() {
    installAsInPubspec();
    SharedPreferences.setMockInitialValues({});
  });

  /// Opens the sign-in screen, then runs [then]. The API answers the question
  /// about the ways in with [answer], and any other request with a 400.
  Future<void> open(
    WidgetTester tester,
    http.Response Function() answer, {
    Future<void> Function()? then,
  }) =>
      http.runWithClient(() async {
        await tester.pumpWidget(loginScreen);
        await tester.pumpAndSettle();
        await then?.call();
      }, () => MockClient((request) async =>
          request.url.path == '/api/users/authentication/sign-in-options/'
              ? answer()
              : http.Response('{}', 400)));

  Future<void> press(WidgetTester tester, Finder button) async {
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Future<void> holdLogo(WidgetTester tester) async {
    await tester.longPress(find.byType(Image));
    await tester.pumpAndSettle();
  }

  void expectOwnWaysIn() {
    expect(password, findsOneWidget);
    expect(forgotPassword, findsOneWidget);
    expect(googleButton, findsOneWidget);
    expect(signUp, findsOneWidget);
  }

  void expectIbercivisAlone() {
    expect(ibercivisButton, findsOneWidget);
    expect(password, findsNothing);
    expect(forgotPassword, findsNothing);
    expect(googleButton, findsNothing);
    expect(signUp, findsNothing);
  }

  testWidgets('an Ibercivis account alone, when the API accepts no other', (tester) async {
    await open(tester, () => options(only: true));

    expectIbercivisAlone();
  });

  testWidgets("the app's own ways in alone, while the API accepts them", (tester) async {
    await open(tester, () => options(only: false));

    expectOwnWaysIn();
    expect(ibercivisButton, findsNothing);
  });

  final noUsableAnswer = {
    'an API without the route': notFound,
    'no network': noNetwork,
    'an API that names no service to open': () => options(only: true, appSignIn: null),
    'a service with no address': () => options(only: true, appSignIn: {'client_id': 'geonity'}),
    'a service over plain HTTP': () => options(
          only: true,
          appSignIn: {...service, 'issuer': 'http://sign-in.geonity.test/realms/a'},
        ),
  };
  for (final MapEntry(key: name, value: answer) in noUsableAnswer.entries) {
    testWidgets("the app's own ways in with $name", (tester) async {
      await open(tester, answer);

      expectOwnWaysIn();
      expect(ibercivisButton, findsNothing);
    });
  }

  testWidgets('the button opens the service the API names', (tester) async {
    final browser = ClosedBrowser();
    FlutterAppAuthPlatform.instance = browser;

    await open(tester, () => options(only: true), then: () => press(tester, ibercivisButton));

    final request = browser.opened.single;
    expect(
      (request.issuer, request.clientId, request.redirectUrl),
      (service['issuer'], service['client_id'], 'es.ibercivis.geonity:/oauth2redirect'),
    );
  });

  testWidgets('the button shows progress until the sign-in ends', (tester) async {
    final browser = OpenBrowser();
    FlutterAppAuthPlatform.instance = browser;

    await open(tester, () => options(only: true), then: () async {
      await tester.tap(ibercivisButton);
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(ibercivisButton, findsNothing);

      browser.close();
      await tester.pumpAndSettle();
    });

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(ibercivisButton, findsOneWidget);
  });

  group('the screen asks again', () {
    /// The API closes the other ways in after the screen has shown them.
    Future<void> closing(WidgetTester tester, Future<void> Function() then) async {
      var closed = false;
      await open(tester, () => options(only: closed), then: () async {
        closed = true;
        await then();
      });
    }

    testWidgets('after the API refuses a password', (tester) async {
      await closing(tester, () async {
        await tester.enterText(find.byType(TextFormField).first, 'ana@geonity.test');
        await tester.enterText(password, 'a-password');
        await press(tester, find.widgetWithText(ElevatedButton, 'Sign in'));
      });

      expectIbercivisAlone();
    });

    for (final (name, link) in [('sign-up', signUp), ('password reset', forgotPassword)]) {
      testWidgets('on the way back from the $name screen', (tester) async {
        await closing(tester, () async {
          await press(tester, link);
          expect(find.byType(LoginScreen), findsNothing);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        });

        expectIbercivisAlone();
      });
    }

    testWidgets('after a failed Ibercivis sign-in, when the API opens the others', (tester) async {
      FlutterAppAuthPlatform.instance = ClosedBrowser();
      var only = true;
      await open(tester, () => options(only: only), then: () async {
        expectIbercivisAlone();
        only = false;
        await press(tester, ibercivisButton);
      });

      expectOwnWaysIn();
      expect(ibercivisButton, findsNothing);
    });

    testWidgets('and keeps what it shows when there is no answer', (tester) async {
      FlutterAppAuthPlatform.instance = ClosedBrowser();
      var answer = () => options(only: true);
      await open(tester, () => answer(), then: () async {
        answer = noNetwork;
        await press(tester, ibercivisButton);
      });

      expectIbercivisAlone();
    });

    testWidgets('and shows the others when the API names no service any more', (tester) async {
      FlutterAppAuthPlatform.instance = ClosedBrowser();
      Object? appSignIn = service;
      await open(tester, () => options(only: false, appSignIn: appSignIn), then: () async {
        await holdLogo(tester);
        appSignIn = null;
        await press(tester, ibercivisButton);
      });

      expectOwnWaysIn();
      expect(ibercivisButton, findsNothing);
    });
  });

  group('holding the logo', () {
    testWidgets('adds the Ibercivis button, after a note', (tester) async {
      await open(tester, () => options(only: false), then: () => holdLogo(tester));

      expectOwnWaysIn();
      expect(
        tester.getTopLeft(testNote).dy,
        lessThan(tester.getTopLeft(ibercivisButton).dy),
      );
    });

    testWidgets('keeps the button when the first question fails after it', (tester) async {
      final first = Completer<http.Response>();
      var questions = 0;
      await http.runWithClient(() async {
        await tester.pumpWidget(loginScreen);
        await tester.longPress(find.byType(Image));
        await tester.pump();
        first.complete(notFound());
        await tester.pumpAndSettle();
        await press(tester, ibercivisButton);
      }, () => MockClient((_) async => questions++ == 0 ? first.future : options(only: false)));

      expect(tester.takeException(), isNull);
    });

    testWidgets('says so when the API names no service', (tester) async {
      await open(tester, () => options(only: false, appSignIn: null), then: () => holdLogo(tester));

      expect(find.textContaining('not available'), findsOneWidget);
      expect(ibercivisButton, findsNothing);
    });

    testWidgets('asks to check the connection when there is no answer', (tester) async {
      await open(tester, noNetwork, then: () => holdLogo(tester));

      expect(find.textContaining('check your internet connection'), findsOneWidget);
      expect(find.textContaining('not available'), findsNothing);
      expect(ibercivisButton, findsNothing);
    });

    testWidgets('changes nothing when it is already the only way in', (tester) async {
      await open(tester, () => options(only: true), then: () => holdLogo(tester));

      expectIbercivisAlone();
      expect(testNote, findsNothing);
    });

    testWidgets('is not announced to a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, () => options(only: false));

      expect(find.semantics.byAction(SemanticsAction.longPress), findsNothing);
      semantics.dispose();
    });
  });
}

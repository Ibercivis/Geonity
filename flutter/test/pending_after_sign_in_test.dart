// When the observations kept on the phone are sent after a sign-in: at once if
// the user has accepted the terms, and only after they accept them if not.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/main.dart';
import 'package:geonity/screens/consent_screen.dart';
import 'package:geonity/screens/home_screen.dart';
import 'package:geonity/screens/login_screen.dart';
import 'package:geonity/services/auth_service.dart';
import 'package:geonity/services/sync_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'installed_version.dart';

/// One row of `pending_observations`, as the app stores it.
const pending = {
  'id': 1,
  'field_form_id': 1,
  'project_id': 1,
  'latitude': 41.6,
  'longitude': -0.9,
  'data_json': '{}',
  'image_paths_json': '{}',
  'audio_paths_json': '{}',
  'created_at': '2026-11-03T09:30:00.000Z',
  'attempts': 0,
};

/// Answers for the phone's database, which has [pending] in its queue.
Future<Object?> database(MethodCall call) async {
  final sql = (call.arguments is Map ? call.arguments['sql'] : null) as String? ?? '';
  return switch (call.method) {
    'getDatabasesPath' => '/databases',
    'openDatabase' => 1,
    'query' when sql.contains('user_version') => {
        'columns': ['user_version'],
        'rows': [[5]],
      },
    'query' when sql.contains('COUNT') => {
        'columns': ['count'],
        'rows': [[0]],
      },
    'query' when sql.contains('pending_observations') => {
        'columns': pending.keys.toList(),
        'rows': [pending.values.toList()],
      },
    'query' => {'columns': <String>[], 'rows': <List<Object?>>[]},
    _ => null,
  };
}

void main() {
  late int uploads;

  /// The status of the answer that says if the user accepted the terms.
  late int userInfoStatus;

  /// Holds that answer back until a test completes it.
  Completer<void>? userInfoHeld;

  /// The answer to the next question about the terms, if a test holds it back.
  Completer<http.Response>? userInfoAnswer;

  /// The answer to the next upload, if a test holds it back.
  Completer<http.Response>? answer;

  setUpAll(() => databaseFactory = databaseFactorySqflitePlugin);

  setUp(() {
    installAsInPubspec();
    SharedPreferences.setMockInitialValues({});
    uploads = 0;
    userInfoStatus = 200;
    userInfoHeld = null;
    userInfoAnswer = null;
    answer = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('com.tekartik.sqflite'), database);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => '/documents');
  });

  /// Waits for the next screen. pumpAndSettle would time out: HomeScreen keeps
  /// an animation running.
  Future<void> nextScreen(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Signs in with a password as a user who accepted the terms at
  /// [termsAcceptedAt], then runs [then]. [before] runs before the sign-in.
  Future<void> signIn(
    WidgetTester tester, {
    required String? termsAcceptedAt,
    void Function()? before,
    required Future<void> Function() then,
  }) =>
      http.runWithClient(() async {
        before?.call();
        await tester.pumpWidget(const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: LoginScreen(),
        ));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField).first, 'ana@geonity.test');
        await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'a-password');
        final button = find.widgetWithText(ElevatedButton, 'Sign in');
        await tester.ensureVisible(button);
        await tester.tap(button);
        await nextScreen(tester);
        await then();
      }, () => MockClient((request) async {
        switch (request.url.path) {
          case '/api/users/authentication/login/':
            return http.Response(jsonEncode({'key': 'a-token'}), 200);
          case '/api/users/authentication/user/':
            final earlier = userInfoAnswer;
            userInfoAnswer = null;
            if (earlier != null) return earlier.future;
            await userInfoHeld?.future;
            return http.Response(jsonEncode({'pk': 1, 'terms_accepted_at': termsAcceptedAt}),
                userInfoStatus);
          case '/api/users/consent/':
            return http.Response('{}', 200);
          case '/api/observations/':
            uploads++;
            final held = answer;
            answer = null;
            return held?.future ?? http.Response('{}', 201);
        }
        return http.Response('{}', 400);
      }));

  testWidgets('a user who has not accepted the terms sends nothing until they do', (tester) async {
    await signIn(tester, termsAcceptedAt: null, then: () async {
      expect(find.byType(ConsentScreen), findsOneWidget);
      expect(uploads, 0);

      // The link to the terms opens the browser, and the user comes back.
      SyncService().didChangeAppLifecycleState(AppLifecycleState.resumed);
      await nextScreen(tester);
      expect(find.byType(ConsentScreen), findsOneWidget);
      expect(uploads, 0);

      await tester.tap(find.text('Accept and continue'));
      await nextScreen(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(uploads, 1);
    });
  });

  testWidgets('a user who accepted the terms before sends them at the sign-in', (tester) async {
    await signIn(tester, termsAcceptedAt: '2026-10-01T10:00:00Z', then: () async {
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(uploads, 1);
    });
  });

  group('the next launch', () {
    /// Launches the app again. Returns the token it has when it starts to send.
    Future<String?> relaunch(WidgetTester tester) async {
      late Future<String?> token;
      await tester.pumpWidget(MaterialApp(
        key: UniqueKey(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AuthCheck(onBuildAccepted: () => token = AuthService().getToken()),
      ));
      await nextScreen(tester);
      return token;
    }

    testWidgets('asks to sign in again if the user did not accept the terms', (tester) async {
      await signIn(tester, termsAcceptedAt: null, then: () async {
        expect(await relaunch(tester), isNull);
        expect(find.byType(LoginScreen), findsOneWidget);
        expect(uploads, 0);
      });
    });

    testWidgets('keeps the user signed in if they had accepted, and the API did not say so before',
        (tester) async {
      userInfoStatus = 503;
      await signIn(tester, termsAcceptedAt: '2026-10-01T10:00:00Z', then: () async {
        expect(find.byType(ConsentScreen), findsOneWidget);

        userInfoStatus = 200;
        expect(await relaunch(tester), 'a-token');
        expect(find.byType(HomeScreen), findsOneWidget);
      });
    });

    testWidgets('keeps the user signed in and sends nothing while the API does not answer',
        (tester) async {
      userInfoStatus = 503;
      await signIn(tester, termsAcceptedAt: null, then: () async {
        // A new launch has only what the phone stored.
        await SyncService().setWaitsForTerms(false);
        await (await SharedPreferences.getInstance()).setBool('waits_for_terms', true);

        expect(await relaunch(tester), 'a-token');
        expect(find.byType(HomeScreen), findsOneWidget);
        await SyncService().syncPendingObservations();
        expect(uploads, 0);
      });
    });

    testWidgets('sends the observations as soon as the API says that the user had accepted',
        (tester) async {
      userInfoStatus = 503;
      await signIn(tester, termsAcceptedAt: '2026-10-01T10:00:00Z', then: () async {
        await relaunch(tester);
        SyncService().didChangeAppLifecycleState(AppLifecycleState.resumed);
        await nextScreen(tester);
        expect(uploads, 0);

        userInfoStatus = 200;
        SyncService().didChangeAppLifecycleState(AppLifecycleState.resumed);
        await nextScreen(tester);
        expect(uploads, 1);
      });
    });

    testWidgets('asks to sign in again if an older build let the user in without accepting',
        (tester) async {
      await signIn(tester, termsAcceptedAt: null, then: () async {
        // The older build stored the token and nothing about the terms.
        await SyncService().setWaitsForTerms(false);
        await (await SharedPreferences.getInstance()).remove('waits_for_terms');

        expect(await relaunch(tester), isNull);
        expect(find.byType(LoginScreen), findsOneWidget);
        expect(uploads, 0);
      });
    });

    testWidgets('keeps the user signed in once they accept', (tester) async {
      await signIn(tester, termsAcceptedAt: null, then: () async {
        await tester.tap(find.text('Accept and continue'));
        await nextScreen(tester);

        expect(await relaunch(tester), 'a-token');
        expect(find.byType(HomeScreen), findsOneWidget);
      });
    });
  });

  testWidgets('nobody can sign in again while the app asks about the terms', (tester) async {
    final held = userInfoHeld = Completer<void>();
    await signIn(tester, termsAcceptedAt: '2026-10-01T10:00:00Z', then: () async {
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton).first).onPressed, isNull);

      held.complete();
      await nextScreen(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });

  testWidgets('a sync from before the sign-in does not stop the one after it', (tester) async {
    SharedPreferences.setMockInitialValues({AuthService.keyStorageKey: 'an-expired-token'});
    final slow = answer = Completer<http.Response>();
    await signIn(
      tester,
      before: () => unawaited(SyncService().syncPendingObservations()),
      termsAcceptedAt: '2026-10-01T10:00:00Z',
      then: () async {
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(uploads, 1);

        slow.complete(http.Response('{}', 401));
        await nextScreen(tester);
        expect(uploads, 2);
      },
    );
  });

  testWidgets('an answer about an earlier session does not end the wait of a new sign-in',
      (tester) async {
    SharedPreferences.setMockInitialValues({AuthService.keyStorageKey: 'an-earlier-token'});
    addTearDown(() => SyncService().setWaitsForTerms(false));
    final slow = userInfoAnswer = Completer<http.Response>();
    await signIn(
      tester,
      before: () {
        unawaited(SyncService().setWaitsForTerms(true));
        unawaited(SyncService().syncPendingObservations());
      },
      termsAcceptedAt: null,
      then: () async {
        expect(find.byType(ConsentScreen), findsOneWidget);

        slow.complete(http.Response(
            jsonEncode({'pk': 2, 'terms_accepted_at': '2026-10-01T10:00:00Z'}), 200));
        await nextScreen(tester);
        expect(uploads, 0);
        expect(await SyncService().closedBeforeTerms(), isTrue);
      },
    );
  });

  testWidgets('two requests to sync at the same time send each observation once', (tester) async {
    await signIn(tester, termsAcceptedAt: '2026-10-01T10:00:00Z', then: () async {
      uploads = 0;
      unawaited(SyncService().syncPendingObservations());
      unawaited(SyncService().syncPendingObservations());
      await nextScreen(tester);
      expect(uploads, 1);
    });
  });
}

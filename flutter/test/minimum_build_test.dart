// The check at launch: a build older than the oldest one the API accepts asks
// its user to update and goes no further. Any doubt starts the app as usual,
// because observations are also made with no network.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/main.dart';
import 'package:geonity/screens/login_screen.dart';
import 'package:geonity/screens/update_required_screen.dart';
import 'package:geonity/services/auth_service.dart';
import 'package:geonity/services/installed_app.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/link.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'installed_version.dart';

const downloadPage = 'https://geonity.test/app/';

/// Records the address of each page the app opens.
class OpenedPages extends UrlLauncherPlatform {
  final addresses = <String>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    addresses.add(url);
    return true;
  }
}

http.Response minimum(Object? build, {Object? page = ''}) => http.Response(
      jsonEncode({'minimum_build': build, 'download_url': page}),
      200,
    );

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    install(buildNumber: '15');
  });

  Future<T> against<T>(http.Response Function(http.Request) answer, Future<T> Function() body) =>
      http.runWithClient(body, () => MockClient((request) async => answer(request)));

  group('the update the server requires', () {
    Future<RequiredUpdate?> asked(http.Response Function(http.Request) answer) =>
        against(answer, requiredUpdate);

    test('a lower build number has to update, and is told where', () async {
      final update = await asked((_) => minimum(16, page: downloadPage));

      expect(update?.downloadPage, Uri.parse(downloadPage));
    });

    test('the minimum itself and any later build start', () async {
      expect(await asked((_) => minimum(15)), isNull);
      expect(await asked((_) => minimum(0)), isNull);
    });

    test('an update is required even with no usable address to offer', () async {
      for (final page in [null, '', 'javascript:alert(1)']) {
        final update = await asked((_) => minimum(16, page: page));

        expect(update, isNotNull);
        expect(update!.downloadPage, isNull);
      }
    });

    test('a server without the route stops nobody', () async {
      expect(await asked((_) => http.Response('Not found', 404)), isNull);
    });

    test('no answer stops nobody', () async {
      expect(await asked((_) => throw http.ClientException('no route to host')), isNull);
    });

    test('an answer that makes no sense stops nobody', () async {
      expect(await asked((_) => http.Response('<html>', 200)), isNull);
      expect(await asked((_) => minimum('soon')), isNull);
    });

    test('it sends the header that names this build', () async {
      late http.Request sent;
      await asked((request) {
        sent = request;
        return minimum(0);
      });

      expect(sent.url.path, '/api/minimum-app-build/');
      expect(sent.headers['X-Citsci-App'], 'geonity/1.4.0+15');
    });
  });

  group('the launch', () {
    /// How many times the app was told that the server accepts this build.
    late int accepted;
    setUp(() => accepted = 0);

    Future<void> launch(WidgetTester tester, http.Response Function(http.Request) answer) =>
        against(answer, () async {
          await tester.pumpWidget(
            MaterialApp(
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: AuthCheck(onBuildAccepted: () => accepted++),
            ),
          );
          await tester.pumpAndSettle();
        });

    http.Response Function(http.Request) withMinimum(int build, {String page = ''}) =>
        (request) => request.url.path == '/api/minimum-app-build/'
            ? minimum(build, page: page)
            : http.Response('Not found', 404);

    testWidgets('too old a build stops at the message to update', (tester) async {
      await launch(tester, withMinimum(16));

      expect(find.byType(UpdateRequiredScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.textContaining('Do not uninstall'), findsOneWidget);
      expect(accepted, 0, reason: 'nothing is uploaded from a build the server refuses');
    });

    testWidgets('a signed-in user stops there too, and stays signed in', (tester) async {
      SharedPreferences.setMockInitialValues({AuthService.keyStorageKey: 'a-stored-token'});

      await launch(tester, withMinimum(16));

      expect(find.byType(UpdateRequiredScreen), findsOneWidget);
      expect(await AuthService().getToken(), 'a-stored-token');
    });

    testWidgets('a build that is new enough starts', (tester) async {
      await launch(tester, withMinimum(15));

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(accepted, 1);
    });

    testWidgets('with no network the app starts', (tester) async {
      await launch(tester, (_) => throw http.ClientException('no route to host'));

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(accepted, 1);
    });

    group('the button opens', () {
      late OpenedPages opened;
      setUp(() => UrlLauncherPlatform.instance = opened = OpenedPages());

      Future<String> pageOpened(WidgetTester tester, {String page = ''}) async {
        await launch(tester, withMinimum(16, page: page));
        await tester.tap(find.text('Update Geonity'));
        await tester.pumpAndSettle();
        return opened.addresses.single;
      }

      const android = TargetPlatformVariant({TargetPlatform.android});
      const iPhone = TargetPlatformVariant({TargetPlatform.iOS});

      testWidgets('Google Play on Android', (tester) async {
        expect(
          await pageOpened(tester),
          'https://play.google.com/store/apps/details?id=es.ibercivis.geonity',
        );
      }, variant: android);

      testWidgets('the page the server names, on Android', (tester) async {
        expect(await pageOpened(tester, page: downloadPage), downloadPage);
      }, variant: android);

      testWidgets('the App Store on an iPhone, whatever the server names', (tester) async {
        expect(
          await pageOpened(tester, page: downloadPage),
          'https://apps.apple.com/app/id6478667802',
        );
      }, variant: iPhone);
    });
  });
}

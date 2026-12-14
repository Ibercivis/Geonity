import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geonity/main.dart';
import 'package:geonity/services/locale_service.dart';
import 'package:geonity/services/theme_service.dart';
import 'package:geonity/services/sync_service.dart';

class _NoBackgroundSync extends ChangeNotifier implements SyncService {
  @override
  void stop() {}
  @override
  void start() {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('real app config builds and resolves cold/warm project links', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LocaleService()),
          ChangeNotifierProvider(create: (_) => ThemeService()),
          ChangeNotifierProvider<SyncService>(
            create: (_) => _NoBackgroundSync(),
          ),
        ],
        // Avoid network/native side effects of Home while building the real shell.
        child: GeonityApp(
          waitForInitialContent: false,
          builder: (_, _) => const SizedBox(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    final cold = app.onGenerateInitialRoutes!('/projects/172?app=1');
    expect(cold.map((route) => route.settings.name), ['/', '/projects/172']);
    expect(
      app
          .onGenerateRoute!(const RouteSettings(name: '/projects/13'))!
          .settings
          .name,
      '/projects/13',
    );
    expect(
      app.onGenerateRoute!(
        const RouteSettings(name: 'https://example.com/projects/13'),
      ),
      isNull,
    );
    expect(app.onGenerateInitialRoutes!('/unrelated').length, 1);
    await tester.pumpWidget(const SizedBox());
  });
}

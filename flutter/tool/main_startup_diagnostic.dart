// Isolated reproduction of the REAL app tree, with synchronization disabled.
// Install only as es.ibercivis.geonity.profile. Never as the habitual app.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:geonity/main.dart' show GeonityApp;
import 'package:geonity/config/app_config.dart';
import 'package:geonity/services/auth_service.dart';
import 'package:geonity/services/offline_service.dart';
import 'package:geonity/services/locale_service.dart';
import 'package:geonity/services/theme_service.dart';
import 'package:geonity/services/sync_service.dart';

class _DisabledDiagnosticSync extends ChangeNotifier implements SyncService {
  @override
  int get pendingCount => 0;
  @override
  bool get isSyncing => false;
  @override
  void start() {}
  @override
  void stop() {}
  @override
  Future<void> syncPendingObservations() async {}
  @override
  Future<void> refreshPendingCount() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  MapboxOptions.setAccessToken(AppConfig.mapboxAccessToken);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleService()),
        ChangeNotifierProvider(create: (_) => ThemeService()),
        ChangeNotifierProvider<SyncService>(
          create: (_) => _DisabledDiagnosticSync(),
        ),
        Provider<AuthService>.value(value: AuthService()),
        Provider<OfflineService>.value(value: OfflineService()),
      ],
      child: const GeonityApp(),
    ),
  );
}

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart'
    show FlutterQuillLocalizations;
import 'l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'services/locale_service.dart';
import 'services/offline_service.dart';
import 'services/sync_service.dart';
import 'services/theme_service.dart';
import 'config/app_config.dart';
import 'theme/app_theme.dart';
import 'services/project_links.dart';
import 'services/screen_routes.dart';
import 'screens/project_detail_screen.dart';
import 'screens/project_link_resume_screen.dart';
import 'widgets/splash/startup_splash_gate.dart';
import 'widgets/splash/startup_content_ready.dart';
import 'widgets/welcome_flow.dart';

/// Global navigator key used to push the login screen when a 401 is received
/// from any service, regardless of where in the widget tree the call happened.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Render behind the system nav bar so SafeArea handles insets consistently.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  if (!kIsWeb) {
    MapboxOptions.setAccessToken(AppConfig.mapboxAccessToken);
  }

  // L3: Catch all unhandled Flutter framework errors.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('Flutter error: ${details.exceptionAsString()}');
  };

  // L3: Catch all unhandled platform/async errors.
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Platform error: $error\n$stack');
    return true;
  };

  final syncService = SyncService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleService()),
        ChangeNotifierProvider(create: (_) => ThemeService()),
        ChangeNotifierProvider.value(value: syncService),
        // L6: Expose singleton services via Provider so screens can use
        // context.read<AuthService>() instead of instantiating directly.
        Provider<AuthService>.value(value: AuthService()),
        Provider<OfflineService>.value(value: OfflineService()),
      ],
      child: const GeonityApp(),
    ),
  );
}

class GeonityApp extends StatefulWidget {
  final TransitionBuilder? builder;
  final bool waitForInitialContent;
  const GeonityApp({
    super.key,
    this.builder,
    this.waitForInitialContent = true,
  });

  @override
  State<GeonityApp> createState() => _GeonityAppState();
}

class _GeonityAppState extends State<GeonityApp> {
  StreamSubscription<void>? _unauthorizedSub;
  SyncService? _syncService;
  bool _startupAttempted = false;

  @override
  void initState() {
    super.initState();
    // Redirect to login whenever any service receives a 401 (session expired).
    _unauthorizedSub = AuthService.onUnauthorized.listen((_) async {
      final projectId = ProjectLinks.activeProjectId;
      if (projectId != null) await ProjectLinks.remember(projectId);
      if (!mounted) return;
      appNavigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) =>
              const StartupContentReady(ready: true, child: LoginScreen()),
        ),
        (_) => false,
      );
    });
  }

  Future<void> _initializeStartup() async {
    final locale = context.read<LocaleService>();
    final theme = context.read<ThemeService>();
    final retry = _startupAttempted;
    _startupAttempted = true;
    await Future.wait([
      retry ? locale.reload() : locale.ready,
      retry ? theme.reload() : theme.ready,
    ]);
  }

  void _startBackgroundServices() {
    if (!mounted || _syncService != null) return;
    _syncService = context.read<SyncService>();
    _syncService!.start();
  }

  @override
  void dispose() {
    _unauthorizedSub?.cancel();
    _syncService?.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localeService = Provider.of<LocaleService>(context);
    final themeService = Provider.of<ThemeService>(context);

    return MaterialApp(
      builder: (context, child) => StartupSplashGate(
        initialize: _initializeStartup,
        waitForInitialContent: widget.waitForInitialContent,
        onReady: _startBackgroundServices,
        androidCentered:
            !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
        child: WelcomeFlow(
          navigatorKey: appNavigatorKey,
          child:
              widget.builder?.call(context, child) ??
              child ??
              const SizedBox.shrink(),
        ),
      ),
      navigatorKey: appNavigatorKey,
      navigatorObservers: [screenRouteObserver],
      title: 'Geonity',
      locale: localeService.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        FlutterQuillLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es'),
        Locale('en'),
        Locale('pt'),
        Locale('it'),
      ],
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeService.themeMode,
      onGenerateInitialRoutes: (initialRoute) {
        final id = ProjectLinks.projectId(initialRoute);
        return [
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: '/'),
            builder: (_) => const AuthCheck(),
          ),
          if (id != null) _projectRoute(id),
        ];
      },
      onGenerateRoute: (settings) {
        final id = ProjectLinks.projectId(settings.name);
        return id == null ? null : _projectRoute(id);
      },
      onUnknownRoute: (_) =>
          MaterialPageRoute<void>(builder: (_) => const AuthCheck()),
    );
  }

  Route<void> _projectRoute(int id) => MaterialPageRoute<void>(
    settings: RouteSettings(name: '/projects/$id'),
    builder: (_) => AuthCheck(
      projectId: id,
      child: ProjectDetailScreen(projectId: id),
    ),
  );
}

/// Keep app content unmounted until the local session check completes.
/// A project link is retained for the existing login/consent resume flow.
class AuthCheck extends StatefulWidget {
  final Widget child;
  final int? projectId;
  const AuthCheck({
    super.key,
    this.child = const ProjectLinkResumeScreen(),
    this.projectId,
  });

  @override
  State<AuthCheck> createState() => _AuthCheckState();
}

class _AuthCheckState extends State<AuthCheck> {
  late final Future<bool> _session = _checkSession();

  Future<bool> _checkSession() async {
    final signedIn = await AuthService().isLoggedIn();
    if (!signedIn && widget.projectId != null) {
      await ProjectLinks.remember(widget.projectId!);
    }
    return signedIn;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: _session,
    builder: (context, session) {
      if (session.connectionState != ConnectionState.done) {
        return const SizedBox.expand();
      }
      if (session.data != true) {
        return const StartupContentReady(ready: true, child: LoginScreen());
      }
      return widget.child;
    },
  );
}

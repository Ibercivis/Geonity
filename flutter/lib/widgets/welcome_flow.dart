import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../screens/onboarding_screen.dart';
import '../services/auth_service.dart';
import '../services/project_links.dart';
import '../services/welcome_preferences.dart';
import '../theme/screen_insets.dart';
import 'splash/startup_content_ready.dart';

/// Keeps the real Navigator stable behind welcome. Initial routes and warm links
/// stay intact, while hidden Home readiness cannot dismiss the splash early.
class WelcomeFlow extends StatefulWidget {
  final Widget child;
  final WelcomePreferences? preferences;
  final GlobalKey<NavigatorState>? navigatorKey;
  final Widget Function(BuildContext, int)? illustrationBuilder;
  final Future<bool> Function()? isSignedIn;
  const WelcomeFlow({
    super.key,
    required this.child,
    this.preferences,
    this.navigatorKey,
    this.illustrationBuilder,
    this.isSignedIn,
  });
  @override
  State<WelcomeFlow> createState() => _WelcomeFlowState();
}

class _WelcomeFlowState extends State<WelcomeFlow> with WidgetsBindingObserver {
  late final _preferences = widget.preferences ?? WelcomePreferences();
  bool _loading = true;
  bool _showWelcome = false;
  bool _failed = false;
  int? _deferredProject;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final signedIn = await (widget.isSignedIn ?? AuthService().isLoggedIn)();
      final show = signedIn && await _preferences.shouldShowOnboarding();
      if (!mounted) return;
      setState(() {
        _showWelcome = show;
        _loading = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final id = _deferredProject;
        if (!mounted || id == null || ProjectLinks.activeProjectId == id) {
          return;
        }
        final navigator = widget.navigatorKey?.currentState;
        if (navigator != null) {
          _deferredProject = null;
          navigator.pushNamed('/projects/$id');
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Future<bool> didPushRouteInformation(
    RouteInformation routeInformation,
  ) async {
    if (!_loading) return false;
    final id = ProjectLinks.projectId(routeInformation.uri.toString());
    if (id == null) return false;
    _deferredProject = id;
    return true;
  }

  Future<void> _finish(bool skipped) async {
    await _preferences.completeOnboarding(skipped: skipped);
    if (mounted) setState(() => _showWelcome = false);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const SizedBox.expand();
    if (_failed) {
      final l = AppLocalizations.of(context)!;
      return StartupContentReady(
        ready: true,
        child: Scaffold(
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const ScreenInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.onboardingReadError, textAlign: TextAlign.center),
                    TextButton(onPressed: _load, child: Text(l.retry)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: _showWelcome,
          child: TickerMode(
            enabled: !_showWelcome,
            child: ExcludeSemantics(
              excluding: _showWelcome,
              child: IgnorePointer(
                ignoring: _showWelcome,
                child: NotificationListener<StartupContentReadyNotification>(
                  onNotification: (_) => _showWelcome,
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
        if (_showWelcome)
          OnboardingScreen(
            onFinish: _finish,
            illustrationBuilder: widget.illustrationBuilder,
          ),
      ],
    );
  }
}

// Isolated visual fixture: no authentication, preferences, sync or scientific API.
// Manual by default; timed navigation is opt-in for recording only.
// Standalone Android build (leaves .dev and .profile installations intact):
// flutter build apk --debug --android-project-arg=geonityOnboardingReview=true
//   -t tool/onboarding_preview.dart
// Add --dart-define=GEONITY_PREVIEW_AUTO_ADVANCE=true only for recordings.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/screens/onboarding_screen.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/widgets/splash/startup_splash_gate.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final ready = ValueNotifier(false);
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: StartupSplashGate(
        initialize: () async {},
        waitForInitialContent: true,
        androidCentered: true,
        onReady: () => ready.value = true,
        child: _Preview(ready: ready),
      ),
    ),
  );
}

class _Preview extends StatefulWidget {
  final ValueNotifier<bool> ready;
  const _Preview({required this.ready});
  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  final controller = PageController(keepPage: false);
  Timer? _timer;
  bool finished = false;
  @override
  void initState() {
    super.initState();
    widget.ready.addListener(_start);
  }

  void _start() {
    if (!const bool.fromEnvironment('GEONITY_PREVIEW_AUTO_ADVANCE')) return;
    if (!widget.ready.value || _timer != null) return;
    var page = 0;
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted || finished) {
        timer.cancel();
        return;
      }
      if (page < 3) {
        controller.animateToPage(
          ++page,
          duration: OnboardingScreen.pageDuration,
          curve: OnboardingScreen.pageCurve,
        );
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    widget.ready.removeListener(_start);
    _timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => finished
      ? Scaffold(
          body: SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Geonity · Bienvenida',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  const Text('Puedes repetir la bienvenida a tu ritmo.'),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () {
                      setState(() => finished = false);
                    },
                    icon: const Icon(Icons.replay),
                    label: const Text('Volver a ver'),
                  ),
                  const SizedBox(height: 12),
                  const Text('Tu app habitual está en el icono Geonity.'),
                ],
              ),
            ),
          ),
        )
      : OnboardingScreen(
          pageController: controller,
          onFinish: (_) async => setState(() => finished = true),
        );
}

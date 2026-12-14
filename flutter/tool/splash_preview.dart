// Isolated native/profile review. The 4-second wait belongs ONLY to this fixture.
// It does not import authentication, offline sync or any scientific API.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/widgets/splash/startup_splash_gate.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(
    MaterialApp(
      locale: const Locale('es'),
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: StartupSplashGate(
        androidCentered: defaultTargetPlatform == TargetPlatform.android,
        initialize: () => Future<void>.delayed(const Duration(seconds: 4)),
        child: const Scaffold(
          body: Center(child: Text('Revisión de splash · sin cuenta ni datos')),
        ),
      ),
    ),
  );
}

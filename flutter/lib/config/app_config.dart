import 'secrets.dart';

class AppConfig {
  // M11: Set at build time with --dart-define=PRODUCTION=true
  // Default is false (dev environment).
  static const bool isProduction =
      bool.fromEnvironment('PRODUCTION', defaultValue: false);

  // Mapbox access token (configurado en secrets.dart)
  static String get mapboxAccessToken => Secrets.mapboxAccessToken;

  // The deployment this build talks to. Production unless a build says otherwise
  // with --dart-define=API_BASE_URL=http://..., which is how a local one is
  // reached; `productionBaseUrl` below stays what its name says.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://geonity.ibercivis.es',
  );

  static String get apiUrl => '$baseUrl/api';

  static String get mediaUrl => '$baseUrl/media';

  // Google auth endpoint is only available on the production host (no port)
  static String get productionBaseUrl => 'https://geonity.ibercivis.es';
  static String get googleAuthUrl => '$productionBaseUrl/api/users/auth/google/';

  static String get observationsApiKey => Secrets.observationsApiKey;

  // Signing in with an Ibercivis account (see ../services/ibercivis_account.dart).
  // Set at build time, because they are a deployment's and not a person's:
  //   --dart-define=IBERCIVIS_ACCOUNT_ISSUER=... --dart-define=IBERCIVIS_ACCOUNT_CLIENT_ID=...
  // With either missing the sign-in is off and the button does not appear, so a
  // build that knows nothing about the service is the build this app already was.
  static const String ibercivisAccountIssuer =
      String.fromEnvironment('IBERCIVIS_ACCOUNT_ISSUER');

  static const String ibercivisAccountClientId =
      String.fromEnvironment('IBERCIVIS_ACCOUNT_CLIENT_ID');

  // Where the service sends the person back to. A scheme of this app's own, so
  // the system browser hands the answer to this app rather than to a web page.
  // Not configurable: Android registers it in build.gradle.kts and iOS in
  // Info.plist, and a value that disagreed with those would be a redirect
  // nothing on the device receives.
  static const String ibercivisAccountRedirectUri =
      'es.ibercivis.geonity:/oauth2redirect';
}

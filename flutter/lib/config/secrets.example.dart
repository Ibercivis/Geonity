class Secrets {
  // Required by AppConfig; supply an authorized client key only in secrets.dart.
  static const String observationsApiKey = 'YOUR_OBSERVATIONS_API_KEY';
  // Get your token at: https://account.mapbox.com/
  // IMPORTANT: copy this file to secrets.dart and add your real tokens (secrets.dart is not versioned)
  static const String mapboxAccessToken = 'YOUR_MAPBOX_ACCESS_TOKEN_HERE';

  // Web Client ID from the Google Console (OAuth 2.0 → type "Web application")
  static const String googleWebClientId = 'YOUR_WEB_CLIENT_ID.apps.googleusercontent.com';
}

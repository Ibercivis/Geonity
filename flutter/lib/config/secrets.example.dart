class Secrets {
  // Get your token at: https://account.mapbox.com/
  // IMPORTANT: copy this file to secrets.dart and add your real tokens (secrets.dart is not versioned)
  static const String mapboxAccessToken = 'YOUR_MAPBOX_ACCESS_TOKEN_HERE';

  // Web Client ID from the Google Console (OAuth 2.0 → type "Web application")
  static const String googleWebClientId = 'YOUR_WEB_CLIENT_ID.apps.googleusercontent.com';

  // The mobile client's key for the API this build talks to. It has to match
  // CLIENT_API_KEY_MOBILE in that API's environment, or sending an observation
  // is answered with 403 "Invalid or missing API key."
  static const String observationsApiKey = 'YOUR_OBSERVATIONS_API_KEY_HERE';
}

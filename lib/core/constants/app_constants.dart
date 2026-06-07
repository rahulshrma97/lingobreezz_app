class AppConstants {
  AppConstants._();

  // ─── API ────────────────────────────────────────────────────────────────────
  /// Change to your deployed backend URL in production
  static const String baseUrl = 'http://10.0.2.2:3000'; // Android emulator
  // static const String baseUrl = 'http://localhost:3000'; // iOS simulator
  // static const String baseUrl = 'https://your-api.com'; // Production

  static const String wordsEndpoint = '/words';

  // ─── Firestore ───────────────────────────────────────────────────────────────
  static const String vocabularyCollection = 'vocabulary';

  // ─── UI ──────────────────────────────────────────────────────────────────────
  static const String appName = 'LingoBreeze';
  static const Duration animationDuration = Duration(milliseconds: 350);
}

/// Values passed at build time with --dart-define-from-file.
abstract final class Environment {
  /// Default: your PC's localhost as seen from the Android emulator.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5000',
  );

  // Placeholders: replace with the real pages.
  static const termsUrl = String.fromEnvironment(
    'TERMS_URL',
    defaultValue: 'https://restaurantwave.com/terms',
  );
  static const privacyUrl = String.fromEnvironment(
    'PRIVACY_URL',
    defaultValue: 'https://restaurantwave.com/privacy',
  );
}

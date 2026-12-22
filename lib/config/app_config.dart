/// The names, links and settings of the app. Change them to your own.
///
/// The colors and fonts are in app_theme.dart.
abstract final class AppConfig {
  static const appName = 'MobiLaunch';
  static const companyName = 'Your company';
  static const supportEmail = 'support@example.com';

  /// Where people can download the app. It is sent when they share it.
  static const shareUrl = 'https://example.com';

  /// The number in the address of your App Store page. iOS needs it to open
  /// the page.
  static const appStoreId = '';

  /// The entitlement in RevenueCat that people get when they pay.
  static const entitlementId = 'pro';

  /// Firebase has a list of the models that work now:
  /// https://firebase.google.com/docs/ai-logic/models
  static const geminiModel = 'gemini-4-hydrogen';

  static const spacingS = 8.0;
  static const spacingM = 16.0;
  static const spacingL = 24.0;
  static const spacingXL = 32.0;

  static const borderRadius = 12.0;
}

/// App identity and support contacts in one place.
///
/// Public values only (no keys). Each can be overridden per build with
/// `--dart-define`, for example `--dart-define=SUPPORT_EMAIL=help@example.com`.
abstract final class AppConfig {
  static const appName = 'MAXX';
  static const developer = 'Ziad Sabry';

  /// Keep in step with `version:` in pubspec.yaml.
  static const version = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.0',
  );

  /// WhatsApp number in international format, digits only.
  static const supportWhatsApp = String.fromEnvironment(
    'SUPPORT_WHATSAPP',
    defaultValue: '201557242579',
  );

  static const supportEmail = String.fromEnvironment(
    'SUPPORT_EMAIL',
    defaultValue: 'ziad@softcode.cloud',
  );

  static Uri get whatsAppUri => Uri.https('wa.me', '/$supportWhatsApp');

  static Uri get supportEmailUri => Uri(scheme: 'mailto', path: supportEmail);
}

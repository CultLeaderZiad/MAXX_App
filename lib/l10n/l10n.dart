import 'package:material_ui/material_ui.dart';
import 'package:maxx/l10n/generated/app_localizations.dart';

export 'package:maxx/l10n/generated/app_localizations.dart';

extension MaxxL10n on BuildContext {
  AppLocalizations? get l10n => AppLocalizations.of(this);
}

/// Applies MAXX strings and direction without asking Material's own
/// localizations to translate every system string.
Widget maxxLocalization({required Locale locale, required Widget child}) {
  final rtl = locale.languageCode == 'ar';
  return Localizations(
    locale: locale,
    delegates: const [
      AppLocalizations.delegate,
      DefaultWidgetsLocalizations.delegate,
    ],
    child: Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: child,
    ),
  );
}

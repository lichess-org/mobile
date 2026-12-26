import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/model/settings/device_preferences.dart';

Locale getSystemLocale(WidgetsBinding widgetsBinding) {
  return AppLocalizations.delegate.isSupported(widgetsBinding.platformDispatcher.locale)
      ? widgetsBinding.platformDispatcher.locale
      : const Locale('en');
}

/// Setup [Intl.defaultLocale] and timeago locale and messages.
Locale setupIntl(WidgetsBinding widgetsBinding) {
  final systemLocale = getSystemLocale(widgetsBinding);

  final locale = DevicePrefs.readStored().locale ?? systemLocale;

  Intl.defaultLocale = locale.toLanguageTag();

  return locale;
}

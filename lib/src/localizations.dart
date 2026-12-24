import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:lichess_mobile/src/intl.dart';
import 'package:lichess_mobile/src/model/settings/device_preferences.dart';

typedef ActiveLocalizations = ({Locale locale, AppLocalizations strings});

/// A provider for [Localizations].
final localizationsProvider = NotifierProvider<Localizations, ActiveLocalizations>(
  Localizations.new,
  name: 'LocalizationsProvider',
);

class Localizations() extends Notifier<ActiveLocalizations> {
  @override
  ActiveLocalizations build() {
    final devicePrefs = ref.watch(devicePreferencesProvider);
    final observer = _LocaleObserver((locales) {
      _update();
    });
    final binding = WidgetsBinding.instance;
    binding.addObserver(observer);
    ref.onDispose(() => binding.removeObserver(observer));

    return _getLocale(devicePrefs);
  }

  void _update() {
    final devicePrefs = ref.read(devicePreferencesProvider);
    state = _getLocale(devicePrefs);
  }

  ActiveLocalizations _getLocale(DevicePrefs prefs) {
    if (prefs.locale != null) {
      return (locale: prefs.locale!, strings: lookupAppLocalizations(prefs.locale!));
    }
    final systemLocale = getSystemLocale(WidgetsBinding.instance);
    return (locale: systemLocale, strings: lookupAppLocalizations(systemLocale));
  }
}

/// observer used to notify the caller when the locale changes
class _LocaleObserver(final void Function(List<Locale>? locales) _didChangeLocales)
    extends WidgetsBindingObserver {
  @override
  void didChangeLocales(List<Locale>? locales) {
    _didChangeLocales(locales);
  }
}

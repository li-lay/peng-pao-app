import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter/widgets.dart'
    show Locale, LocalizationsDelegate, WidgetsLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart'
    show GlobalMaterialLocalizations, MaterialLocalizations;

/// Reports every locale as supported so `Localizations` never emits the
/// "locale km is not supported by all of its localization delegates" warning,
/// and falls back to English SDK strings when the installed Flutter lacks a
/// translation for the requested locale.
class KmFallbackMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const KmFallbackMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    final delegate = GlobalMaterialLocalizations.delegate;
    return delegate.isSupported(locale)
        ? delegate.load(locale)
        : delegate.load(const Locale('en'));
  }

  @override
  bool shouldReload(KmFallbackMaterialLocalizationsDelegate old) => false;
}

class KmFallbackCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const KmFallbackCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) {
    final delegate = GlobalCupertinoLocalizations.delegate;
    return delegate.isSupported(locale)
        ? delegate.load(locale)
        : delegate.load(const Locale('en'));
  }

  @override
  bool shouldReload(KmFallbackCupertinoLocalizationsDelegate old) => false;
}

class KmFallbackWidgetsLocalizationsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const KmFallbackWidgetsLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<WidgetsLocalizations> load(Locale locale) {
    final delegate = GlobalWidgetsLocalizations.delegate;
    return delegate.isSupported(locale)
        ? delegate.load(locale)
        : delegate.load(const Locale('en'));
  }

  @override
  bool shouldReload(KmFallbackWidgetsLocalizationsDelegate old) => false;
}

/// Append after `GlobalMaterialLocalizations.delegates` so real SDK
/// translations win whenever they exist.
const List<LocalizationsDelegate<dynamic>> kmFallbackLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
      KmFallbackMaterialLocalizationsDelegate(),
      KmFallbackCupertinoLocalizationsDelegate(),
      KmFallbackWidgetsLocalizationsDelegate(),
    ];

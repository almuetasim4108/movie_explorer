import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  const AppLocalizations._(this.locale, this._translations);

  final Locale locale;
  final Map<String, String> _translations;

  static const supportedLocales = [Locale('en'), Locale('ar')];
  static const delegate = AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static String languageName(String languageCode) {
    return switch (languageCode) {
      'ar' => 'العربية',
      _ => 'English',
    };
  }

  static Future<AppLocalizations> load(Locale locale) async {
    final languageCode = _supportedLanguageCode(locale.languageCode);
    final jsonString = await rootBundle.loadString(
      'assets/translations/$languageCode.json',
    );
    final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
    final translations = jsonMap.map(
      (key, value) => MapEntry(key, value.toString()),
    );

    return AppLocalizations._(Locale(languageCode), translations);
  }

  String t(String key) => _translations[key] ?? key;

  String savedMoviesCount(int count) {
    final key = count == 1
        ? 'favorites.savedCount.one'
        : 'favorites.savedCount.other';

    return t(key).replaceAll('{count}', count.toString());
  }

  static String _supportedLanguageCode(String languageCode) {
    return supportedLocales.any((locale) => locale.languageCode == languageCode)
        ? languageCode
        : 'en';
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales.any(
      (supportedLocale) => supportedLocale.languageCode == locale.languageCode,
    );
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return AppLocalizations.load(locale);
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

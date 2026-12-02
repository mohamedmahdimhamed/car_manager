import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController extends ChangeNotifier {
  LocaleController(this._preferences)
      : locale = _localeFromCode(_preferences.getString(_key));

  static const _key = 'locale';
  static const supportedLocales = <Locale>[
    Locale('ar'),
    Locale('fr'),
    Locale('en'),
  ];

  final SharedPreferences _preferences;
  Locale locale;

  static Locale _localeFromCode(String? code) {
    return switch (code) {
      'ar' => const Locale('ar'),
      'fr' => const Locale('fr'),
      'en' => const Locale('en'),
      _ => const Locale('en'),
    };
  }

  Future<void> setLocale(Locale value) async {
    if (!supportedLocales.contains(value)) return;
    if (locale == value) return;
    locale = value;
    await _preferences.setString(_key, value.languageCode);
    notifyListeners();
  }
}

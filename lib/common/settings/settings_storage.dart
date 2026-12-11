import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  static const _themeKey = 'settings.theme';
  static const _localeKey = 'settings.locale';

  final SharedPreferencesWithCache _preferences;

  SettingsStorage._(this._preferences);

  static Future<SettingsStorage> create() async {
    return SettingsStorage._(
      await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: {_themeKey, _localeKey},
        ),
      ),
    );
  }

  ThemeMode get theme => switch (_preferences.get(_themeKey)) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => ThemeMode.system,
      };

  Locale get locale => Locale(
        _preferences.get(_localeKey) == 'en' ? 'en' : 'ru',
      );

  Future<void> saveTheme(ThemeMode mode) =>
      _preferences.setString(_themeKey, mode.name);

  Future<void> saveLocale(Locale locale) =>
      _preferences.setString(_localeKey, locale.languageCode);
}

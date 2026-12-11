import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../common/settings/settings_storage.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  final SettingsStorage _settings;

  ThemeCubit(this._settings) : super(_settings.theme);

  Future<void> toggleTheme() async {
    final mode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    emit(mode);
    await _settings.saveTheme(mode);
  }
}

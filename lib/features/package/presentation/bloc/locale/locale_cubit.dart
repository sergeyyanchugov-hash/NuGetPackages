import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../common/settings/settings_storage.dart';

class LocaleCubit extends Cubit<Locale> {
  final SettingsStorage _settings;

  LocaleCubit(this._settings) : super(_settings.locale);

  Future<void> toggleLocale() async {
    final locale = Locale(state.languageCode == 'ru' ? 'en' : 'ru');
    emit(locale);
    await _settings.saveLocale(locale);
  }
}

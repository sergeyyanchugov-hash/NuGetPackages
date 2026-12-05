import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuget_packages/app.dart';
import 'package:nuget_packages/common/settings/settings_storage.dart';

void main() {
  testWidgets('App opens with the saved theme and language', (tester) async {
    await tester.pumpWidget(NuGetPackagesApp(settings: _SavedSettings()));
    await tester.pump();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(app.locale, const Locale('en'));
  });
}

class _SavedSettings implements SettingsStorage {
  @override
  Locale get locale => const Locale('en');

  @override
  ThemeMode get theme => ThemeMode.dark;

  @override
  Future<void> saveLocale(Locale locale) async {}

  @override
  Future<void> saveTheme(ThemeMode mode) async {}
}

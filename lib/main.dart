import 'package:flutter/material.dart';

import 'app.dart';
import 'common/settings/settings_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await SettingsStorage.create();
  runApp(NuGetPackagesApp(settings: settings));
}

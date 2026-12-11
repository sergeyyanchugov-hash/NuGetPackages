import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'common/network/dio_client.dart';
import 'common/settings/settings_storage.dart';
import 'features/package/data/api/package_api.dart';
import 'features/package/data/data_sources/local_package_data_source.dart';
import 'features/package/data/data_sources/network_package_data_source.dart';
import 'features/package/data/favorites_repository.dart';
import 'features/package/data/package_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await SettingsStorage.create();
  final local = LocalPackageDataSource(SharedPreferencesAsync());
  final network = NetworkPackageDataSource(PackageApi(DioClient().dio));
  runApp(
    NuGetPackagesApp(
      settings: settings,
      packageRepository: PackageRepository(network, local),
      favoritesRepository: FavoritesRepository(local),
    ),
  );
}

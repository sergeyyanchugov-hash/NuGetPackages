import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nuget_packages/app.dart';
import 'package:nuget_packages/common/settings/settings_storage.dart';
import 'package:nuget_packages/features/package/data/data_sources/local_package_data_source.dart';
import 'package:nuget_packages/features/package/data/favorites_repository.dart';
import 'package:nuget_packages/features/package/domain/i_package_repository.dart';
import 'package:nuget_packages/features/package/domain/package_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  testWidgets('App opens with the saved theme and language', (tester) async {
    final original = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);

    final settings = await SettingsStorage.create();
    await settings.saveTheme(ThemeMode.dark);
    await settings.saveLocale(const Locale('en'));

    await tester.pumpWidget(
      NuGetPackagesApp(
        settings: await SettingsStorage.create(),
        packageRepository: _EmptyRepository(),
        favoritesRepository: FavoritesRepository(
          LocalPackageDataSource(SharedPreferencesAsync()),
        ),
      ),
    );
    await tester.pump();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(app.locale, const Locale('en'));
  });
}

class _EmptyRepository implements IPackageRepository {
  @override
  Future<PackagePage> getPackages(
    String query, {
    int skip = 0,
    int take = 20,
  }) async => (packages: <PackageModel>[], fromCache: false, hasMore: false);

  @override
  Future<PackageDetail> getPackageDetail(String id) async =>
      (package: null, fromCache: false);
}

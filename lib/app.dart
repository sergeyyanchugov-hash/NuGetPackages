import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nuget_packages/common/navigation/app_router.dart';
import 'package:nuget_packages/common/network/dio_client.dart';
import 'package:nuget_packages/common/theme/app_theme.dart';
import 'package:nuget_packages/features/package/data/api/package_api.dart';
import 'package:nuget_packages/features/package/data/data_sources/network_package_data_source.dart';
import 'package:nuget_packages/l10n/app_localizations.dart';

import 'common/settings/settings_storage.dart';
import 'features/package/domain/i_package_repository.dart';
import 'features/package/data/package_repository.dart';
import 'features/package/data/favorites_repository.dart';
import 'features/package/presentation/bloc/favorites/favorites_cubit.dart';
import 'features/package/data/data_sources/local_package_data_source.dart';
import 'features/package/presentation/bloc/theme/theme_cubit.dart';
import 'features/package/presentation/bloc/locale/locale_cubit.dart';
import 'features/package/presentation/bloc/list/package_list_cubit.dart';

class NuGetPackagesApp extends StatefulWidget {
  final SettingsStorage settings;

  const NuGetPackagesApp({super.key, required this.settings});

  @override
  State<NuGetPackagesApp> createState() => _NuGetPackagesAppState();
}

class _NuGetPackagesAppState extends State<NuGetPackagesApp> {
  late final DioClient _dioClient;
  late final PackageApi _packageApi;
  late final NetworkPackageDataSource _dataSource;
  late final PackageRepository _repository;
  late final FavoritesRepository _favorites;

  @override
  void initState() {
    super.initState();
    _dioClient = DioClient();
    _packageApi = PackageApi(_dioClient.dio);
    _dataSource = NetworkPackageDataSource(_packageApi);
    final local = LocalPackageDataSource(SharedPreferencesAsync());
    _repository = PackageRepository(_dataSource, local);
    _favorites = FavoritesRepository(local);
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<IPackageRepository>.value(
      value: _repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(
            create: (context) => ThemeCubit(widget.settings),
          ),
          BlocProvider<LocaleCubit>(
            create: (context) => LocaleCubit(widget.settings),
          ),
          BlocProvider<FavoritesCubit>(
            create: (context) => FavoritesCubit(_favorites)..load(),
          ),
          BlocProvider<PackageListCubit>(
            create: (context) => PackageListCubit(
              context.read<IPackageRepository>(),
            ),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return BlocBuilder<LocaleCubit, Locale>(
              builder: (context, locale) {
                return MaterialApp.router(
                  onGenerateTitle: (context) =>
                      AppLocalizations.of(context)!.appTitle,
                  themeMode: themeMode,
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  locale: locale,
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  supportedLocales: const [
                    Locale('en', ''),
                    Locale('ru', ''),
                  ],
                  routerConfig: appRouter,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

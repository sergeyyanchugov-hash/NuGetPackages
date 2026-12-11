import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nuget_packages/common/layout/saved_data_banner.dart';
import 'package:nuget_packages/common/network/load_exception.dart';
import 'package:nuget_packages/common/theme/app_colors.dart';
import 'package:nuget_packages/l10n/app_localizations.dart';
import '../bloc/list/package_list_cubit.dart';
import '../bloc/list/package_list_state.dart';
import '../bloc/theme/theme_cubit.dart';
import '../bloc/locale/locale_cubit.dart';
import 'package_tile.dart';

class PackageListScreen extends StatefulWidget {
  final String? selectedPackageId;

  const PackageListScreen({super.key, this.selectedPackageId});

  @override
  State<PackageListScreen> createState() => _PackageListScreenState();
}

class _PackageListScreenState extends State<PackageListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<PackageListCubit>().fetchPackages();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<PackageListCubit>().loadMorePackages();
    }
  }

  void _onClearSearch() {
    _searchController.clear();
    context.read<PackageListCubit>().clearSearch();
  }

  void _onRetry() {
    context.read<PackageListCubit>().fetchPackages(_searchController.text);
  }

  String _errorMessage(AppLocalizations loc, LoadException exception) =>
      switch (exception) {
        NetworkException() => loc.networkError,
        ServerException(:final statusCode) => loc.serverError(statusCode ?? 0),
        UnknownLoadException() => loc.unknownError,
      };

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.appTitle),
        actions: [
          IconButton(
            tooltip: loc.favorites,
            icon: const Icon(Icons.star_outline),
            onPressed: () => context.go('/favorites'),
          ),
          IconButton(
            tooltip: loc.changeLanguage,
            icon: const Icon(Icons.language),
            onPressed: () {
              context.read<LocaleCubit>().toggleLocale();
            },
          ),
          IconButton(
            tooltip: loc.changeTheme,
            icon: const Icon(Icons.brightness_6),
            onPressed: () {
              context.read<ThemeCubit>().toggleTheme();
            },
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: BlocBuilder<PackageListCubit, PackageListState>(
              builder: (context, state) {
                final hasQuery =
                    (state is PackageListLoaded && state.query.isNotEmpty) ||
                        (state is PackageListEmpty && state.query.isNotEmpty);
                return TextField(
                  controller: _searchController,
                  onChanged: (val) =>
                      context.read<PackageListCubit>().fetchPackages(val),
                  decoration: InputDecoration(
                    hintText: loc.searchHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: hasQuery
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: _onClearSearch,
                          )
                        : null,
                    border: const OutlineInputBorder(),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<PackageListCubit, PackageListState>(
              builder: (context, state) {
                final content = switch (state) {
                  PackageListLoading() =>
                    const Center(child: CircularProgressIndicator()),
                  PackageListError(:final exception) => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_errorMessage(loc, exception)),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _onRetry,
                            child: Text(loc.retry),
                          ),
                        ],
                      ),
                    ),
                  PackageListEmpty(:final query) => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.info,
                              size: 64, color: AppColors.iconVariant),
                          const SizedBox(height: 16),
                          Text(loc.nothingFound,
                              style: const TextStyle(fontSize: 20)),
                          const SizedBox(height: 8),
                          Text(loc.nothingFoundFor(query)),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: _onClearSearch,
                            child: Text(loc.resetSearch),
                          ),
                        ],
                      ),
                    ),
                  PackageListLoaded(
                    :final packages,
                    :final isLoadingMore,
                    :final paginationError,
                  ) =>
                    ListView.builder(
                      controller: _scrollController,
                      itemCount: packages.length +
                          (isLoadingMore || paginationError != null ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == packages.length) {
                          return Padding(
                            padding: const EdgeInsets.all(16),
                            child: paginationError == null
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : Column(
                                    children: [
                                      Text(_errorMessage(loc, paginationError)),
                                      const SizedBox(height: 8),
                                      OutlinedButton(
                                        onPressed: () => context
                                            .read<PackageListCubit>()
                                            .loadMorePackages(retry: true),
                                        child: Text(loc.retry),
                                      ),
                                    ],
                                  ),
                          );
                        }
                        final pkg = packages[index];
                        return PackageTile(
                          package: pkg,
                          selected: widget.selectedPackageId == pkg.id,
                          onTap: () => context.goNamed(
                            'catalog-package',
                            pathParameters: {'id': pkg.id},
                          ),
                        );
                      },
                    ),
                };
                final fromCache = switch (state) {
                  PackageListLoaded(:final fromCache) => fromCache,
                  PackageListEmpty(:final fromCache) => fromCache,
                  _ => false,
                };
                return Column(
                  children: [
                    if (fromCache) const SavedDataBanner(),
                    Expanded(child: content),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

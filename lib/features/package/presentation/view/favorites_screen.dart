import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../common/platform/export_result.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/favorites/favorites_cubit.dart';
import 'package_tile.dart';

class FavoritesScreen extends StatelessWidget {
  final String? selectedPackageId;

  const FavoritesScreen({super.key, this.selectedPackageId});

  Future<void> _export(BuildContext context) async {
    final result = await context.read<FavoritesCubit>().export();
    if (!context.mounted) return;
    final loc = AppLocalizations.of(context)!;
    final message = switch (result) {
      ExportSaved(:final path) => loc.exportSaved(path),
      ExportDownloaded(:final filename) => loc.exportDownloaded(filename),
      ExportUnsupported() => loc.exportUnsupported,
      ExportFailed() => loc.exportFailed,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: SelectableText(message),
        duration: const Duration(seconds: 8),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(loc.favorites),
            leading: BackButton(onPressed: () => context.go('/')),
          ),
          body: switch (state) {
            FavoritesLoading() =>
              const Center(child: CircularProgressIndicator()),
            FavoritesError() => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(loc.favoritesLoadFailed),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: context.read<FavoritesCubit>().load,
                      child: Text(loc.retry),
                    ),
                  ],
                ),
              ),
            FavoritesLoaded(:final packages, :final saving) => Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: OutlinedButton.icon(
                      onPressed: saving ? null : () => _export(context),
                      icon: const Icon(Icons.download),
                      label: Text(loc.exportFavorites),
                    ),
                  ),
                  Expanded(
                    child: packages.isEmpty
                        ? Center(child: Text(loc.favoritesEmpty))
                        : ListView.builder(
                            itemCount: packages.length,
                            itemBuilder: (context, index) {
                              final package = packages[index];
                              return PackageTile(
                                package: package,
                                selected: selectedPackageId == package.id,
                                onTap: () => context.goNamed(
                                  'favorite-package',
                                  pathParameters: {'id': package.id},
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
          },
        );
      },
    );
  }
}

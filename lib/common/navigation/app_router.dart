import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/package/presentation/view/package_detail_screen.dart';
import '../../l10n/app_localizations.dart';
import '../layout/catalog_layout.dart';

final GoRouter appRouter = GoRouter(
  routes: [
    ShellRoute(
      builder: (context, state, child) => CatalogLayout(
        isFavorites: state.uri.pathSegments.firstOrNull == 'favorites',
        selectedPackageId: state.pathParameters['id'],
        detail: child,
      ),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const _SelectPackage(),
          routes: [
            GoRoute(
              path: 'package/:id',
              name: 'catalog-package',
              builder: _buildDetail,
            ),
            GoRoute(
              path: 'favorites',
              builder: (context, state) => const _SelectPackage(),
              routes: [
                GoRoute(
                  path: 'package/:id',
                  name: 'favorite-package',
                  builder: _buildDetail,
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

Widget _buildDetail(BuildContext context, GoRouterState state) {
  final id = state.pathParameters['id']!;
  return PackageDetailScreen(key: ValueKey(id), packageId: id);
}

class _SelectPackage extends StatelessWidget {
  const _SelectPackage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text(AppLocalizations.of(context)!.selectPackage)),
    );
  }
}

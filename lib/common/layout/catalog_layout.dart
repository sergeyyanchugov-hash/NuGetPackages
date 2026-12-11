import 'package:flutter/material.dart';

import '../../features/package/presentation/view/favorites_screen.dart';
import '../../features/package/presentation/view/package_list_screen.dart';

class CatalogLayout extends StatelessWidget {
  final bool isFavorites;
  final String? selectedPackageId;
  final Widget detail;

  const CatalogLayout({
    super.key,
    required this.isFavorites,
    required this.selectedPackageId,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 840;
    final sidebarWidth = wide ? (width * .38).clamp(340.0, 480.0) : width;
    final showSidebar = wide || selectedPackageId == null;

    return Stack(
      fit: StackFit.expand,
      children: [
        PositionedDirectional(
          key: const ValueKey('catalog'),
          start: 0,
          width: sidebarWidth,
          top: 0,
          bottom: 0,
          child: Offstage(
            offstage: !showSidebar || isFavorites,
            child: PackageListScreen(selectedPackageId: selectedPackageId),
          ),
        ),
        if (isFavorites)
          PositionedDirectional(
            key: const ValueKey('favorites'),
            start: 0,
            width: sidebarWidth,
            top: 0,
            bottom: 0,
            child: Offstage(
              offstage: !showSidebar,
              child: ScaffoldMessenger(
                child: FavoritesScreen(selectedPackageId: selectedPackageId),
              ),
            ),
          ),
        if (wide)
          PositionedDirectional(
            start: sidebarWidth,
            top: 0,
            bottom: 0,
            child: const VerticalDivider(width: 1),
          ),
        PositionedDirectional(
          key: const ValueKey('detail'),
          start: wide ? sidebarWidth + 1 : 0,
          end: 0,
          top: 0,
          bottom: 0,
          child: Offstage(
            offstage: !wide && selectedPackageId == null,
            child: ScaffoldMessenger(child: detail),
          ),
        ),
      ],
    );
  }
}

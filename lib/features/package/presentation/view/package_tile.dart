import 'package:flutter/material.dart';

import '../../../../common/theme/image_sources.dart';
import '../../domain/package_model.dart';

class PackageTile extends StatelessWidget {
  final PackageModel package;
  final bool selected;
  final VoidCallback onTap;

  const PackageTile({
    super.key,
    required this.package,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ImageSources.buildPackageIcon(package.iconUrl),
      title: Text(package.id),
      subtitle: package.description == null
          ? null
          : Text(package.description!,
              maxLines: 2, overflow: TextOverflow.ellipsis),
      selected: selected,
      onTap: onTap,
    );
  }
}

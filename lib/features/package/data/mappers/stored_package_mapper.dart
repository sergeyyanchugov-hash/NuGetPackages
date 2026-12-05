import '../../domain/package_model.dart';
import '../dto/stored_package_dto.dart';

extension PackageStorageMapper on PackageModel {
  StoredPackageDto toStoredDto() => StoredPackageDto(
        id: id,
        version: version,
        description: description,
        iconUrl: iconUrl,
        versions: versions.map((entry) => entry.version).toList(),
      );
}

extension StoredPackageMapper on StoredPackageDto {
  PackageModel toDomain() => PackageModel(
        id: id,
        version: version,
        description: description,
        iconUrl: iconUrl,
        versions: versions
            .map((entry) => PackageVersionModel(version: entry))
            .toList(),
      );
}

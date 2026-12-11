import '../dto/stored_package_dto.dart';

abstract class ILocalPackageDataSource {
  Future<void> savePage(
      String query, int skip, int take, List<StoredPackageDto> packages);
  Future<List<StoredPackageDto>?> readPages(String query, int skip, int take);

  Future<void> saveDetail(StoredPackageDto package);
  Future<StoredPackageDto?> readDetail(String id);

  Future<List<StoredPackageDto>> readFavorites();
  Future<void> saveFavorites(List<StoredPackageDto> packages);
}

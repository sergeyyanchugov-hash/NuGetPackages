import 'dart:developer' as developer;

import '../../../common/network/load_exception.dart';
import '../domain/i_package_repository.dart';
import 'data_sources/i_local_package_data_source.dart';
import 'data_sources/i_package_data_source.dart';
import 'dto/stored_package_dto.dart';
import 'mappers/package_mapper.dart';
import 'mappers/stored_package_mapper.dart';

class PackageRepository implements IPackageRepository {
  final IPackageDataSource _network;
  final ILocalPackageDataSource _local;
  int _catalogRevision = 0;

  PackageRepository(this._network, this._local);

  @override
  Future<PackagePage> getPackages(String query,
      {int skip = 0, int take = 20}) async {
    final revision = skip == 0 ? ++_catalogRevision : _catalogRevision;
    try {
      final response =
          await _network.searchPackages(query: query, skip: skip, take: take);
      final packages = response.data.map((dto) => dto.toDomain()).toList();
      if (revision == _catalogRevision) {
        await _save(() => _local.savePage(
              query,
              skip,
              take,
              packages.map((package) => package.toStoredDto()).toList(),
            ));
      }
      return (
        packages: packages,
        fromCache: false,
        hasMore: packages.length >= take
      );
    } on NetworkException {
      final stored = await _local.readPages(query, skip, take);
      if (stored == null) rethrow;
      final seen = <String>{};
      return (
        packages: stored
            .where((dto) => seen.add(dto.id.toLowerCase()))
            .map((dto) => dto.toDomain())
            .toList(),
        fromCache: true,
        hasMore: false,
      );
    }
  }

  @override
  Future<PackageDetail> getPackageDetail(String id) async {
    try {
      final response = await _network.getPackageDetail(id);
      if (response.data.isEmpty) return (package: null, fromCache: false);
      final package = response.data.first.toDomain();
      await _save(() => _local.saveDetail(package.toStoredDto()));
      return (package: package, fromCache: false);
    } on NetworkException {
      final stored = await _local.readDetail(id) ?? await _readFavorite(id);
      if (stored == null) rethrow;
      return (package: stored.toDomain(), fromCache: true);
    }
  }

  Future<StoredPackageDto?> _readFavorite(String id) async {
    try {
      final favorites = await _local.readFavorites();
      return favorites
          .where((package) => package.id.toLowerCase() == id.toLowerCase())
          .firstOrNull;
    } catch (_) {
      return null;
    }
  }

  Future<void> _save(Future<void> Function() save) async {
    try {
      await save();
    } catch (error, stackTrace) {
      developer.log('Could not update package cache',
          error: error, stackTrace: stackTrace);
    }
  }
}

import 'dart:convert';

import '../../../common/platform/export_result.dart';
import '../../../common/platform/file_export.dart';
import '../domain/package_model.dart';
import 'data_sources/i_local_package_data_source.dart';
import 'mappers/stored_package_mapper.dart';

class FavoritesRepository {
  final ILocalPackageDataSource _local;

  FavoritesRepository(this._local);

  Future<List<PackageModel>> load() async =>
      (await _local.readFavorites()).map((dto) => dto.toDomain()).toList();

  Future<void> save(List<PackageModel> packages) => _local
      .saveFavorites(packages.map((package) => package.toStoredDto()).toList());

  Future<ExportResult> export(List<PackageModel> packages) {
    final records =
        packages.map((package) => package.toStoredDto().toJson()).toList();
    const encoder = JsonEncoder.withIndent('  ');
    return exportFile('nuget-favorites.json', '${encoder.convert(records)}\n');
  }
}

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/stored_package_dto.dart';
import 'i_local_package_data_source.dart';

class LocalPackageDataSource implements ILocalPackageDataSource {
  static const _pagesKey = 'packages.pages';
  static const _detailsKey = 'packages.details';
  static const _favoritesKey = 'packages.favorites';
  static const _retainedQueries = 8;
  static const _retainedDetails = 32;

  final SharedPreferencesAsync _preferences;
  Future<void> _pendingCacheWrite = Future.value();

  LocalPackageDataSource(this._preferences);

  Future<Object?> _readJson(String key) async {
    final raw = await _preferences.getString(key);
    return raw == null ? null : jsonDecode(raw);
  }

  Future<Map<String, dynamic>> _readMap(String key) async {
    try {
      return (await _readJson(key) as Map<String, dynamic>?) ?? {};
    } catch (_) {
      return {};
    }
  }

  List<StoredPackageDto> _decodePackages(Object? json) => (json as List)
      .map((item) => StoredPackageDto.fromJson(item as Map<String, dynamic>))
      .toList();

  // Page and detail updates both read and rewrite their respective JSON maps.
  Future<void> _writeCache(Future<void> Function() update) {
    final write = _pendingCacheWrite.then((_) => update());
    _pendingCacheWrite = write.then<void>((_) {}, onError: (Object _) {});
    return write;
  }

  String _pageGroup(String query, int take) => jsonEncode([query.trim(), take]);

  @override
  Future<void> savePage(
    String query,
    int skip,
    int take,
    List<StoredPackageDto> packages,
  ) =>
      _writeCache(() async {
        final cache = await _readMap(_pagesKey);
        final group = _pageGroup(query, take);
        final previousPages = cache.remove(group);
        final pages = previousPages is Map<String, dynamic>
            ? previousPages
            : <String, dynamic>{};
        pages['$skip'] = packages.map((package) => package.toJson()).toList();
        if (packages.length < take) {
          pages.removeWhere((offset, _) => (int.tryParse(offset) ?? 0) > skip);
        }
        cache[group] = pages;
        if (cache.length > _retainedQueries) {
          final defaultGroup = _pageGroup('', take);
          cache.remove(cache.keys.firstWhere((key) => key != defaultGroup));
        }
        await _preferences.setString(_pagesKey, jsonEncode(cache));
      });

  @override
  Future<List<StoredPackageDto>?> readPages(
      String query, int skip, int take) async {
    if (take <= 0) return null;
    try {
      final cache = await _readMap(_pagesKey);
      final pages = cache[_pageGroup(query, take)] as Map<String, dynamic>?;
      if (pages == null || !pages.containsKey('$skip')) return null;
      final packages = <StoredPackageDto>[];
      for (var offset = skip; pages.containsKey('$offset'); offset += take) {
        final page = _decodePackages(pages['$offset']);
        packages.addAll(page);
        if (page.length < take) break;
      }
      return packages;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveDetail(StoredPackageDto package) => _writeCache(() async {
        final cache = await _readMap(_detailsKey);
        final id = package.id.toLowerCase();
        cache.remove(id);
        cache[id] = package.toJson();
        if (cache.length > _retainedDetails) cache.remove(cache.keys.first);
        await _preferences.setString(_detailsKey, jsonEncode(cache));
      });

  @override
  Future<StoredPackageDto?> readDetail(String id) async {
    try {
      final cache = await _readMap(_detailsKey);
      final entry = cache[id.toLowerCase()] as Map<String, dynamic>?;
      return entry == null ? null : StoredPackageDto.fromJson(entry);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<StoredPackageDto>> readFavorites() async {
    try {
      final json = await _readJson(_favoritesKey);
      return json == null ? [] : _decodePackages(json);
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  @override
  Future<void> saveFavorites(List<StoredPackageDto> packages) =>
      _preferences.setString(
        _favoritesKey,
        jsonEncode(packages.map((package) => package.toJson()).toList()),
      );
}

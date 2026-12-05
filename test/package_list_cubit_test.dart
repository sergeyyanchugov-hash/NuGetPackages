import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nuget_packages/features/package/domain/i_package_repository.dart';
import 'package:nuget_packages/features/package/domain/package_model.dart';
import 'package:nuget_packages/features/package/presentation/bloc/list/package_list_cubit.dart';
import 'package:nuget_packages/features/package/presentation/bloc/list/package_list_state.dart';

void main() {
  test('an old page cannot replace refreshed results for the same query',
      () async {
    final repository = _PackageRepository();
    final cubit = PackageListCubit(repository);
    addTearDown(cubit.close);

    final initialLoad = cubit.fetchPackages('json');
    repository.requests[0].complete(List.generate(
      20,
      (index) => PackageModel(id: 'old-$index', version: '1.0.0'),
    ));
    await initialLoad;

    final nextPage = cubit.loadMorePackages();
    final reload = cubit.fetchPackages('json');
    const refreshed = PackageModel(id: 'refreshed', version: '1.0.0');
    repository.requests[2].complete([refreshed]);
    await reload;

    repository.requests[1].complete([
      const PackageModel(id: 'stale', version: '1.0.0'),
    ]);
    await nextPage;

    expect((cubit.state as PackageListLoaded).packages, [refreshed]);
  });
}

class _PackageRepository implements IPackageRepository {
  final requests = <Completer<List<PackageModel>>>[];

  @override
  Future<PackagePage> getPackages(
    String query, {
    int skip = 0,
    int take = 20,
  }) async {
    final request = Completer<List<PackageModel>>();
    requests.add(request);
    final packages = await request.future;
    return (
      packages: packages,
      fromCache: false,
      hasMore: packages.length >= take
    );
  }

  @override
  Future<PackageDetail> getPackageDetail(String id) async =>
      (package: null, fromCache: false);
}

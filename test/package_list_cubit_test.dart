import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nuget_packages/common/network/load_exception.dart';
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

  test('a failed page keeps existing results and can be retried', () async {
    final repository = _PackageRepository();
    final cubit = PackageListCubit(repository);
    addTearDown(cubit.close);

    final initial = List.generate(
      20,
      (index) => PackageModel(id: 'package-$index', version: '1.0.0'),
    );
    final firstPage = cubit.fetchPackages();
    repository.requests[0].complete(initial);
    await firstPage;

    const error = ServerException(503);
    final failedPage = cubit.loadMorePackages();
    repository.requests[1].completeError(error);
    await failedPage;
    final failedState = cubit.state as PackageListLoaded;
    expect(failedState.packages, initial);
    expect(failedState.paginationError, same(error));
    expect(failedState.isLoadingMore, isFalse);

    await cubit.loadMorePackages();
    expect(repository.offsets, [0, 20]);

    const next = PackageModel(id: 'next', version: '1.0.0');
    final retry = cubit.loadMorePackages(retry: true);
    expect(repository.offsets, [0, 20, 20]);
    repository.requests[2].complete([next]);
    await retry;

    final loaded = cubit.state as PackageListLoaded;
    expect(loaded.packages, [...initial, next]);
    expect(loaded.paginationError, isNull);
  });
}

class _PackageRepository implements IPackageRepository {
  final offsets = <int>[];
  final requests = <Completer<List<PackageModel>>>[];

  @override
  Future<PackagePage> getPackages(
    String query, {
    int skip = 0,
    int take = 20,
  }) async {
    final request = Completer<List<PackageModel>>();
    offsets.add(skip);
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

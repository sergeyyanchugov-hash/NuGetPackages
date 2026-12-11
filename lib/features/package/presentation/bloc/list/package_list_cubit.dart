import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../common/network/load_exception.dart';
import '../../../domain/i_package_repository.dart';
import 'package_list_state.dart';

class PackageListCubit extends Cubit<PackageListState> {
  final IPackageRepository _repository;
  int _searchRevision = 0;
  int _nextOffset = 0;
  static const int _pageSize = 20;

  PackageListCubit(this._repository) : super(PackageListLoading());

  Future<void> fetchPackages([String query = '']) async {
    if (isClosed) return;
    final revision = ++_searchRevision;
    emit(PackageListLoading());
    try {
      final (:packages, :fromCache, :hasMore) =
          await _repository.getPackages(query, skip: 0, take: _pageSize);
      if (isClosed || _searchRevision != revision) return;
      _nextOffset = packages.length;
      if (packages.isEmpty) {
        emit(PackageListEmpty(query, fromCache: fromCache));
      } else {
        emit(PackageListLoaded(
          packages,
          query,
          hasMore: hasMore,
          fromCache: fromCache,
        ));
      }
    } on LoadException catch (e) {
      if (!isClosed && _searchRevision == revision) {
        emit(PackageListError(e));
      }
    } catch (e) {
      if (!isClosed && _searchRevision == revision) {
        emit(PackageListError(UnknownLoadException(e.toString())));
      }
    }
  }

  Future<void> loadMorePackages({bool retry = false}) async {
    final currentState = state;
    if (currentState is! PackageListLoaded ||
        currentState.isLoadingMore ||
        !currentState.hasMore ||
        (currentState.paginationError != null && !retry)) {
      return;
    }

    final revision = _searchRevision;
    final query = currentState.query;
    emit(currentState.withPagination(isLoadingMore: true));

    try {
      final (packages: nextPackages, :fromCache, :hasMore) =
          await _repository.getPackages(
        query,
        skip: _nextOffset,
        take: _pageSize,
      );

      if (isClosed || _searchRevision != revision) return;

      _nextOffset += nextPackages.length;
      if (nextPackages.isEmpty) {
        emit(currentState.withPagination(hasMore: false));
      } else {
        final existingIds = currentState.packages.map((p) => p.id).toSet();
        final filteredNext =
            nextPackages.where((p) => !existingIds.contains(p.id)).toList();

        emit(PackageListLoaded(
          [...currentState.packages, ...filteredNext],
          query,
          hasMore: hasMore,
          fromCache: fromCache,
          isLoadingMore: false,
        ));
      }
    } catch (error) {
      if (!isClosed && _searchRevision == revision) {
        final exception = error is LoadException
            ? error
            : UnknownLoadException(error.toString());
        emit(currentState.withPagination(paginationError: exception));
      }
    }
  }

  Future<void> clearSearch() async {
    await fetchPackages('');
  }
}

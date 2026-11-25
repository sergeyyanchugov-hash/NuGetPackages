import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../common/network/load_exception.dart';
import '../../../domain/i_package_repository.dart';
import 'package_list_state.dart';

class PackageListCubit extends Cubit<PackageListState> {
  final IPackageRepository _repository;
  String currentQuery = '';
  static const int _pageSize = 20;

  PackageListCubit(this._repository) : super(PackageListLoading());

  Future<void> fetchPackages([String query = '']) async {
    currentQuery = query;
    if (isClosed) return;
    emit(PackageListLoading());
    try {
      final packages = await _repository.getPackages(query, skip: 0, take: _pageSize);
      if (isClosed || currentQuery != query) return;
      if (packages.isEmpty) {
        emit(PackageListEmpty(query));
      } else {
        emit(PackageListLoaded(
          packages,
          query,
          hasMore: packages.length >= _pageSize,
        ));
      }
    } on LoadException catch (e) {
      if (!isClosed && currentQuery == query) {
        emit(PackageListError(e));
      }
    } catch (e) {
      if (!isClosed && currentQuery == query) {
        emit(PackageListError(UnknownLoadException(e.toString())));
      }
    }
  }

  Future<void> loadMorePackages() async {
    final currentState = state;
    if (currentState is! PackageListLoaded || currentState.isLoadingMore || !currentState.hasMore) {
      return;
    }

    final queryBefore = currentQuery;
    emit(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPackages = await _repository.getPackages(
        queryBefore,
        skip: currentState.packages.length,
        take: _pageSize,
      );

      if (isClosed || currentQuery != queryBefore) return;

      if (nextPackages.isEmpty) {
        emit(currentState.copyWith(hasMore: false, isLoadingMore: false));
      } else {
        final existingIds = currentState.packages.map((p) => p.id).toSet();
        final filteredNext = nextPackages.where((p) => !existingIds.contains(p.id)).toList();

        emit(PackageListLoaded(
          [...currentState.packages, ...filteredNext],
          queryBefore,
          hasMore: nextPackages.length >= _pageSize,
          isLoadingMore: false,
        ));
      }
    } on LoadException {
      if (!isClosed && currentQuery == queryBefore) {
        emit(currentState.copyWith(isLoadingMore: false));
      }
    } catch (_) {
      if (!isClosed && currentQuery == queryBefore) {
        emit(currentState.copyWith(isLoadingMore: false));
      }
    }
  }

  Future<void> clearSearch() async {
    await fetchPackages('');
  }
}

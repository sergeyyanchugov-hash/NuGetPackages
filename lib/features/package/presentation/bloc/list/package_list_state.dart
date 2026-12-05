import 'package:equatable/equatable.dart';

import '../../../../../common/network/load_exception.dart';
import '../../../domain/package_model.dart';

sealed class PackageListState extends Equatable {
  const PackageListState();

  @override
  List<Object?> get props => [];
}

final class PackageListLoading extends PackageListState {}

final class PackageListLoaded extends PackageListState {
  final List<PackageModel> packages;
  final String query;
  final bool hasMore;
  final bool isLoadingMore;
  final bool fromCache;
  final LoadException? paginationError;

  const PackageListLoaded(
    this.packages,
    this.query, {
    this.hasMore = true,
    this.isLoadingMore = false,
    this.fromCache = false,
    this.paginationError,
  });

  PackageListLoaded withPagination({
    bool? hasMore,
    bool isLoadingMore = false,
    LoadException? paginationError,
  }) {
    return PackageListLoaded(
      packages,
      query,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore,
      paginationError: paginationError,
      fromCache: fromCache,
    );
  }

  @override
  List<Object?> get props => [
    packages,
    query,
    hasMore,
    isLoadingMore,
    fromCache,
    paginationError,
  ];
}

final class PackageListEmpty extends PackageListState {
  final String query;

  final bool fromCache;

  const PackageListEmpty(this.query, {this.fromCache = false});

  @override
  List<Object?> get props => [query, fromCache];
}

final class PackageListError extends PackageListState {
  final LoadException exception;

  const PackageListError(this.exception);

  @override
  List<Object?> get props => [exception];
}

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

  const PackageListLoaded(
    this.packages,
    this.query, {
    this.hasMore = true,
    this.isLoadingMore = false,
    this.fromCache = false,
  });

  PackageListLoaded copyWith({
    List<PackageModel>? packages,
    String? query,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return PackageListLoaded(
      packages ?? this.packages,
      query ?? this.query,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      fromCache: fromCache,
    );
  }

  @override
  List<Object?> get props =>
      [packages, query, hasMore, isLoadingMore, fromCache];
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

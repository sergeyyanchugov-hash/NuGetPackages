import 'package:equatable/equatable.dart';
import '../../../../../common/network/load_exception.dart';
import '../../../domain/package_model.dart';

sealed class PackageDetailState extends Equatable {
  const PackageDetailState();

  @override
  List<Object?> get props => [];
}

final class PackageDetailLoading extends PackageDetailState {}

final class PackageDetailLoaded extends PackageDetailState {
  final PackageModel package;

  final bool fromCache;

  const PackageDetailLoaded(this.package, {this.fromCache = false});

  @override
  List<Object?> get props => [package, fromCache];
}

final class PackageDetailNotFound extends PackageDetailState {
  const PackageDetailNotFound();
}

final class PackageDetailError extends PackageDetailState {
  final LoadException exception;

  const PackageDetailError(this.exception);

  @override
  List<Object?> get props => [exception];
}

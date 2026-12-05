import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../common/platform/export_result.dart';
import '../../../data/favorites_repository.dart';
import '../../../domain/package_model.dart';

sealed class FavoritesState {
  const FavoritesState();
}

final class FavoritesLoading extends FavoritesState {
  const FavoritesLoading();
}

final class FavoritesError extends FavoritesState {
  const FavoritesError();
}

final class FavoritesLoaded extends FavoritesState {
  final List<PackageModel> packages;
  final bool saving;

  const FavoritesLoaded(this.packages, {this.saving = false});

  bool contains(String id) =>
      packages.any((package) => package.id.toLowerCase() == id.toLowerCase());
}

class FavoritesCubit extends Cubit<FavoritesState> {
  final FavoritesRepository _repository;

  FavoritesCubit(this._repository) : super(const FavoritesLoading());

  Future<void> load() async {
    emit(const FavoritesLoading());
    try {
      final packages = await _repository.load();
      if (!isClosed) emit(FavoritesLoaded(List.unmodifiable(packages)));
    } catch (_) {
      if (!isClosed) emit(const FavoritesError());
    }
  }

  Future<bool> toggle(PackageModel package) async {
    final current = state;
    if (current is! FavoritesLoaded || current.saving) return false;
    final id = package.id.toLowerCase();
    final Iterable<PackageModel> updated = current.contains(id)
        ? current.packages.where((entry) => entry.id.toLowerCase() != id)
        : [...current.packages, package];
    final packages = List<PackageModel>.unmodifiable(updated);
    emit(FavoritesLoaded(current.packages, saving: true));
    try {
      await _repository.save(packages);
      if (!isClosed) emit(FavoritesLoaded(packages));
      return true;
    } catch (_) {
      if (!isClosed) emit(current);
      return false;
    }
  }

  Future<ExportResult> export() async {
    final current = state;
    if (current is! FavoritesLoaded) return const ExportFailed();
    return _repository.export(current.packages);
  }
}

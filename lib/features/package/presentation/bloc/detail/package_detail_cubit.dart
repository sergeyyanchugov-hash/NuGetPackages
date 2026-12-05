import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../common/network/load_exception.dart';
import '../../../domain/i_package_repository.dart';
import 'package_detail_state.dart';

class PackageDetailCubit extends Cubit<PackageDetailState> {
  final IPackageRepository _repository;

  PackageDetailCubit(this._repository) : super(PackageDetailLoading());

  Future<void> fetchPackageDetail(String id) async {
    if (isClosed) return;
    emit(PackageDetailLoading());
    try {
      final (package: pkg, :fromCache) = await _repository.getPackageDetail(id);
      if (isClosed) return;
      if (pkg != null) {
        emit(PackageDetailLoaded(pkg, fromCache: fromCache));
      } else {
        emit(const PackageDetailNotFound());
      }
    } on LoadException catch (e) {
      if (!isClosed) {
        emit(PackageDetailError(e));
      }
    } catch (e) {
      if (!isClosed) {
        emit(PackageDetailError(UnknownLoadException(e.toString())));
      }
    }
  }
}

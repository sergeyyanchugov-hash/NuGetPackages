import 'package_model.dart';

typedef PackagePage = ({
  List<PackageModel> packages,
  bool fromCache,
  bool hasMore
});
typedef PackageDetail = ({PackageModel? package, bool fromCache});

abstract class IPackageRepository {
  Future<PackagePage> getPackages(String query, {int skip = 0, int take = 20});
  Future<PackageDetail> getPackageDetail(String id);
}

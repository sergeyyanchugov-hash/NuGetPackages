import 'package:json_annotation/json_annotation.dart';

part 'stored_package_dto.g.dart';

@JsonSerializable(createToJson: true)
class StoredPackageDto {
  final String id;
  final String version;
  final String? description;
  final String? iconUrl;
  final List<String> versions;

  const StoredPackageDto({
    required this.id,
    required this.version,
    this.description,
    this.iconUrl,
    this.versions = const [],
  });

  factory StoredPackageDto.fromJson(Map<String, dynamic> json) =>
      _$StoredPackageDtoFromJson(json);

  Map<String, dynamic> toJson() => _$StoredPackageDtoToJson(this);
}

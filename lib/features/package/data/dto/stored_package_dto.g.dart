// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stored_package_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoredPackageDto _$StoredPackageDtoFromJson(Map<String, dynamic> json) =>
    StoredPackageDto(
      id: json['id'] as String,
      version: json['version'] as String,
      description: json['description'] as String?,
      iconUrl: json['iconUrl'] as String?,
      versions: (json['versions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$StoredPackageDtoToJson(StoredPackageDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'version': instance.version,
      'description': instance.description,
      'iconUrl': instance.iconUrl,
      'versions': instance.versions,
    };

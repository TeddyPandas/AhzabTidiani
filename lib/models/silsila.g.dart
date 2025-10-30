// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'silsila.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SilsilaImpl _$$SilsilaImplFromJson(Map<String, dynamic> json) =>
    _$SilsilaImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      ownerId: json['owner_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$SilsilaImplToJson(_$SilsilaImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'owner_id': instance.ownerId,
      'created_at': instance.createdAt.toIso8601String(),
    };

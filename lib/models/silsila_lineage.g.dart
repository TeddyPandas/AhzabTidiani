// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'silsila_lineage.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SilsilaLineageImpl _$$SilsilaLineageImplFromJson(Map<String, dynamic> json) =>
    _$SilsilaLineageImpl(
      silsilaId: json['silsila_id'] as String,
      teacherId: json['teacher_id'] as String,
      studentId: json['student_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$SilsilaLineageImplToJson(
        _$SilsilaLineageImpl instance) =>
    <String, dynamic>{
      'silsila_id': instance.silsilaId,
      'teacher_id': instance.teacherId,
      'student_id': instance.studentId,
      'created_at': instance.createdAt.toIso8601String(),
    };

// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'silsila_lineage.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SilsilaLineage _$SilsilaLineageFromJson(Map<String, dynamic> json) {
  return _SilsilaLineage.fromJson(json);
}

/// @nodoc
mixin _$SilsilaLineage {
  @JsonKey(name: 'silsila_id')
  String get silsilaId => throw _privateConstructorUsedError;
  @JsonKey(name: 'teacher_id')
  String get teacherId => throw _privateConstructorUsedError;
  @JsonKey(name: 'student_id')
  String get studentId => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this SilsilaLineage to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SilsilaLineage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SilsilaLineageCopyWith<SilsilaLineage> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SilsilaLineageCopyWith<$Res> {
  factory $SilsilaLineageCopyWith(
          SilsilaLineage value, $Res Function(SilsilaLineage) then) =
      _$SilsilaLineageCopyWithImpl<$Res, SilsilaLineage>;
  @useResult
  $Res call(
      {@JsonKey(name: 'silsila_id') String silsilaId,
      @JsonKey(name: 'teacher_id') String teacherId,
      @JsonKey(name: 'student_id') String studentId,
      @JsonKey(name: 'created_at') DateTime createdAt});
}

/// @nodoc
class _$SilsilaLineageCopyWithImpl<$Res, $Val extends SilsilaLineage>
    implements $SilsilaLineageCopyWith<$Res> {
  _$SilsilaLineageCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SilsilaLineage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? silsilaId = null,
    Object? teacherId = null,
    Object? studentId = null,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      silsilaId: null == silsilaId
          ? _value.silsilaId
          : silsilaId // ignore: cast_nullable_to_non_nullable
              as String,
      teacherId: null == teacherId
          ? _value.teacherId
          : teacherId // ignore: cast_nullable_to_non_nullable
              as String,
      studentId: null == studentId
          ? _value.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SilsilaLineageImplCopyWith<$Res>
    implements $SilsilaLineageCopyWith<$Res> {
  factory _$$SilsilaLineageImplCopyWith(_$SilsilaLineageImpl value,
          $Res Function(_$SilsilaLineageImpl) then) =
      __$$SilsilaLineageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'silsila_id') String silsilaId,
      @JsonKey(name: 'teacher_id') String teacherId,
      @JsonKey(name: 'student_id') String studentId,
      @JsonKey(name: 'created_at') DateTime createdAt});
}

/// @nodoc
class __$$SilsilaLineageImplCopyWithImpl<$Res>
    extends _$SilsilaLineageCopyWithImpl<$Res, _$SilsilaLineageImpl>
    implements _$$SilsilaLineageImplCopyWith<$Res> {
  __$$SilsilaLineageImplCopyWithImpl(
      _$SilsilaLineageImpl _value, $Res Function(_$SilsilaLineageImpl) _then)
      : super(_value, _then);

  /// Create a copy of SilsilaLineage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? silsilaId = null,
    Object? teacherId = null,
    Object? studentId = null,
    Object? createdAt = null,
  }) {
    return _then(_$SilsilaLineageImpl(
      silsilaId: null == silsilaId
          ? _value.silsilaId
          : silsilaId // ignore: cast_nullable_to_non_nullable
              as String,
      teacherId: null == teacherId
          ? _value.teacherId
          : teacherId // ignore: cast_nullable_to_non_nullable
              as String,
      studentId: null == studentId
          ? _value.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SilsilaLineageImpl implements _SilsilaLineage {
  const _$SilsilaLineageImpl(
      {@JsonKey(name: 'silsila_id') required this.silsilaId,
      @JsonKey(name: 'teacher_id') required this.teacherId,
      @JsonKey(name: 'student_id') required this.studentId,
      @JsonKey(name: 'created_at') required this.createdAt});

  factory _$SilsilaLineageImpl.fromJson(Map<String, dynamic> json) =>
      _$$SilsilaLineageImplFromJson(json);

  @override
  @JsonKey(name: 'silsila_id')
  final String silsilaId;
  @override
  @JsonKey(name: 'teacher_id')
  final String teacherId;
  @override
  @JsonKey(name: 'student_id')
  final String studentId;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @override
  String toString() {
    return 'SilsilaLineage(silsilaId: $silsilaId, teacherId: $teacherId, studentId: $studentId, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SilsilaLineageImpl &&
            (identical(other.silsilaId, silsilaId) ||
                other.silsilaId == silsilaId) &&
            (identical(other.teacherId, teacherId) ||
                other.teacherId == teacherId) &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, silsilaId, teacherId, studentId, createdAt);

  /// Create a copy of SilsilaLineage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SilsilaLineageImplCopyWith<_$SilsilaLineageImpl> get copyWith =>
      __$$SilsilaLineageImplCopyWithImpl<_$SilsilaLineageImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SilsilaLineageImplToJson(
      this,
    );
  }
}

abstract class _SilsilaLineage implements SilsilaLineage {
  const factory _SilsilaLineage(
          {@JsonKey(name: 'silsila_id') required final String silsilaId,
          @JsonKey(name: 'teacher_id') required final String teacherId,
          @JsonKey(name: 'student_id') required final String studentId,
          @JsonKey(name: 'created_at') required final DateTime createdAt}) =
      _$SilsilaLineageImpl;

  factory _SilsilaLineage.fromJson(Map<String, dynamic> json) =
      _$SilsilaLineageImpl.fromJson;

  @override
  @JsonKey(name: 'silsila_id')
  String get silsilaId;
  @override
  @JsonKey(name: 'teacher_id')
  String get teacherId;
  @override
  @JsonKey(name: 'student_id')
  String get studentId;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;

  /// Create a copy of SilsilaLineage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SilsilaLineageImplCopyWith<_$SilsilaLineageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

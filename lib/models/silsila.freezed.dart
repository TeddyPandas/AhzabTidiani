// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'silsila.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Silsila _$SilsilaFromJson(Map<String, dynamic> json) {
  return _Silsila.fromJson(json);
}

/// @nodoc
mixin _$Silsila {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  @JsonKey(name: 'owner_id')
  String get ownerId => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this Silsila to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Silsila
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SilsilaCopyWith<Silsila> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SilsilaCopyWith<$Res> {
  factory $SilsilaCopyWith(Silsila value, $Res Function(Silsila) then) =
      _$SilsilaCopyWithImpl<$Res, Silsila>;
  @useResult
  $Res call(
      {String id,
      String name,
      String? description,
      @JsonKey(name: 'owner_id') String ownerId,
      @JsonKey(name: 'created_at') DateTime createdAt});
}

/// @nodoc
class _$SilsilaCopyWithImpl<$Res, $Val extends Silsila>
    implements $SilsilaCopyWith<$Res> {
  _$SilsilaCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Silsila
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = freezed,
    Object? ownerId = null,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      ownerId: null == ownerId
          ? _value.ownerId
          : ownerId // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SilsilaImplCopyWith<$Res> implements $SilsilaCopyWith<$Res> {
  factory _$$SilsilaImplCopyWith(
          _$SilsilaImpl value, $Res Function(_$SilsilaImpl) then) =
      __$$SilsilaImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String? description,
      @JsonKey(name: 'owner_id') String ownerId,
      @JsonKey(name: 'created_at') DateTime createdAt});
}

/// @nodoc
class __$$SilsilaImplCopyWithImpl<$Res>
    extends _$SilsilaCopyWithImpl<$Res, _$SilsilaImpl>
    implements _$$SilsilaImplCopyWith<$Res> {
  __$$SilsilaImplCopyWithImpl(
      _$SilsilaImpl _value, $Res Function(_$SilsilaImpl) _then)
      : super(_value, _then);

  /// Create a copy of Silsila
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = freezed,
    Object? ownerId = null,
    Object? createdAt = null,
  }) {
    return _then(_$SilsilaImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      ownerId: null == ownerId
          ? _value.ownerId
          : ownerId // ignore: cast_nullable_to_non_nullable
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
class _$SilsilaImpl implements _Silsila {
  const _$SilsilaImpl(
      {required this.id,
      required this.name,
      this.description,
      @JsonKey(name: 'owner_id') required this.ownerId,
      @JsonKey(name: 'created_at') required this.createdAt});

  factory _$SilsilaImpl.fromJson(Map<String, dynamic> json) =>
      _$$SilsilaImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String? description;
  @override
  @JsonKey(name: 'owner_id')
  final String ownerId;
  @override
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @override
  String toString() {
    return 'Silsila(id: $id, name: $name, description: $description, ownerId: $ownerId, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SilsilaImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.ownerId, ownerId) || other.ownerId == ownerId) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, name, description, ownerId, createdAt);

  /// Create a copy of Silsila
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SilsilaImplCopyWith<_$SilsilaImpl> get copyWith =>
      __$$SilsilaImplCopyWithImpl<_$SilsilaImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SilsilaImplToJson(
      this,
    );
  }
}

abstract class _Silsila implements Silsila {
  const factory _Silsila(
          {required final String id,
          required final String name,
          final String? description,
          @JsonKey(name: 'owner_id') required final String ownerId,
          @JsonKey(name: 'created_at') required final DateTime createdAt}) =
      _$SilsilaImpl;

  factory _Silsila.fromJson(Map<String, dynamic> json) = _$SilsilaImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String? get description;
  @override
  @JsonKey(name: 'owner_id')
  String get ownerId;
  @override
  @JsonKey(name: 'created_at')
  DateTime get createdAt;

  /// Create a copy of Silsila
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SilsilaImplCopyWith<_$SilsilaImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

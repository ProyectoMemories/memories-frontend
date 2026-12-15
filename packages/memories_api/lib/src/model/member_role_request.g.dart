// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_role_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MemberRoleRequestRoleEnum _$memberRoleRequestRoleEnum_editor =
    const MemberRoleRequestRoleEnum._('editor');
const MemberRoleRequestRoleEnum _$memberRoleRequestRoleEnum_viewer =
    const MemberRoleRequestRoleEnum._('viewer');

MemberRoleRequestRoleEnum _$memberRoleRequestRoleEnumValueOf(String name) {
  switch (name) {
    case 'editor':
      return _$memberRoleRequestRoleEnum_editor;
    case 'viewer':
      return _$memberRoleRequestRoleEnum_viewer;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MemberRoleRequestRoleEnum> _$memberRoleRequestRoleEnumValues =
    BuiltSet<MemberRoleRequestRoleEnum>(const <MemberRoleRequestRoleEnum>[
  _$memberRoleRequestRoleEnum_editor,
  _$memberRoleRequestRoleEnum_viewer,
]);

Serializer<MemberRoleRequestRoleEnum> _$memberRoleRequestRoleEnumSerializer =
    _$MemberRoleRequestRoleEnumSerializer();

class _$MemberRoleRequestRoleEnumSerializer
    implements PrimitiveSerializer<MemberRoleRequestRoleEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'editor': 'editor',
    'viewer': 'viewer',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'editor': 'editor',
    'viewer': 'viewer',
  };

  @override
  final Iterable<Type> types = const <Type>[MemberRoleRequestRoleEnum];
  @override
  final String wireName = 'MemberRoleRequestRoleEnum';

  @override
  Object serialize(Serializers serializers, MemberRoleRequestRoleEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MemberRoleRequestRoleEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MemberRoleRequestRoleEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$MemberRoleRequest extends MemberRoleRequest {
  @override
  final MemberRoleRequestRoleEnum role;

  factory _$MemberRoleRequest(
          [void Function(MemberRoleRequestBuilder)? updates]) =>
      (MemberRoleRequestBuilder()..update(updates))._build();

  _$MemberRoleRequest._({required this.role}) : super._();
  @override
  MemberRoleRequest rebuild(void Function(MemberRoleRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MemberRoleRequestBuilder toBuilder() =>
      MemberRoleRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MemberRoleRequest && role == other.role;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MemberRoleRequest')
          ..add('role', role))
        .toString();
  }
}

class MemberRoleRequestBuilder
    implements Builder<MemberRoleRequest, MemberRoleRequestBuilder> {
  _$MemberRoleRequest? _$v;

  MemberRoleRequestRoleEnum? _role;
  MemberRoleRequestRoleEnum? get role => _$this._role;
  set role(MemberRoleRequestRoleEnum? role) => _$this._role = role;

  MemberRoleRequestBuilder() {
    MemberRoleRequest._defaults(this);
  }

  MemberRoleRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _role = $v.role;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MemberRoleRequest other) {
    _$v = other as _$MemberRoleRequest;
  }

  @override
  void update(void Function(MemberRoleRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MemberRoleRequest build() => _build();

  _$MemberRoleRequest _build() {
    final _$result = _$v ??
        _$MemberRoleRequest._(
          role: BuiltValueNullFieldError.checkNotNull(
              role, r'MemberRoleRequest', 'role'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

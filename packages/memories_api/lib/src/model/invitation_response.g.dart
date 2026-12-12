// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$InvitationResponse extends InvitationResponse {
  @override
  final String id;
  @override
  final String email;
  @override
  final AlbumRole role;
  @override
  final DateTime createdAt;
  @override
  final DateTime expiresAt;

  factory _$InvitationResponse(
          [void Function(InvitationResponseBuilder)? updates]) =>
      (InvitationResponseBuilder()..update(updates))._build();

  _$InvitationResponse._(
      {required this.id,
      required this.email,
      required this.role,
      required this.createdAt,
      required this.expiresAt})
      : super._();
  @override
  InvitationResponse rebuild(
          void Function(InvitationResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InvitationResponseBuilder toBuilder() =>
      InvitationResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InvitationResponse &&
        id == other.id &&
        email == other.email &&
        role == other.role &&
        createdAt == other.createdAt &&
        expiresAt == other.expiresAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InvitationResponse')
          ..add('id', id)
          ..add('email', email)
          ..add('role', role)
          ..add('createdAt', createdAt)
          ..add('expiresAt', expiresAt))
        .toString();
  }
}

class InvitationResponseBuilder
    implements Builder<InvitationResponse, InvitationResponseBuilder> {
  _$InvitationResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  AlbumRole? _role;
  AlbumRole? get role => _$this._role;
  set role(AlbumRole? role) => _$this._role = role;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _expiresAt;
  DateTime? get expiresAt => _$this._expiresAt;
  set expiresAt(DateTime? expiresAt) => _$this._expiresAt = expiresAt;

  InvitationResponseBuilder() {
    InvitationResponse._defaults(this);
  }

  InvitationResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _email = $v.email;
      _role = $v.role;
      _createdAt = $v.createdAt;
      _expiresAt = $v.expiresAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InvitationResponse other) {
    _$v = other as _$InvitationResponse;
  }

  @override
  void update(void Function(InvitationResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InvitationResponse build() => _build();

  _$InvitationResponse _build() {
    final _$result = _$v ??
        _$InvitationResponse._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'InvitationResponse', 'id'),
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'InvitationResponse', 'email'),
          role: BuiltValueNullFieldError.checkNotNull(
              role, r'InvitationResponse', 'role'),
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'InvitationResponse', 'createdAt'),
          expiresAt: BuiltValueNullFieldError.checkNotNull(
              expiresAt, r'InvitationResponse', 'expiresAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

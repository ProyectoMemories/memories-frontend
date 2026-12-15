// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MemberResponse extends MemberResponse {
  @override
  final String userId;
  @override
  final String firstName;
  @override
  final String paternalSurname;
  @override
  final String username;
  @override
  final AlbumRole role;

  factory _$MemberResponse([void Function(MemberResponseBuilder)? updates]) =>
      (MemberResponseBuilder()..update(updates))._build();

  _$MemberResponse._(
      {required this.userId,
      required this.firstName,
      required this.paternalSurname,
      required this.username,
      required this.role})
      : super._();
  @override
  MemberResponse rebuild(void Function(MemberResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MemberResponseBuilder toBuilder() => MemberResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MemberResponse &&
        userId == other.userId &&
        firstName == other.firstName &&
        paternalSurname == other.paternalSurname &&
        username == other.username &&
        role == other.role;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, userId.hashCode);
    _$hash = $jc(_$hash, firstName.hashCode);
    _$hash = $jc(_$hash, paternalSurname.hashCode);
    _$hash = $jc(_$hash, username.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MemberResponse')
          ..add('userId', userId)
          ..add('firstName', firstName)
          ..add('paternalSurname', paternalSurname)
          ..add('username', username)
          ..add('role', role))
        .toString();
  }
}

class MemberResponseBuilder
    implements Builder<MemberResponse, MemberResponseBuilder> {
  _$MemberResponse? _$v;

  String? _userId;
  String? get userId => _$this._userId;
  set userId(String? userId) => _$this._userId = userId;

  String? _firstName;
  String? get firstName => _$this._firstName;
  set firstName(String? firstName) => _$this._firstName = firstName;

  String? _paternalSurname;
  String? get paternalSurname => _$this._paternalSurname;
  set paternalSurname(String? paternalSurname) =>
      _$this._paternalSurname = paternalSurname;

  String? _username;
  String? get username => _$this._username;
  set username(String? username) => _$this._username = username;

  AlbumRole? _role;
  AlbumRole? get role => _$this._role;
  set role(AlbumRole? role) => _$this._role = role;

  MemberResponseBuilder() {
    MemberResponse._defaults(this);
  }

  MemberResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _userId = $v.userId;
      _firstName = $v.firstName;
      _paternalSurname = $v.paternalSurname;
      _username = $v.username;
      _role = $v.role;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MemberResponse other) {
    _$v = other as _$MemberResponse;
  }

  @override
  void update(void Function(MemberResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MemberResponse build() => _build();

  _$MemberResponse _build() {
    final _$result = _$v ??
        _$MemberResponse._(
          userId: BuiltValueNullFieldError.checkNotNull(
              userId, r'MemberResponse', 'userId'),
          firstName: BuiltValueNullFieldError.checkNotNull(
              firstName, r'MemberResponse', 'firstName'),
          paternalSurname: BuiltValueNullFieldError.checkNotNull(
              paternalSurname, r'MemberResponse', 'paternalSurname'),
          username: BuiltValueNullFieldError.checkNotNull(
              username, r'MemberResponse', 'username'),
          role: BuiltValueNullFieldError.checkNotNull(
              role, r'MemberResponse', 'role'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

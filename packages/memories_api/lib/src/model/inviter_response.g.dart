// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inviter_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$InviterResponse extends InviterResponse {
  @override
  final String firstName;
  @override
  final String paternalSurname;
  @override
  final String username;

  factory _$InviterResponse([void Function(InviterResponseBuilder)? updates]) =>
      (InviterResponseBuilder()..update(updates))._build();

  _$InviterResponse._(
      {required this.firstName,
      required this.paternalSurname,
      required this.username})
      : super._();
  @override
  InviterResponse rebuild(void Function(InviterResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InviterResponseBuilder toBuilder() => InviterResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InviterResponse &&
        firstName == other.firstName &&
        paternalSurname == other.paternalSurname &&
        username == other.username;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, firstName.hashCode);
    _$hash = $jc(_$hash, paternalSurname.hashCode);
    _$hash = $jc(_$hash, username.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InviterResponse')
          ..add('firstName', firstName)
          ..add('paternalSurname', paternalSurname)
          ..add('username', username))
        .toString();
  }
}

class InviterResponseBuilder
    implements Builder<InviterResponse, InviterResponseBuilder> {
  _$InviterResponse? _$v;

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

  InviterResponseBuilder() {
    InviterResponse._defaults(this);
  }

  InviterResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _firstName = $v.firstName;
      _paternalSurname = $v.paternalSurname;
      _username = $v.username;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InviterResponse other) {
    _$v = other as _$InviterResponse;
  }

  @override
  void update(void Function(InviterResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InviterResponse build() => _build();

  _$InviterResponse _build() {
    final _$result = _$v ??
        _$InviterResponse._(
          firstName: BuiltValueNullFieldError.checkNotNull(
              firstName, r'InviterResponse', 'firstName'),
          paternalSurname: BuiltValueNullFieldError.checkNotNull(
              paternalSurname, r'InviterResponse', 'paternalSurname'),
          username: BuiltValueNullFieldError.checkNotNull(
              username, r'InviterResponse', 'username'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

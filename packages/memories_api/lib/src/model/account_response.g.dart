// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AccountResponse extends AccountResponse {
  @override
  final String id;
  @override
  final String username;
  @override
  final String email;
  @override
  final String firstName;
  @override
  final String paternalSurname;
  @override
  final String? maternalSurname;
  @override
  final AccountStatus status;
  @override
  final bool isSuperuser;
  @override
  final DateTime createdAt;

  factory _$AccountResponse([void Function(AccountResponseBuilder)? updates]) =>
      (AccountResponseBuilder()..update(updates))._build();

  _$AccountResponse._(
      {required this.id,
      required this.username,
      required this.email,
      required this.firstName,
      required this.paternalSurname,
      this.maternalSurname,
      required this.status,
      required this.isSuperuser,
      required this.createdAt})
      : super._();
  @override
  AccountResponse rebuild(void Function(AccountResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AccountResponseBuilder toBuilder() => AccountResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AccountResponse &&
        id == other.id &&
        username == other.username &&
        email == other.email &&
        firstName == other.firstName &&
        paternalSurname == other.paternalSurname &&
        maternalSurname == other.maternalSurname &&
        status == other.status &&
        isSuperuser == other.isSuperuser &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, username.hashCode);
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, firstName.hashCode);
    _$hash = $jc(_$hash, paternalSurname.hashCode);
    _$hash = $jc(_$hash, maternalSurname.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, isSuperuser.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AccountResponse')
          ..add('id', id)
          ..add('username', username)
          ..add('email', email)
          ..add('firstName', firstName)
          ..add('paternalSurname', paternalSurname)
          ..add('maternalSurname', maternalSurname)
          ..add('status', status)
          ..add('isSuperuser', isSuperuser)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class AccountResponseBuilder
    implements Builder<AccountResponse, AccountResponseBuilder> {
  _$AccountResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _username;
  String? get username => _$this._username;
  set username(String? username) => _$this._username = username;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  String? _firstName;
  String? get firstName => _$this._firstName;
  set firstName(String? firstName) => _$this._firstName = firstName;

  String? _paternalSurname;
  String? get paternalSurname => _$this._paternalSurname;
  set paternalSurname(String? paternalSurname) =>
      _$this._paternalSurname = paternalSurname;

  String? _maternalSurname;
  String? get maternalSurname => _$this._maternalSurname;
  set maternalSurname(String? maternalSurname) =>
      _$this._maternalSurname = maternalSurname;

  AccountStatus? _status;
  AccountStatus? get status => _$this._status;
  set status(AccountStatus? status) => _$this._status = status;

  bool? _isSuperuser;
  bool? get isSuperuser => _$this._isSuperuser;
  set isSuperuser(bool? isSuperuser) => _$this._isSuperuser = isSuperuser;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  AccountResponseBuilder() {
    AccountResponse._defaults(this);
  }

  AccountResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _username = $v.username;
      _email = $v.email;
      _firstName = $v.firstName;
      _paternalSurname = $v.paternalSurname;
      _maternalSurname = $v.maternalSurname;
      _status = $v.status;
      _isSuperuser = $v.isSuperuser;
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AccountResponse other) {
    _$v = other as _$AccountResponse;
  }

  @override
  void update(void Function(AccountResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AccountResponse build() => _build();

  _$AccountResponse _build() {
    final _$result = _$v ??
        _$AccountResponse._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'AccountResponse', 'id'),
          username: BuiltValueNullFieldError.checkNotNull(
              username, r'AccountResponse', 'username'),
          email: BuiltValueNullFieldError.checkNotNull(
              email, r'AccountResponse', 'email'),
          firstName: BuiltValueNullFieldError.checkNotNull(
              firstName, r'AccountResponse', 'firstName'),
          paternalSurname: BuiltValueNullFieldError.checkNotNull(
              paternalSurname, r'AccountResponse', 'paternalSurname'),
          maternalSurname: maternalSurname,
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'AccountResponse', 'status'),
          isSuperuser: BuiltValueNullFieldError.checkNotNull(
              isSuperuser, r'AccountResponse', 'isSuperuser'),
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'AccountResponse', 'createdAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

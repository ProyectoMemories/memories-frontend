// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'description_author_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DescriptionAuthorResponse extends DescriptionAuthorResponse {
  @override
  final String firstName;
  @override
  final String paternalSurname;
  @override
  final String username;

  factory _$DescriptionAuthorResponse(
          [void Function(DescriptionAuthorResponseBuilder)? updates]) =>
      (DescriptionAuthorResponseBuilder()..update(updates))._build();

  _$DescriptionAuthorResponse._(
      {required this.firstName,
      required this.paternalSurname,
      required this.username})
      : super._();
  @override
  DescriptionAuthorResponse rebuild(
          void Function(DescriptionAuthorResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DescriptionAuthorResponseBuilder toBuilder() =>
      DescriptionAuthorResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DescriptionAuthorResponse &&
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
    return (newBuiltValueToStringHelper(r'DescriptionAuthorResponse')
          ..add('firstName', firstName)
          ..add('paternalSurname', paternalSurname)
          ..add('username', username))
        .toString();
  }
}

class DescriptionAuthorResponseBuilder
    implements
        Builder<DescriptionAuthorResponse, DescriptionAuthorResponseBuilder> {
  _$DescriptionAuthorResponse? _$v;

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

  DescriptionAuthorResponseBuilder() {
    DescriptionAuthorResponse._defaults(this);
  }

  DescriptionAuthorResponseBuilder get _$this {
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
  void replace(DescriptionAuthorResponse other) {
    _$v = other as _$DescriptionAuthorResponse;
  }

  @override
  void update(void Function(DescriptionAuthorResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DescriptionAuthorResponse build() => _build();

  _$DescriptionAuthorResponse _build() {
    final _$result = _$v ??
        _$DescriptionAuthorResponse._(
          firstName: BuiltValueNullFieldError.checkNotNull(
              firstName, r'DescriptionAuthorResponse', 'firstName'),
          paternalSurname: BuiltValueNullFieldError.checkNotNull(
              paternalSurname, r'DescriptionAuthorResponse', 'paternalSurname'),
          username: BuiltValueNullFieldError.checkNotNull(
              username, r'DescriptionAuthorResponse', 'username'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

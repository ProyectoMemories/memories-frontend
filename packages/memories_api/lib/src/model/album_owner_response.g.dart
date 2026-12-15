// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_owner_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumOwnerResponse extends AlbumOwnerResponse {
  @override
  final String firstName;
  @override
  final String paternalSurname;
  @override
  final String username;

  factory _$AlbumOwnerResponse(
          [void Function(AlbumOwnerResponseBuilder)? updates]) =>
      (AlbumOwnerResponseBuilder()..update(updates))._build();

  _$AlbumOwnerResponse._(
      {required this.firstName,
      required this.paternalSurname,
      required this.username})
      : super._();
  @override
  AlbumOwnerResponse rebuild(
          void Function(AlbumOwnerResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumOwnerResponseBuilder toBuilder() =>
      AlbumOwnerResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumOwnerResponse &&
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
    return (newBuiltValueToStringHelper(r'AlbumOwnerResponse')
          ..add('firstName', firstName)
          ..add('paternalSurname', paternalSurname)
          ..add('username', username))
        .toString();
  }
}

class AlbumOwnerResponseBuilder
    implements Builder<AlbumOwnerResponse, AlbumOwnerResponseBuilder> {
  _$AlbumOwnerResponse? _$v;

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

  AlbumOwnerResponseBuilder() {
    AlbumOwnerResponse._defaults(this);
  }

  AlbumOwnerResponseBuilder get _$this {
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
  void replace(AlbumOwnerResponse other) {
    _$v = other as _$AlbumOwnerResponse;
  }

  @override
  void update(void Function(AlbumOwnerResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumOwnerResponse build() => _build();

  _$AlbumOwnerResponse _build() {
    final _$result = _$v ??
        _$AlbumOwnerResponse._(
          firstName: BuiltValueNullFieldError.checkNotNull(
              firstName, r'AlbumOwnerResponse', 'firstName'),
          paternalSurname: BuiltValueNullFieldError.checkNotNull(
              paternalSurname, r'AlbumOwnerResponse', 'paternalSurname'),
          username: BuiltValueNullFieldError.checkNotNull(
              username, r'AlbumOwnerResponse', 'username'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

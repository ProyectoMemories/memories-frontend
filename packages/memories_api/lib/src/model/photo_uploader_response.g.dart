// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo_uploader_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PhotoUploaderResponse extends PhotoUploaderResponse {
  @override
  final String firstName;
  @override
  final String paternalSurname;
  @override
  final String username;

  factory _$PhotoUploaderResponse(
          [void Function(PhotoUploaderResponseBuilder)? updates]) =>
      (PhotoUploaderResponseBuilder()..update(updates))._build();

  _$PhotoUploaderResponse._(
      {required this.firstName,
      required this.paternalSurname,
      required this.username})
      : super._();
  @override
  PhotoUploaderResponse rebuild(
          void Function(PhotoUploaderResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PhotoUploaderResponseBuilder toBuilder() =>
      PhotoUploaderResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PhotoUploaderResponse &&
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
    return (newBuiltValueToStringHelper(r'PhotoUploaderResponse')
          ..add('firstName', firstName)
          ..add('paternalSurname', paternalSurname)
          ..add('username', username))
        .toString();
  }
}

class PhotoUploaderResponseBuilder
    implements Builder<PhotoUploaderResponse, PhotoUploaderResponseBuilder> {
  _$PhotoUploaderResponse? _$v;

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

  PhotoUploaderResponseBuilder() {
    PhotoUploaderResponse._defaults(this);
  }

  PhotoUploaderResponseBuilder get _$this {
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
  void replace(PhotoUploaderResponse other) {
    _$v = other as _$PhotoUploaderResponse;
  }

  @override
  void update(void Function(PhotoUploaderResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PhotoUploaderResponse build() => _build();

  _$PhotoUploaderResponse _build() {
    final _$result = _$v ??
        _$PhotoUploaderResponse._(
          firstName: BuiltValueNullFieldError.checkNotNull(
              firstName, r'PhotoUploaderResponse', 'firstName'),
          paternalSurname: BuiltValueNullFieldError.checkNotNull(
              paternalSurname, r'PhotoUploaderResponse', 'paternalSurname'),
          username: BuiltValueNullFieldError.checkNotNull(
              username, r'PhotoUploaderResponse', 'username'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

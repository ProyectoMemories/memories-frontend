// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_creator_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MemoryCreatorResponse extends MemoryCreatorResponse {
  @override
  final String firstName;
  @override
  final String paternalSurname;
  @override
  final String username;

  factory _$MemoryCreatorResponse(
          [void Function(MemoryCreatorResponseBuilder)? updates]) =>
      (MemoryCreatorResponseBuilder()..update(updates))._build();

  _$MemoryCreatorResponse._(
      {required this.firstName,
      required this.paternalSurname,
      required this.username})
      : super._();
  @override
  MemoryCreatorResponse rebuild(
          void Function(MemoryCreatorResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MemoryCreatorResponseBuilder toBuilder() =>
      MemoryCreatorResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MemoryCreatorResponse &&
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
    return (newBuiltValueToStringHelper(r'MemoryCreatorResponse')
          ..add('firstName', firstName)
          ..add('paternalSurname', paternalSurname)
          ..add('username', username))
        .toString();
  }
}

class MemoryCreatorResponseBuilder
    implements Builder<MemoryCreatorResponse, MemoryCreatorResponseBuilder> {
  _$MemoryCreatorResponse? _$v;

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

  MemoryCreatorResponseBuilder() {
    MemoryCreatorResponse._defaults(this);
  }

  MemoryCreatorResponseBuilder get _$this {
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
  void replace(MemoryCreatorResponse other) {
    _$v = other as _$MemoryCreatorResponse;
  }

  @override
  void update(void Function(MemoryCreatorResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MemoryCreatorResponse build() => _build();

  _$MemoryCreatorResponse _build() {
    final _$result = _$v ??
        _$MemoryCreatorResponse._(
          firstName: BuiltValueNullFieldError.checkNotNull(
              firstName, r'MemoryCreatorResponse', 'firstName'),
          paternalSurname: BuiltValueNullFieldError.checkNotNull(
              paternalSurname, r'MemoryCreatorResponse', 'paternalSurname'),
          username: BuiltValueNullFieldError.checkNotNull(
              username, r'MemoryCreatorResponse', 'username'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'change_username_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ChangeUsernameRequest extends ChangeUsernameRequest {
  @override
  final String username;

  factory _$ChangeUsernameRequest(
          [void Function(ChangeUsernameRequestBuilder)? updates]) =>
      (ChangeUsernameRequestBuilder()..update(updates))._build();

  _$ChangeUsernameRequest._({required this.username}) : super._();
  @override
  ChangeUsernameRequest rebuild(
          void Function(ChangeUsernameRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ChangeUsernameRequestBuilder toBuilder() =>
      ChangeUsernameRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ChangeUsernameRequest && username == other.username;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, username.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ChangeUsernameRequest')
          ..add('username', username))
        .toString();
  }
}

class ChangeUsernameRequestBuilder
    implements Builder<ChangeUsernameRequest, ChangeUsernameRequestBuilder> {
  _$ChangeUsernameRequest? _$v;

  String? _username;
  String? get username => _$this._username;
  set username(String? username) => _$this._username = username;

  ChangeUsernameRequestBuilder() {
    ChangeUsernameRequest._defaults(this);
  }

  ChangeUsernameRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _username = $v.username;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ChangeUsernameRequest other) {
    _$v = other as _$ChangeUsernameRequest;
  }

  @override
  void update(void Function(ChangeUsernameRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ChangeUsernameRequest build() => _build();

  _$ChangeUsernameRequest _build() {
    final _$result = _$v ??
        _$ChangeUsernameRequest._(
          username: BuiltValueNullFieldError.checkNotNull(
              username, r'ChangeUsernameRequest', 'username'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

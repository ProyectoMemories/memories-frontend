// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'current_password_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CurrentPasswordRequest extends CurrentPasswordRequest {
  @override
  final String currentPassword;

  factory _$CurrentPasswordRequest(
          [void Function(CurrentPasswordRequestBuilder)? updates]) =>
      (CurrentPasswordRequestBuilder()..update(updates))._build();

  _$CurrentPasswordRequest._({required this.currentPassword}) : super._();
  @override
  CurrentPasswordRequest rebuild(
          void Function(CurrentPasswordRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CurrentPasswordRequestBuilder toBuilder() =>
      CurrentPasswordRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CurrentPasswordRequest &&
        currentPassword == other.currentPassword;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, currentPassword.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CurrentPasswordRequest')
          ..add('currentPassword', currentPassword))
        .toString();
  }
}

class CurrentPasswordRequestBuilder
    implements Builder<CurrentPasswordRequest, CurrentPasswordRequestBuilder> {
  _$CurrentPasswordRequest? _$v;

  String? _currentPassword;
  String? get currentPassword => _$this._currentPassword;
  set currentPassword(String? currentPassword) =>
      _$this._currentPassword = currentPassword;

  CurrentPasswordRequestBuilder() {
    CurrentPasswordRequest._defaults(this);
  }

  CurrentPasswordRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _currentPassword = $v.currentPassword;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CurrentPasswordRequest other) {
    _$v = other as _$CurrentPasswordRequest;
  }

  @override
  void update(void Function(CurrentPasswordRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CurrentPasswordRequest build() => _build();

  _$CurrentPasswordRequest _build() {
    final _$result = _$v ??
        _$CurrentPasswordRequest._(
          currentPassword: BuiltValueNullFieldError.checkNotNull(
              currentPassword, r'CurrentPasswordRequest', 'currentPassword'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

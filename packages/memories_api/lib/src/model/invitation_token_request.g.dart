// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_token_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$InvitationTokenRequest extends InvitationTokenRequest {
  @override
  final String token;

  factory _$InvitationTokenRequest(
          [void Function(InvitationTokenRequestBuilder)? updates]) =>
      (InvitationTokenRequestBuilder()..update(updates))._build();

  _$InvitationTokenRequest._({required this.token}) : super._();
  @override
  InvitationTokenRequest rebuild(
          void Function(InvitationTokenRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InvitationTokenRequestBuilder toBuilder() =>
      InvitationTokenRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InvitationTokenRequest && token == other.token;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, token.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InvitationTokenRequest')
          ..add('token', token))
        .toString();
  }
}

class InvitationTokenRequestBuilder
    implements Builder<InvitationTokenRequest, InvitationTokenRequestBuilder> {
  _$InvitationTokenRequest? _$v;

  String? _token;
  String? get token => _$this._token;
  set token(String? token) => _$this._token = token;

  InvitationTokenRequestBuilder() {
    InvitationTokenRequest._defaults(this);
  }

  InvitationTokenRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _token = $v.token;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InvitationTokenRequest other) {
    _$v = other as _$InvitationTokenRequest;
  }

  @override
  void update(void Function(InvitationTokenRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InvitationTokenRequest build() => _build();

  _$InvitationTokenRequest _build() {
    final _$result = _$v ??
        _$InvitationTokenRequest._(
          token: BuiltValueNullFieldError.checkNotNull(
              token, r'InvitationTokenRequest', 'token'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

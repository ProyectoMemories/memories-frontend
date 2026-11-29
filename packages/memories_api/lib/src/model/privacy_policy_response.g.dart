// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_policy_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PrivacyPolicyResponse extends PrivacyPolicyResponse {
  @override
  final String version;
  @override
  final String text;

  factory _$PrivacyPolicyResponse(
          [void Function(PrivacyPolicyResponseBuilder)? updates]) =>
      (PrivacyPolicyResponseBuilder()..update(updates))._build();

  _$PrivacyPolicyResponse._({required this.version, required this.text})
      : super._();
  @override
  PrivacyPolicyResponse rebuild(
          void Function(PrivacyPolicyResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PrivacyPolicyResponseBuilder toBuilder() =>
      PrivacyPolicyResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PrivacyPolicyResponse &&
        version == other.version &&
        text == other.text;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PrivacyPolicyResponse')
          ..add('version', version)
          ..add('text', text))
        .toString();
  }
}

class PrivacyPolicyResponseBuilder
    implements Builder<PrivacyPolicyResponse, PrivacyPolicyResponseBuilder> {
  _$PrivacyPolicyResponse? _$v;

  String? _version;
  String? get version => _$this._version;
  set version(String? version) => _$this._version = version;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  PrivacyPolicyResponseBuilder() {
    PrivacyPolicyResponse._defaults(this);
  }

  PrivacyPolicyResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _version = $v.version;
      _text = $v.text;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PrivacyPolicyResponse other) {
    _$v = other as _$PrivacyPolicyResponse;
  }

  @override
  void update(void Function(PrivacyPolicyResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PrivacyPolicyResponse build() => _build();

  _$PrivacyPolicyResponse _build() {
    final _$result = _$v ??
        _$PrivacyPolicyResponse._(
          version: BuiltValueNullFieldError.checkNotNull(
              version, r'PrivacyPolicyResponse', 'version'),
          text: BuiltValueNullFieldError.checkNotNull(
              text, r'PrivacyPolicyResponse', 'text'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'description_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DescriptionRequest extends DescriptionRequest {
  @override
  final String text;

  factory _$DescriptionRequest(
          [void Function(DescriptionRequestBuilder)? updates]) =>
      (DescriptionRequestBuilder()..update(updates))._build();

  _$DescriptionRequest._({required this.text}) : super._();
  @override
  DescriptionRequest rebuild(
          void Function(DescriptionRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DescriptionRequestBuilder toBuilder() =>
      DescriptionRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DescriptionRequest && text == other.text;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DescriptionRequest')
          ..add('text', text))
        .toString();
  }
}

class DescriptionRequestBuilder
    implements Builder<DescriptionRequest, DescriptionRequestBuilder> {
  _$DescriptionRequest? _$v;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  DescriptionRequestBuilder() {
    DescriptionRequest._defaults(this);
  }

  DescriptionRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _text = $v.text;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DescriptionRequest other) {
    _$v = other as _$DescriptionRequest;
  }

  @override
  void update(void Function(DescriptionRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DescriptionRequest build() => _build();

  _$DescriptionRequest _build() {
    final _$result = _$v ??
        _$DescriptionRequest._(
          text: BuiltValueNullFieldError.checkNotNull(
              text, r'DescriptionRequest', 'text'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

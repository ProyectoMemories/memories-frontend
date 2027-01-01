// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'arrange_texts_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ArrangeTextsRequest extends ArrangeTextsRequest {
  @override
  final BuiltList<String> descriptionIds;

  factory _$ArrangeTextsRequest(
          [void Function(ArrangeTextsRequestBuilder)? updates]) =>
      (ArrangeTextsRequestBuilder()..update(updates))._build();

  _$ArrangeTextsRequest._({required this.descriptionIds}) : super._();
  @override
  ArrangeTextsRequest rebuild(
          void Function(ArrangeTextsRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ArrangeTextsRequestBuilder toBuilder() =>
      ArrangeTextsRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ArrangeTextsRequest &&
        descriptionIds == other.descriptionIds;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, descriptionIds.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ArrangeTextsRequest')
          ..add('descriptionIds', descriptionIds))
        .toString();
  }
}

class ArrangeTextsRequestBuilder
    implements Builder<ArrangeTextsRequest, ArrangeTextsRequestBuilder> {
  _$ArrangeTextsRequest? _$v;

  ListBuilder<String>? _descriptionIds;
  ListBuilder<String> get descriptionIds =>
      _$this._descriptionIds ??= ListBuilder<String>();
  set descriptionIds(ListBuilder<String>? descriptionIds) =>
      _$this._descriptionIds = descriptionIds;

  ArrangeTextsRequestBuilder() {
    ArrangeTextsRequest._defaults(this);
  }

  ArrangeTextsRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _descriptionIds = $v.descriptionIds.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ArrangeTextsRequest other) {
    _$v = other as _$ArrangeTextsRequest;
  }

  @override
  void update(void Function(ArrangeTextsRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ArrangeTextsRequest build() => _build();

  _$ArrangeTextsRequest _build() {
    _$ArrangeTextsRequest _$result;
    try {
      _$result = _$v ??
          _$ArrangeTextsRequest._(
            descriptionIds: descriptionIds.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'descriptionIds';
        descriptionIds.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ArrangeTextsRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'description_page_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DescriptionPageResponse extends DescriptionPageResponse {
  @override
  final BuiltList<DescriptionResponse> items;
  @override
  final String? nextCursor;

  factory _$DescriptionPageResponse(
          [void Function(DescriptionPageResponseBuilder)? updates]) =>
      (DescriptionPageResponseBuilder()..update(updates))._build();

  _$DescriptionPageResponse._({required this.items, this.nextCursor})
      : super._();
  @override
  DescriptionPageResponse rebuild(
          void Function(DescriptionPageResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DescriptionPageResponseBuilder toBuilder() =>
      DescriptionPageResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DescriptionPageResponse &&
        items == other.items &&
        nextCursor == other.nextCursor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, nextCursor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DescriptionPageResponse')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class DescriptionPageResponseBuilder
    implements
        Builder<DescriptionPageResponse, DescriptionPageResponseBuilder> {
  _$DescriptionPageResponse? _$v;

  ListBuilder<DescriptionResponse>? _items;
  ListBuilder<DescriptionResponse> get items =>
      _$this._items ??= ListBuilder<DescriptionResponse>();
  set items(ListBuilder<DescriptionResponse>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  DescriptionPageResponseBuilder() {
    DescriptionPageResponse._defaults(this);
  }

  DescriptionPageResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DescriptionPageResponse other) {
    _$v = other as _$DescriptionPageResponse;
  }

  @override
  void update(void Function(DescriptionPageResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DescriptionPageResponse build() => _build();

  _$DescriptionPageResponse _build() {
    _$DescriptionPageResponse _$result;
    try {
      _$result = _$v ??
          _$DescriptionPageResponse._(
            items: items.build(),
            nextCursor: nextCursor,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'DescriptionPageResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

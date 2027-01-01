// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_page_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MemoryPageResponse extends MemoryPageResponse {
  @override
  final BuiltList<MemoryResponse> items;
  @override
  final String? nextCursor;

  factory _$MemoryPageResponse(
          [void Function(MemoryPageResponseBuilder)? updates]) =>
      (MemoryPageResponseBuilder()..update(updates))._build();

  _$MemoryPageResponse._({required this.items, this.nextCursor}) : super._();
  @override
  MemoryPageResponse rebuild(
          void Function(MemoryPageResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MemoryPageResponseBuilder toBuilder() =>
      MemoryPageResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MemoryPageResponse &&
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
    return (newBuiltValueToStringHelper(r'MemoryPageResponse')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class MemoryPageResponseBuilder
    implements Builder<MemoryPageResponse, MemoryPageResponseBuilder> {
  _$MemoryPageResponse? _$v;

  ListBuilder<MemoryResponse>? _items;
  ListBuilder<MemoryResponse> get items =>
      _$this._items ??= ListBuilder<MemoryResponse>();
  set items(ListBuilder<MemoryResponse>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  MemoryPageResponseBuilder() {
    MemoryPageResponse._defaults(this);
  }

  MemoryPageResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MemoryPageResponse other) {
    _$v = other as _$MemoryPageResponse;
  }

  @override
  void update(void Function(MemoryPageResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MemoryPageResponse build() => _build();

  _$MemoryPageResponse _build() {
    _$MemoryPageResponse _$result;
    try {
      _$result = _$v ??
          _$MemoryPageResponse._(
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
            r'MemoryPageResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_page_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumPageResponse extends AlbumPageResponse {
  @override
  final BuiltList<AlbumListItemResponse> items;
  @override
  final String? nextCursor;

  factory _$AlbumPageResponse(
          [void Function(AlbumPageResponseBuilder)? updates]) =>
      (AlbumPageResponseBuilder()..update(updates))._build();

  _$AlbumPageResponse._({required this.items, this.nextCursor}) : super._();
  @override
  AlbumPageResponse rebuild(void Function(AlbumPageResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumPageResponseBuilder toBuilder() =>
      AlbumPageResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumPageResponse &&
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
    return (newBuiltValueToStringHelper(r'AlbumPageResponse')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class AlbumPageResponseBuilder
    implements Builder<AlbumPageResponse, AlbumPageResponseBuilder> {
  _$AlbumPageResponse? _$v;

  ListBuilder<AlbumListItemResponse>? _items;
  ListBuilder<AlbumListItemResponse> get items =>
      _$this._items ??= ListBuilder<AlbumListItemResponse>();
  set items(ListBuilder<AlbumListItemResponse>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  AlbumPageResponseBuilder() {
    AlbumPageResponse._defaults(this);
  }

  AlbumPageResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumPageResponse other) {
    _$v = other as _$AlbumPageResponse;
  }

  @override
  void update(void Function(AlbumPageResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumPageResponse build() => _build();

  _$AlbumPageResponse _build() {
    _$AlbumPageResponse _$result;
    try {
      _$result = _$v ??
          _$AlbumPageResponse._(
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
            r'AlbumPageResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

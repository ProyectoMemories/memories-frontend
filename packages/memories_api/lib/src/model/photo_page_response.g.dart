// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo_page_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PhotoPageResponse extends PhotoPageResponse {
  @override
  final BuiltList<PhotoResponse> items;
  @override
  final String? nextCursor;

  factory _$PhotoPageResponse(
          [void Function(PhotoPageResponseBuilder)? updates]) =>
      (PhotoPageResponseBuilder()..update(updates))._build();

  _$PhotoPageResponse._({required this.items, this.nextCursor}) : super._();
  @override
  PhotoPageResponse rebuild(void Function(PhotoPageResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PhotoPageResponseBuilder toBuilder() =>
      PhotoPageResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PhotoPageResponse &&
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
    return (newBuiltValueToStringHelper(r'PhotoPageResponse')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class PhotoPageResponseBuilder
    implements Builder<PhotoPageResponse, PhotoPageResponseBuilder> {
  _$PhotoPageResponse? _$v;

  ListBuilder<PhotoResponse>? _items;
  ListBuilder<PhotoResponse> get items =>
      _$this._items ??= ListBuilder<PhotoResponse>();
  set items(ListBuilder<PhotoResponse>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  PhotoPageResponseBuilder() {
    PhotoPageResponse._defaults(this);
  }

  PhotoPageResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PhotoPageResponse other) {
    _$v = other as _$PhotoPageResponse;
  }

  @override
  void update(void Function(PhotoPageResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PhotoPageResponse build() => _build();

  _$PhotoPageResponse _build() {
    _$PhotoPageResponse _$result;
    try {
      _$result = _$v ??
          _$PhotoPageResponse._(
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
            r'PhotoPageResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

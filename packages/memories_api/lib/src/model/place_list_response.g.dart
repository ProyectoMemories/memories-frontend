// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_list_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PlaceListResponse extends PlaceListResponse {
  @override
  final BuiltList<PlaceResponse> items;

  factory _$PlaceListResponse(
          [void Function(PlaceListResponseBuilder)? updates]) =>
      (PlaceListResponseBuilder()..update(updates))._build();

  _$PlaceListResponse._({required this.items}) : super._();
  @override
  PlaceListResponse rebuild(void Function(PlaceListResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlaceListResponseBuilder toBuilder() =>
      PlaceListResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlaceListResponse && items == other.items;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PlaceListResponse')
          ..add('items', items))
        .toString();
  }
}

class PlaceListResponseBuilder
    implements Builder<PlaceListResponse, PlaceListResponseBuilder> {
  _$PlaceListResponse? _$v;

  ListBuilder<PlaceResponse>? _items;
  ListBuilder<PlaceResponse> get items =>
      _$this._items ??= ListBuilder<PlaceResponse>();
  set items(ListBuilder<PlaceResponse>? items) => _$this._items = items;

  PlaceListResponseBuilder() {
    PlaceListResponse._defaults(this);
  }

  PlaceListResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlaceListResponse other) {
    _$v = other as _$PlaceListResponse;
  }

  @override
  void update(void Function(PlaceListResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlaceListResponse build() => _build();

  _$PlaceListResponse _build() {
    _$PlaceListResponse _$result;
    try {
      _$result = _$v ??
          _$PlaceListResponse._(
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PlaceListResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

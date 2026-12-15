// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_list_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MemberListResponse extends MemberListResponse {
  @override
  final BuiltList<MemberResponse> items;

  factory _$MemberListResponse(
          [void Function(MemberListResponseBuilder)? updates]) =>
      (MemberListResponseBuilder()..update(updates))._build();

  _$MemberListResponse._({required this.items}) : super._();
  @override
  MemberListResponse rebuild(
          void Function(MemberListResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MemberListResponseBuilder toBuilder() =>
      MemberListResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MemberListResponse && items == other.items;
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
    return (newBuiltValueToStringHelper(r'MemberListResponse')
          ..add('items', items))
        .toString();
  }
}

class MemberListResponseBuilder
    implements Builder<MemberListResponse, MemberListResponseBuilder> {
  _$MemberListResponse? _$v;

  ListBuilder<MemberResponse>? _items;
  ListBuilder<MemberResponse> get items =>
      _$this._items ??= ListBuilder<MemberResponse>();
  set items(ListBuilder<MemberResponse>? items) => _$this._items = items;

  MemberListResponseBuilder() {
    MemberListResponse._defaults(this);
  }

  MemberListResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MemberListResponse other) {
    _$v = other as _$MemberListResponse;
  }

  @override
  void update(void Function(MemberListResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MemberListResponse build() => _build();

  _$MemberListResponse _build() {
    _$MemberListResponse _$result;
    try {
      _$result = _$v ??
          _$MemberListResponse._(
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MemberListResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

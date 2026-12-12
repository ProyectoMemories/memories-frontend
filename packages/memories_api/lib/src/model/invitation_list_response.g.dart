// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_list_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$InvitationListResponse extends InvitationListResponse {
  @override
  final BuiltList<InvitationResponse> items;

  factory _$InvitationListResponse(
          [void Function(InvitationListResponseBuilder)? updates]) =>
      (InvitationListResponseBuilder()..update(updates))._build();

  _$InvitationListResponse._({required this.items}) : super._();
  @override
  InvitationListResponse rebuild(
          void Function(InvitationListResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InvitationListResponseBuilder toBuilder() =>
      InvitationListResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InvitationListResponse && items == other.items;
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
    return (newBuiltValueToStringHelper(r'InvitationListResponse')
          ..add('items', items))
        .toString();
  }
}

class InvitationListResponseBuilder
    implements Builder<InvitationListResponse, InvitationListResponseBuilder> {
  _$InvitationListResponse? _$v;

  ListBuilder<InvitationResponse>? _items;
  ListBuilder<InvitationResponse> get items =>
      _$this._items ??= ListBuilder<InvitationResponse>();
  set items(ListBuilder<InvitationResponse>? items) => _$this._items = items;

  InvitationListResponseBuilder() {
    InvitationListResponse._defaults(this);
  }

  InvitationListResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InvitationListResponse other) {
    _$v = other as _$InvitationListResponse;
  }

  @override
  void update(void Function(InvitationListResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InvitationListResponse build() => _build();

  _$InvitationListResponse _build() {
    _$InvitationListResponse _$result;
    try {
      _$result = _$v ??
          _$InvitationListResponse._(
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'InvitationListResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

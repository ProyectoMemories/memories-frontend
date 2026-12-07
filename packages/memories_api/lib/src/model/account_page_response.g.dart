// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_page_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AccountPageResponse extends AccountPageResponse {
  @override
  final BuiltList<AccountResponse> items;
  @override
  final String? nextCursor;

  factory _$AccountPageResponse(
          [void Function(AccountPageResponseBuilder)? updates]) =>
      (AccountPageResponseBuilder()..update(updates))._build();

  _$AccountPageResponse._({required this.items, this.nextCursor}) : super._();
  @override
  AccountPageResponse rebuild(
          void Function(AccountPageResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AccountPageResponseBuilder toBuilder() =>
      AccountPageResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AccountPageResponse &&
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
    return (newBuiltValueToStringHelper(r'AccountPageResponse')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class AccountPageResponseBuilder
    implements Builder<AccountPageResponse, AccountPageResponseBuilder> {
  _$AccountPageResponse? _$v;

  ListBuilder<AccountResponse>? _items;
  ListBuilder<AccountResponse> get items =>
      _$this._items ??= ListBuilder<AccountResponse>();
  set items(ListBuilder<AccountResponse>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  AccountPageResponseBuilder() {
    AccountPageResponse._defaults(this);
  }

  AccountPageResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AccountPageResponse other) {
    _$v = other as _$AccountPageResponse;
  }

  @override
  void update(void Function(AccountPageResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AccountPageResponse build() => _build();

  _$AccountPageResponse _build() {
    _$AccountPageResponse _$result;
    try {
      _$result = _$v ??
          _$AccountPageResponse._(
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
            r'AccountPageResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

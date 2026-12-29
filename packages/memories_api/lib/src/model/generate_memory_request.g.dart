// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'generate_memory_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GenerateMemoryRequest extends GenerateMemoryRequest {
  @override
  final String title;
  @override
  final BuiltList<MemoryItemRequest> items;

  factory _$GenerateMemoryRequest(
          [void Function(GenerateMemoryRequestBuilder)? updates]) =>
      (GenerateMemoryRequestBuilder()..update(updates))._build();

  _$GenerateMemoryRequest._({required this.title, required this.items})
      : super._();
  @override
  GenerateMemoryRequest rebuild(
          void Function(GenerateMemoryRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GenerateMemoryRequestBuilder toBuilder() =>
      GenerateMemoryRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GenerateMemoryRequest &&
        title == other.title &&
        items == other.items;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GenerateMemoryRequest')
          ..add('title', title)
          ..add('items', items))
        .toString();
  }
}

class GenerateMemoryRequestBuilder
    implements Builder<GenerateMemoryRequest, GenerateMemoryRequestBuilder> {
  _$GenerateMemoryRequest? _$v;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  ListBuilder<MemoryItemRequest>? _items;
  ListBuilder<MemoryItemRequest> get items =>
      _$this._items ??= ListBuilder<MemoryItemRequest>();
  set items(ListBuilder<MemoryItemRequest>? items) => _$this._items = items;

  GenerateMemoryRequestBuilder() {
    GenerateMemoryRequest._defaults(this);
  }

  GenerateMemoryRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _title = $v.title;
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GenerateMemoryRequest other) {
    _$v = other as _$GenerateMemoryRequest;
  }

  @override
  void update(void Function(GenerateMemoryRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GenerateMemoryRequest build() => _build();

  _$GenerateMemoryRequest _build() {
    _$GenerateMemoryRequest _$result;
    try {
      _$result = _$v ??
          _$GenerateMemoryRequest._(
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'GenerateMemoryRequest', 'title'),
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'GenerateMemoryRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

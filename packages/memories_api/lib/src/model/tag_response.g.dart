// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tag_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TagResponse extends TagResponse {
  @override
  final String name;
  @override
  final bool removable;

  factory _$TagResponse([void Function(TagResponseBuilder)? updates]) =>
      (TagResponseBuilder()..update(updates))._build();

  _$TagResponse._({required this.name, required this.removable}) : super._();
  @override
  TagResponse rebuild(void Function(TagResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TagResponseBuilder toBuilder() => TagResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TagResponse &&
        name == other.name &&
        removable == other.removable;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, removable.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TagResponse')
          ..add('name', name)
          ..add('removable', removable))
        .toString();
  }
}

class TagResponseBuilder implements Builder<TagResponse, TagResponseBuilder> {
  _$TagResponse? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  bool? _removable;
  bool? get removable => _$this._removable;
  set removable(bool? removable) => _$this._removable = removable;

  TagResponseBuilder() {
    TagResponse._defaults(this);
  }

  TagResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _removable = $v.removable;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TagResponse other) {
    _$v = other as _$TagResponse;
  }

  @override
  void update(void Function(TagResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TagResponse build() => _build();

  _$TagResponse _build() {
    final _$result = _$v ??
        _$TagResponse._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'TagResponse', 'name'),
          removable: BuiltValueNullFieldError.checkNotNull(
              removable, r'TagResponse', 'removable'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_tags_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumTagsResponse extends AlbumTagsResponse {
  @override
  final BuiltList<TagResponse> tags;

  factory _$AlbumTagsResponse(
          [void Function(AlbumTagsResponseBuilder)? updates]) =>
      (AlbumTagsResponseBuilder()..update(updates))._build();

  _$AlbumTagsResponse._({required this.tags}) : super._();
  @override
  AlbumTagsResponse rebuild(void Function(AlbumTagsResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumTagsResponseBuilder toBuilder() =>
      AlbumTagsResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumTagsResponse && tags == other.tags;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, tags.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumTagsResponse')
          ..add('tags', tags))
        .toString();
  }
}

class AlbumTagsResponseBuilder
    implements Builder<AlbumTagsResponse, AlbumTagsResponseBuilder> {
  _$AlbumTagsResponse? _$v;

  ListBuilder<TagResponse>? _tags;
  ListBuilder<TagResponse> get tags =>
      _$this._tags ??= ListBuilder<TagResponse>();
  set tags(ListBuilder<TagResponse>? tags) => _$this._tags = tags;

  AlbumTagsResponseBuilder() {
    AlbumTagsResponse._defaults(this);
  }

  AlbumTagsResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _tags = $v.tags.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumTagsResponse other) {
    _$v = other as _$AlbumTagsResponse;
  }

  @override
  void update(void Function(AlbumTagsResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumTagsResponse build() => _build();

  _$AlbumTagsResponse _build() {
    _$AlbumTagsResponse _$result;
    try {
      _$result = _$v ??
          _$AlbumTagsResponse._(
            tags: tags.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'tags';
        tags.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AlbumTagsResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

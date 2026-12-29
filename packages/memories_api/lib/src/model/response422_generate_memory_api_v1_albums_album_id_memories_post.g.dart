// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'response422_generate_memory_api_v1_albums_album_id_memories_post.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost
    extends Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost {
  @override
  final AnyOf anyOf;

  factory _$Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost(
          [void Function(
                  Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPostBuilder)?
              updates]) =>
      (Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPostBuilder()
            ..update(updates))
          ._build();

  _$Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost._(
      {required this.anyOf})
      : super._();
  @override
  Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost rebuild(
          void Function(
                  Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPostBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPostBuilder toBuilder() =>
      Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPostBuilder()
        ..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost &&
        anyOf == other.anyOf;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, anyOf.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
            r'Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPostBuilder
    implements
        Builder<Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost,
            Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPostBuilder> {
  _$Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPostBuilder() {
    Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost._defaults(this);
  }

  Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPostBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost other) {
    _$v = other as _$Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost;
  }

  @override
  void update(
      void Function(
              Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPostBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost build() => _build();

  _$Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost _build() {
    final _$result = _$v ??
        _$Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf,
              r'Response422GenerateMemoryApiV1AlbumsAlbumIdMemoriesPost',
              'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

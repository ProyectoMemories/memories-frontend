// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'response422_add_album_tag_api_v1_albums_album_id_tags_post.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost
    extends Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost {
  @override
  final AnyOf anyOf;

  factory _$Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost(
          [void Function(
                  Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPostBuilder)?
              updates]) =>
      (Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPostBuilder()
            ..update(updates))
          ._build();

  _$Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost._({required this.anyOf})
      : super._();
  @override
  Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost rebuild(
          void Function(Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPostBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPostBuilder toBuilder() =>
      Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPostBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost &&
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
            r'Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPostBuilder
    implements
        Builder<Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost,
            Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPostBuilder> {
  _$Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPostBuilder() {
    Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost._defaults(this);
  }

  Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPostBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost other) {
    _$v = other as _$Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost;
  }

  @override
  void update(
      void Function(Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPostBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost build() => _build();

  _$Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost _build() {
    final _$result = _$v ??
        _$Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost._(
          anyOf: BuiltValueNullFieldError.checkNotNull(anyOf,
              r'Response422AddAlbumTagApiV1AlbumsAlbumIdTagsPost', 'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'response422_create_album_api_v1_albums_post.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Response422CreateAlbumApiV1AlbumsPost
    extends Response422CreateAlbumApiV1AlbumsPost {
  @override
  final AnyOf anyOf;

  factory _$Response422CreateAlbumApiV1AlbumsPost(
          [void Function(Response422CreateAlbumApiV1AlbumsPostBuilder)?
              updates]) =>
      (Response422CreateAlbumApiV1AlbumsPostBuilder()..update(updates))
          ._build();

  _$Response422CreateAlbumApiV1AlbumsPost._({required this.anyOf}) : super._();
  @override
  Response422CreateAlbumApiV1AlbumsPost rebuild(
          void Function(Response422CreateAlbumApiV1AlbumsPostBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  Response422CreateAlbumApiV1AlbumsPostBuilder toBuilder() =>
      Response422CreateAlbumApiV1AlbumsPostBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Response422CreateAlbumApiV1AlbumsPost &&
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
            r'Response422CreateAlbumApiV1AlbumsPost')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class Response422CreateAlbumApiV1AlbumsPostBuilder
    implements
        Builder<Response422CreateAlbumApiV1AlbumsPost,
            Response422CreateAlbumApiV1AlbumsPostBuilder> {
  _$Response422CreateAlbumApiV1AlbumsPost? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  Response422CreateAlbumApiV1AlbumsPostBuilder() {
    Response422CreateAlbumApiV1AlbumsPost._defaults(this);
  }

  Response422CreateAlbumApiV1AlbumsPostBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Response422CreateAlbumApiV1AlbumsPost other) {
    _$v = other as _$Response422CreateAlbumApiV1AlbumsPost;
  }

  @override
  void update(
      void Function(Response422CreateAlbumApiV1AlbumsPostBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Response422CreateAlbumApiV1AlbumsPost build() => _build();

  _$Response422CreateAlbumApiV1AlbumsPost _build() {
    final _$result = _$v ??
        _$Response422CreateAlbumApiV1AlbumsPost._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf, r'Response422CreateAlbumApiV1AlbumsPost', 'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

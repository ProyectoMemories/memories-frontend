// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'response422_write_description_api_v1_albums_album_id_descriptions_post.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost
    extends Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost {
  @override
  final AnyOf anyOf;

  factory _$Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost(
          [void Function(
                  Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPostBuilder)?
              updates]) =>
      (Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPostBuilder()
            ..update(updates))
          ._build();

  _$Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost._(
      {required this.anyOf})
      : super._();
  @override
  Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost rebuild(
          void Function(
                  Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPostBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPostBuilder
      toBuilder() =>
          Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPostBuilder()
            ..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other
            is Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost &&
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
            r'Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPostBuilder
    implements
        Builder<Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost,
            Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPostBuilder> {
  _$Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPostBuilder() {
    Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost._defaults(
        this);
  }

  Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPostBuilder
      get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(
      Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost other) {
    _$v = other
        as _$Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost;
  }

  @override
  void update(
      void Function(
              Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPostBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost build() =>
      _build();

  _$Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost _build() {
    final _$result = _$v ??
        _$Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf,
              r'Response422WriteDescriptionApiV1AlbumsAlbumIdDescriptionsPost',
              'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

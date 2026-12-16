// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'response422_upload_photo_api_v1_albums_album_id_photos_post.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost
    extends Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost {
  @override
  final AnyOf anyOf;

  factory _$Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost(
          [void Function(
                  Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPostBuilder)?
              updates]) =>
      (Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPostBuilder()
            ..update(updates))
          ._build();

  _$Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost._({required this.anyOf})
      : super._();
  @override
  Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost rebuild(
          void Function(
                  Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPostBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPostBuilder toBuilder() =>
      Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPostBuilder()
        ..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost &&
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
            r'Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPostBuilder
    implements
        Builder<Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost,
            Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPostBuilder> {
  _$Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPostBuilder() {
    Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost._defaults(this);
  }

  Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPostBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost other) {
    _$v = other as _$Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost;
  }

  @override
  void update(
      void Function(Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPostBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost build() => _build();

  _$Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost _build() {
    final _$result = _$v ??
        _$Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost._(
          anyOf: BuiltValueNullFieldError.checkNotNull(anyOf,
              r'Response422UploadPhotoApiV1AlbumsAlbumIdPhotosPost', 'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'response422_update_photo_api_v1_albums_album_id_photos_photo_id_patch.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch
    extends Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch {
  @override
  final AnyOf anyOf;

  factory _$Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch(
          [void Function(
                  Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatchBuilder)?
              updates]) =>
      (Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatchBuilder()
            ..update(updates))
          ._build();

  _$Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch._(
      {required this.anyOf})
      : super._();
  @override
  Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch rebuild(
          void Function(
                  Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatchBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatchBuilder
      toBuilder() =>
          Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatchBuilder()
            ..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other
            is Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch &&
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
            r'Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatchBuilder
    implements
        Builder<Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch,
            Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatchBuilder> {
  _$Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatchBuilder() {
    Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch._defaults(this);
  }

  Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatchBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(
      Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch other) {
    _$v = other as _$Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch;
  }

  @override
  void update(
      void Function(
              Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatchBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch build() =>
      _build();

  _$Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch _build() {
    final _$result = _$v ??
        _$Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf,
              r'Response422UpdatePhotoApiV1AlbumsAlbumIdPhotosPhotoIdPatch',
              'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

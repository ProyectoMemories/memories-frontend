// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'response422_set_photo_description_api_v1_albums_album_id_photos_photo_id_description_put.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut
    extends Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut {
  @override
  final AnyOf anyOf;

  factory _$Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut(
          [void Function(
                  Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPutBuilder)?
              updates]) =>
      (Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPutBuilder()
            ..update(updates))
          ._build();

  _$Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut._(
      {required this.anyOf})
      : super._();
  @override
  Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut
      rebuild(
              void Function(
                      Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPutBuilder)
                  updates) =>
          (toBuilder()..update(updates)).build();

  @override
  Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPutBuilder
      toBuilder() =>
          Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPutBuilder()
            ..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other
            is Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut &&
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
            r'Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPutBuilder
    implements
        Builder<
            Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut,
            Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPutBuilder> {
  _$Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut?
      _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPutBuilder() {
    Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut
        ._defaults(this);
  }

  Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPutBuilder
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
      Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut
          other) {
    _$v = other
        as _$Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut;
  }

  @override
  void update(
      void Function(
              Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPutBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut
      build() => _build();

  _$Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut
      _build() {
    final _$result = _$v ??
        _$Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut
            ._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf,
              r'Response422SetPhotoDescriptionApiV1AlbumsAlbumIdPhotosPhotoIdDescriptionPut',
              'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

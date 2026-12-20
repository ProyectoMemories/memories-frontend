// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'response422_arrange_photos_api_v1_albums_album_id_photos_order_put.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut
    extends Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut {
  @override
  final AnyOf anyOf;

  factory _$Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut(
          [void Function(
                  Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPutBuilder)?
              updates]) =>
      (Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPutBuilder()
            ..update(updates))
          ._build();

  _$Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut._(
      {required this.anyOf})
      : super._();
  @override
  Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut rebuild(
          void Function(
                  Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPutBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPutBuilder toBuilder() =>
      Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPutBuilder()
        ..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut &&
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
            r'Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPutBuilder
    implements
        Builder<Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut,
            Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPutBuilder> {
  _$Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPutBuilder() {
    Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut._defaults(this);
  }

  Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPutBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut other) {
    _$v = other as _$Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut;
  }

  @override
  void update(
      void Function(
              Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPutBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut build() => _build();

  _$Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut _build() {
    final _$result = _$v ??
        _$Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf,
              r'Response422ArrangePhotosApiV1AlbumsAlbumIdPhotosOrderPut',
              'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

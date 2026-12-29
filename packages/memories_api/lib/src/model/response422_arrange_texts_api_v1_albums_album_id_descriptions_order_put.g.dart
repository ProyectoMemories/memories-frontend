// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'response422_arrange_texts_api_v1_albums_album_id_descriptions_order_put.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut
    extends Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut {
  @override
  final AnyOf anyOf;

  factory _$Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut(
          [void Function(
                  Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPutBuilder)?
              updates]) =>
      (Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPutBuilder()
            ..update(updates))
          ._build();

  _$Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut._(
      {required this.anyOf})
      : super._();
  @override
  Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut rebuild(
          void Function(
                  Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPutBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPutBuilder
      toBuilder() =>
          Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPutBuilder()
            ..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other
            is Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut &&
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
            r'Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPutBuilder
    implements
        Builder<Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut,
            Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPutBuilder> {
  _$Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPutBuilder() {
    Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut._defaults(
        this);
  }

  Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPutBuilder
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
      Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut other) {
    _$v = other
        as _$Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut;
  }

  @override
  void update(
      void Function(
              Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPutBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut build() =>
      _build();

  _$Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut _build() {
    final _$result = _$v ??
        _$Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf,
              r'Response422ArrangeTextsApiV1AlbumsAlbumIdDescriptionsOrderPut',
              'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

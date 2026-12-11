// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'response422_remove_album_tag_api_v1_albums_album_id_tags_name_delete.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete
    extends Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete {
  @override
  final AnyOf anyOf;

  factory _$Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete(
          [void Function(
                  Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDeleteBuilder)?
              updates]) =>
      (Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDeleteBuilder()
            ..update(updates))
          ._build();

  _$Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete._(
      {required this.anyOf})
      : super._();
  @override
  Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete rebuild(
          void Function(
                  Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDeleteBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDeleteBuilder
      toBuilder() =>
          Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDeleteBuilder()
            ..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete &&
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
            r'Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDeleteBuilder
    implements
        Builder<Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete,
            Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDeleteBuilder> {
  _$Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDeleteBuilder() {
    Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete._defaults(this);
  }

  Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDeleteBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(
      Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete other) {
    _$v = other as _$Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete;
  }

  @override
  void update(
      void Function(
              Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDeleteBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete build() => _build();

  _$Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete _build() {
    final _$result = _$v ??
        _$Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf,
              r'Response422RemoveAlbumTagApiV1AlbumsAlbumIdTagsNameDelete',
              'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

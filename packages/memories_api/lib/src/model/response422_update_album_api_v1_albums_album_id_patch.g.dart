// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'response422_update_album_api_v1_albums_album_id_patch.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Response422UpdateAlbumApiV1AlbumsAlbumIdPatch
    extends Response422UpdateAlbumApiV1AlbumsAlbumIdPatch {
  @override
  final AnyOf anyOf;

  factory _$Response422UpdateAlbumApiV1AlbumsAlbumIdPatch(
          [void Function(Response422UpdateAlbumApiV1AlbumsAlbumIdPatchBuilder)?
              updates]) =>
      (Response422UpdateAlbumApiV1AlbumsAlbumIdPatchBuilder()..update(updates))
          ._build();

  _$Response422UpdateAlbumApiV1AlbumsAlbumIdPatch._({required this.anyOf})
      : super._();
  @override
  Response422UpdateAlbumApiV1AlbumsAlbumIdPatch rebuild(
          void Function(Response422UpdateAlbumApiV1AlbumsAlbumIdPatchBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  Response422UpdateAlbumApiV1AlbumsAlbumIdPatchBuilder toBuilder() =>
      Response422UpdateAlbumApiV1AlbumsAlbumIdPatchBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Response422UpdateAlbumApiV1AlbumsAlbumIdPatch &&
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
            r'Response422UpdateAlbumApiV1AlbumsAlbumIdPatch')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class Response422UpdateAlbumApiV1AlbumsAlbumIdPatchBuilder
    implements
        Builder<Response422UpdateAlbumApiV1AlbumsAlbumIdPatch,
            Response422UpdateAlbumApiV1AlbumsAlbumIdPatchBuilder> {
  _$Response422UpdateAlbumApiV1AlbumsAlbumIdPatch? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  Response422UpdateAlbumApiV1AlbumsAlbumIdPatchBuilder() {
    Response422UpdateAlbumApiV1AlbumsAlbumIdPatch._defaults(this);
  }

  Response422UpdateAlbumApiV1AlbumsAlbumIdPatchBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Response422UpdateAlbumApiV1AlbumsAlbumIdPatch other) {
    _$v = other as _$Response422UpdateAlbumApiV1AlbumsAlbumIdPatch;
  }

  @override
  void update(
      void Function(Response422UpdateAlbumApiV1AlbumsAlbumIdPatchBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  Response422UpdateAlbumApiV1AlbumsAlbumIdPatch build() => _build();

  _$Response422UpdateAlbumApiV1AlbumsAlbumIdPatch _build() {
    final _$result = _$v ??
        _$Response422UpdateAlbumApiV1AlbumsAlbumIdPatch._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf, r'Response422UpdateAlbumApiV1AlbumsAlbumIdPatch', 'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

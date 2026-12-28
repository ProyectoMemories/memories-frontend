// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'response422_change_description_api_v1_albums_album_id_descriptions_description_id_patch.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch
    extends Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch {
  @override
  final AnyOf anyOf;

  factory _$Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch(
          [void Function(
                  Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatchBuilder)?
              updates]) =>
      (Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatchBuilder()
            ..update(updates))
          ._build();

  _$Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch._(
      {required this.anyOf})
      : super._();
  @override
  Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch
      rebuild(
              void Function(
                      Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatchBuilder)
                  updates) =>
          (toBuilder()..update(updates)).build();

  @override
  Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatchBuilder
      toBuilder() =>
          Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatchBuilder()
            ..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other
            is Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch &&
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
            r'Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatchBuilder
    implements
        Builder<
            Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch,
            Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatchBuilder> {
  _$Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch?
      _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatchBuilder() {
    Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch
        ._defaults(this);
  }

  Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatchBuilder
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
      Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch
          other) {
    _$v = other
        as _$Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch;
  }

  @override
  void update(
      void Function(
              Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatchBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch
      build() => _build();

  _$Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch
      _build() {
    final _$result = _$v ??
        _$Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch
            ._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf,
              r'Response422ChangeDescriptionApiV1AlbumsAlbumIdDescriptionsDescriptionIdPatch',
              'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'response422_change_member_role_api_v1_albums_album_id_members_user_id_patch.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch
    extends Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch {
  @override
  final AnyOf anyOf;

  factory _$Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch(
          [void Function(
                  Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatchBuilder)?
              updates]) =>
      (Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatchBuilder()
            ..update(updates))
          ._build();

  _$Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch._(
      {required this.anyOf})
      : super._();
  @override
  Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch rebuild(
          void Function(
                  Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatchBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatchBuilder
      toBuilder() =>
          Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatchBuilder()
            ..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other
            is Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch &&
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
            r'Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatchBuilder
    implements
        Builder<Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch,
            Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatchBuilder> {
  _$Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatchBuilder() {
    Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch._defaults(
        this);
  }

  Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatchBuilder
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
      Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch other) {
    _$v = other
        as _$Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch;
  }

  @override
  void update(
      void Function(
              Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatchBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch build() =>
      _build();

  _$Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch _build() {
    final _$result = _$v ??
        _$Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf,
              r'Response422ChangeMemberRoleApiV1AlbumsAlbumIdMembersUserIdPatch',
              'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'response422_invite_member_api_v1_albums_album_id_invitations_post.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost
    extends Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost {
  @override
  final AnyOf anyOf;

  factory _$Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost(
          [void Function(
                  Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPostBuilder)?
              updates]) =>
      (Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPostBuilder()
            ..update(updates))
          ._build();

  _$Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost._(
      {required this.anyOf})
      : super._();
  @override
  Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost rebuild(
          void Function(
                  Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPostBuilder)
              updates) =>
      (toBuilder()..update(updates)).build();

  @override
  Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPostBuilder toBuilder() =>
      Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPostBuilder()
        ..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost &&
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
            r'Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost')
          ..add('anyOf', anyOf))
        .toString();
  }
}

class Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPostBuilder
    implements
        Builder<Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost,
            Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPostBuilder> {
  _$Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost? _$v;

  AnyOf? _anyOf;
  AnyOf? get anyOf => _$this._anyOf;
  set anyOf(AnyOf? anyOf) => _$this._anyOf = anyOf;

  Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPostBuilder() {
    Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost._defaults(this);
  }

  Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPostBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _anyOf = $v.anyOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost other) {
    _$v = other as _$Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost;
  }

  @override
  void update(
      void Function(
              Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPostBuilder)?
          updates) {
    if (updates != null) updates(this);
  }

  @override
  Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost build() => _build();

  _$Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost _build() {
    final _$result = _$v ??
        _$Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost._(
          anyOf: BuiltValueNullFieldError.checkNotNull(
              anyOf,
              r'Response422InviteMemberApiV1AlbumsAlbumIdInvitationsPost',
              'anyOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

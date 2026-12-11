// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_preview_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$InvitationPreviewResponse extends InvitationPreviewResponse {
  @override
  final String albumId;
  @override
  final String albumName;
  @override
  final AlbumRole role;
  @override
  final InviterResponse? invitedBy;
  @override
  final DateTime expiresAt;

  factory _$InvitationPreviewResponse(
          [void Function(InvitationPreviewResponseBuilder)? updates]) =>
      (InvitationPreviewResponseBuilder()..update(updates))._build();

  _$InvitationPreviewResponse._(
      {required this.albumId,
      required this.albumName,
      required this.role,
      this.invitedBy,
      required this.expiresAt})
      : super._();
  @override
  InvitationPreviewResponse rebuild(
          void Function(InvitationPreviewResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InvitationPreviewResponseBuilder toBuilder() =>
      InvitationPreviewResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InvitationPreviewResponse &&
        albumId == other.albumId &&
        albumName == other.albumName &&
        role == other.role &&
        invitedBy == other.invitedBy &&
        expiresAt == other.expiresAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, albumId.hashCode);
    _$hash = $jc(_$hash, albumName.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, invitedBy.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InvitationPreviewResponse')
          ..add('albumId', albumId)
          ..add('albumName', albumName)
          ..add('role', role)
          ..add('invitedBy', invitedBy)
          ..add('expiresAt', expiresAt))
        .toString();
  }
}

class InvitationPreviewResponseBuilder
    implements
        Builder<InvitationPreviewResponse, InvitationPreviewResponseBuilder> {
  _$InvitationPreviewResponse? _$v;

  String? _albumId;
  String? get albumId => _$this._albumId;
  set albumId(String? albumId) => _$this._albumId = albumId;

  String? _albumName;
  String? get albumName => _$this._albumName;
  set albumName(String? albumName) => _$this._albumName = albumName;

  AlbumRole? _role;
  AlbumRole? get role => _$this._role;
  set role(AlbumRole? role) => _$this._role = role;

  InviterResponseBuilder? _invitedBy;
  InviterResponseBuilder get invitedBy =>
      _$this._invitedBy ??= InviterResponseBuilder();
  set invitedBy(InviterResponseBuilder? invitedBy) =>
      _$this._invitedBy = invitedBy;

  DateTime? _expiresAt;
  DateTime? get expiresAt => _$this._expiresAt;
  set expiresAt(DateTime? expiresAt) => _$this._expiresAt = expiresAt;

  InvitationPreviewResponseBuilder() {
    InvitationPreviewResponse._defaults(this);
  }

  InvitationPreviewResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _albumId = $v.albumId;
      _albumName = $v.albumName;
      _role = $v.role;
      _invitedBy = $v.invitedBy?.toBuilder();
      _expiresAt = $v.expiresAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InvitationPreviewResponse other) {
    _$v = other as _$InvitationPreviewResponse;
  }

  @override
  void update(void Function(InvitationPreviewResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InvitationPreviewResponse build() => _build();

  _$InvitationPreviewResponse _build() {
    _$InvitationPreviewResponse _$result;
    try {
      _$result = _$v ??
          _$InvitationPreviewResponse._(
            albumId: BuiltValueNullFieldError.checkNotNull(
                albumId, r'InvitationPreviewResponse', 'albumId'),
            albumName: BuiltValueNullFieldError.checkNotNull(
                albumName, r'InvitationPreviewResponse', 'albumName'),
            role: BuiltValueNullFieldError.checkNotNull(
                role, r'InvitationPreviewResponse', 'role'),
            invitedBy: _invitedBy?.build(),
            expiresAt: BuiltValueNullFieldError.checkNotNull(
                expiresAt, r'InvitationPreviewResponse', 'expiresAt'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'invitedBy';
        _invitedBy?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'InvitationPreviewResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

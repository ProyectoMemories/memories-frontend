// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'joined_album_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$JoinedAlbumResponse extends JoinedAlbumResponse {
  @override
  final String albumId;
  @override
  final AlbumRole role;

  factory _$JoinedAlbumResponse(
          [void Function(JoinedAlbumResponseBuilder)? updates]) =>
      (JoinedAlbumResponseBuilder()..update(updates))._build();

  _$JoinedAlbumResponse._({required this.albumId, required this.role})
      : super._();
  @override
  JoinedAlbumResponse rebuild(
          void Function(JoinedAlbumResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JoinedAlbumResponseBuilder toBuilder() =>
      JoinedAlbumResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JoinedAlbumResponse &&
        albumId == other.albumId &&
        role == other.role;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, albumId.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JoinedAlbumResponse')
          ..add('albumId', albumId)
          ..add('role', role))
        .toString();
  }
}

class JoinedAlbumResponseBuilder
    implements Builder<JoinedAlbumResponse, JoinedAlbumResponseBuilder> {
  _$JoinedAlbumResponse? _$v;

  String? _albumId;
  String? get albumId => _$this._albumId;
  set albumId(String? albumId) => _$this._albumId = albumId;

  AlbumRole? _role;
  AlbumRole? get role => _$this._role;
  set role(AlbumRole? role) => _$this._role = role;

  JoinedAlbumResponseBuilder() {
    JoinedAlbumResponse._defaults(this);
  }

  JoinedAlbumResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _albumId = $v.albumId;
      _role = $v.role;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JoinedAlbumResponse other) {
    _$v = other as _$JoinedAlbumResponse;
  }

  @override
  void update(void Function(JoinedAlbumResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JoinedAlbumResponse build() => _build();

  _$JoinedAlbumResponse _build() {
    final _$result = _$v ??
        _$JoinedAlbumResponse._(
          albumId: BuiltValueNullFieldError.checkNotNull(
              albumId, r'JoinedAlbumResponse', 'albumId'),
          role: BuiltValueNullFieldError.checkNotNull(
              role, r'JoinedAlbumResponse', 'role'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

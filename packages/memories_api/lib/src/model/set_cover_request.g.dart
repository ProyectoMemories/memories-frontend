// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_cover_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SetCoverRequest extends SetCoverRequest {
  @override
  final String photoId;

  factory _$SetCoverRequest([void Function(SetCoverRequestBuilder)? updates]) =>
      (SetCoverRequestBuilder()..update(updates))._build();

  _$SetCoverRequest._({required this.photoId}) : super._();
  @override
  SetCoverRequest rebuild(void Function(SetCoverRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SetCoverRequestBuilder toBuilder() => SetCoverRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SetCoverRequest && photoId == other.photoId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, photoId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SetCoverRequest')
          ..add('photoId', photoId))
        .toString();
  }
}

class SetCoverRequestBuilder
    implements Builder<SetCoverRequest, SetCoverRequestBuilder> {
  _$SetCoverRequest? _$v;

  String? _photoId;
  String? get photoId => _$this._photoId;
  set photoId(String? photoId) => _$this._photoId = photoId;

  SetCoverRequestBuilder() {
    SetCoverRequest._defaults(this);
  }

  SetCoverRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _photoId = $v.photoId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SetCoverRequest other) {
    _$v = other as _$SetCoverRequest;
  }

  @override
  void update(void Function(SetCoverRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SetCoverRequest build() => _build();

  _$SetCoverRequest _build() {
    final _$result = _$v ??
        _$SetCoverRequest._(
          photoId: BuiltValueNullFieldError.checkNotNull(
              photoId, r'SetCoverRequest', 'photoId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

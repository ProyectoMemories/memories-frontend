// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_item_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MemoryItemRequest extends MemoryItemRequest {
  @override
  final String? photoId;
  @override
  final bool? withDescription;
  @override
  final String? descriptionId;

  factory _$MemoryItemRequest(
          [void Function(MemoryItemRequestBuilder)? updates]) =>
      (MemoryItemRequestBuilder()..update(updates))._build();

  _$MemoryItemRequest._(
      {this.photoId, this.withDescription, this.descriptionId})
      : super._();
  @override
  MemoryItemRequest rebuild(void Function(MemoryItemRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MemoryItemRequestBuilder toBuilder() =>
      MemoryItemRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MemoryItemRequest &&
        photoId == other.photoId &&
        withDescription == other.withDescription &&
        descriptionId == other.descriptionId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, photoId.hashCode);
    _$hash = $jc(_$hash, withDescription.hashCode);
    _$hash = $jc(_$hash, descriptionId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MemoryItemRequest')
          ..add('photoId', photoId)
          ..add('withDescription', withDescription)
          ..add('descriptionId', descriptionId))
        .toString();
  }
}

class MemoryItemRequestBuilder
    implements Builder<MemoryItemRequest, MemoryItemRequestBuilder> {
  _$MemoryItemRequest? _$v;

  String? _photoId;
  String? get photoId => _$this._photoId;
  set photoId(String? photoId) => _$this._photoId = photoId;

  bool? _withDescription;
  bool? get withDescription => _$this._withDescription;
  set withDescription(bool? withDescription) =>
      _$this._withDescription = withDescription;

  String? _descriptionId;
  String? get descriptionId => _$this._descriptionId;
  set descriptionId(String? descriptionId) =>
      _$this._descriptionId = descriptionId;

  MemoryItemRequestBuilder() {
    MemoryItemRequest._defaults(this);
  }

  MemoryItemRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _photoId = $v.photoId;
      _withDescription = $v.withDescription;
      _descriptionId = $v.descriptionId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MemoryItemRequest other) {
    _$v = other as _$MemoryItemRequest;
  }

  @override
  void update(void Function(MemoryItemRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MemoryItemRequest build() => _build();

  _$MemoryItemRequest _build() {
    final _$result = _$v ??
        _$MemoryItemRequest._(
          photoId: photoId,
          withDescription: withDescription,
          descriptionId: descriptionId,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

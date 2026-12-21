// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'arrange_photos_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ArrangePhotosRequest extends ArrangePhotosRequest {
  @override
  final BuiltList<String> photoIds;

  factory _$ArrangePhotosRequest(
          [void Function(ArrangePhotosRequestBuilder)? updates]) =>
      (ArrangePhotosRequestBuilder()..update(updates))._build();

  _$ArrangePhotosRequest._({required this.photoIds}) : super._();
  @override
  ArrangePhotosRequest rebuild(
          void Function(ArrangePhotosRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ArrangePhotosRequestBuilder toBuilder() =>
      ArrangePhotosRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ArrangePhotosRequest && photoIds == other.photoIds;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, photoIds.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ArrangePhotosRequest')
          ..add('photoIds', photoIds))
        .toString();
  }
}

class ArrangePhotosRequestBuilder
    implements Builder<ArrangePhotosRequest, ArrangePhotosRequestBuilder> {
  _$ArrangePhotosRequest? _$v;

  ListBuilder<String>? _photoIds;
  ListBuilder<String> get photoIds =>
      _$this._photoIds ??= ListBuilder<String>();
  set photoIds(ListBuilder<String>? photoIds) => _$this._photoIds = photoIds;

  ArrangePhotosRequestBuilder() {
    ArrangePhotosRequest._defaults(this);
  }

  ArrangePhotosRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _photoIds = $v.photoIds.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ArrangePhotosRequest other) {
    _$v = other as _$ArrangePhotosRequest;
  }

  @override
  void update(void Function(ArrangePhotosRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ArrangePhotosRequest build() => _build();

  _$ArrangePhotosRequest _build() {
    _$ArrangePhotosRequest _$result;
    try {
      _$result = _$v ??
          _$ArrangePhotosRequest._(
            photoIds: photoIds.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'photoIds';
        photoIds.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ArrangePhotosRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

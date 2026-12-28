// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'description_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DescriptionResponse extends DescriptionResponse {
  @override
  final String id;
  @override
  final String? photoId;
  @override
  final String text;
  @override
  final DescriptionAuthorResponse? writtenBy;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final bool canChange;
  @override
  final bool canDelete;

  factory _$DescriptionResponse(
          [void Function(DescriptionResponseBuilder)? updates]) =>
      (DescriptionResponseBuilder()..update(updates))._build();

  _$DescriptionResponse._(
      {required this.id,
      this.photoId,
      required this.text,
      this.writtenBy,
      required this.createdAt,
      required this.updatedAt,
      required this.canChange,
      required this.canDelete})
      : super._();
  @override
  DescriptionResponse rebuild(
          void Function(DescriptionResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DescriptionResponseBuilder toBuilder() =>
      DescriptionResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DescriptionResponse &&
        id == other.id &&
        photoId == other.photoId &&
        text == other.text &&
        writtenBy == other.writtenBy &&
        createdAt == other.createdAt &&
        updatedAt == other.updatedAt &&
        canChange == other.canChange &&
        canDelete == other.canDelete;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, photoId.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jc(_$hash, writtenBy.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jc(_$hash, canChange.hashCode);
    _$hash = $jc(_$hash, canDelete.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DescriptionResponse')
          ..add('id', id)
          ..add('photoId', photoId)
          ..add('text', text)
          ..add('writtenBy', writtenBy)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt)
          ..add('canChange', canChange)
          ..add('canDelete', canDelete))
        .toString();
  }
}

class DescriptionResponseBuilder
    implements Builder<DescriptionResponse, DescriptionResponseBuilder> {
  _$DescriptionResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _photoId;
  String? get photoId => _$this._photoId;
  set photoId(String? photoId) => _$this._photoId = photoId;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  DescriptionAuthorResponseBuilder? _writtenBy;
  DescriptionAuthorResponseBuilder get writtenBy =>
      _$this._writtenBy ??= DescriptionAuthorResponseBuilder();
  set writtenBy(DescriptionAuthorResponseBuilder? writtenBy) =>
      _$this._writtenBy = writtenBy;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  bool? _canChange;
  bool? get canChange => _$this._canChange;
  set canChange(bool? canChange) => _$this._canChange = canChange;

  bool? _canDelete;
  bool? get canDelete => _$this._canDelete;
  set canDelete(bool? canDelete) => _$this._canDelete = canDelete;

  DescriptionResponseBuilder() {
    DescriptionResponse._defaults(this);
  }

  DescriptionResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _photoId = $v.photoId;
      _text = $v.text;
      _writtenBy = $v.writtenBy?.toBuilder();
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _canChange = $v.canChange;
      _canDelete = $v.canDelete;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DescriptionResponse other) {
    _$v = other as _$DescriptionResponse;
  }

  @override
  void update(void Function(DescriptionResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DescriptionResponse build() => _build();

  _$DescriptionResponse _build() {
    _$DescriptionResponse _$result;
    try {
      _$result = _$v ??
          _$DescriptionResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'DescriptionResponse', 'id'),
            photoId: photoId,
            text: BuiltValueNullFieldError.checkNotNull(
                text, r'DescriptionResponse', 'text'),
            writtenBy: _writtenBy?.build(),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'DescriptionResponse', 'createdAt'),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
                updatedAt, r'DescriptionResponse', 'updatedAt'),
            canChange: BuiltValueNullFieldError.checkNotNull(
                canChange, r'DescriptionResponse', 'canChange'),
            canDelete: BuiltValueNullFieldError.checkNotNull(
                canDelete, r'DescriptionResponse', 'canDelete'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'writtenBy';
        _writtenBy?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'DescriptionResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

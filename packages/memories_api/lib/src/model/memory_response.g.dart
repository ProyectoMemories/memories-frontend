// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MemoryResponse extends MemoryResponse {
  @override
  final String id;
  @override
  final String title;
  @override
  final MemoryOutput outputType;
  @override
  final MemoryStatus status;
  @override
  final DateTime generatedAt;
  @override
  final MemoryCreatorResponse? createdBy;
  @override
  final int pageCount;
  @override
  final int photoCount;
  @override
  final int textCount;
  @override
  final bool canDelete;

  factory _$MemoryResponse([void Function(MemoryResponseBuilder)? updates]) =>
      (MemoryResponseBuilder()..update(updates))._build();

  _$MemoryResponse._(
      {required this.id,
      required this.title,
      required this.outputType,
      required this.status,
      required this.generatedAt,
      this.createdBy,
      required this.pageCount,
      required this.photoCount,
      required this.textCount,
      required this.canDelete})
      : super._();
  @override
  MemoryResponse rebuild(void Function(MemoryResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MemoryResponseBuilder toBuilder() => MemoryResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MemoryResponse &&
        id == other.id &&
        title == other.title &&
        outputType == other.outputType &&
        status == other.status &&
        generatedAt == other.generatedAt &&
        createdBy == other.createdBy &&
        pageCount == other.pageCount &&
        photoCount == other.photoCount &&
        textCount == other.textCount &&
        canDelete == other.canDelete;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, title.hashCode);
    _$hash = $jc(_$hash, outputType.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, generatedAt.hashCode);
    _$hash = $jc(_$hash, createdBy.hashCode);
    _$hash = $jc(_$hash, pageCount.hashCode);
    _$hash = $jc(_$hash, photoCount.hashCode);
    _$hash = $jc(_$hash, textCount.hashCode);
    _$hash = $jc(_$hash, canDelete.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MemoryResponse')
          ..add('id', id)
          ..add('title', title)
          ..add('outputType', outputType)
          ..add('status', status)
          ..add('generatedAt', generatedAt)
          ..add('createdBy', createdBy)
          ..add('pageCount', pageCount)
          ..add('photoCount', photoCount)
          ..add('textCount', textCount)
          ..add('canDelete', canDelete))
        .toString();
  }
}

class MemoryResponseBuilder
    implements Builder<MemoryResponse, MemoryResponseBuilder> {
  _$MemoryResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _title;
  String? get title => _$this._title;
  set title(String? title) => _$this._title = title;

  MemoryOutput? _outputType;
  MemoryOutput? get outputType => _$this._outputType;
  set outputType(MemoryOutput? outputType) => _$this._outputType = outputType;

  MemoryStatus? _status;
  MemoryStatus? get status => _$this._status;
  set status(MemoryStatus? status) => _$this._status = status;

  DateTime? _generatedAt;
  DateTime? get generatedAt => _$this._generatedAt;
  set generatedAt(DateTime? generatedAt) => _$this._generatedAt = generatedAt;

  MemoryCreatorResponseBuilder? _createdBy;
  MemoryCreatorResponseBuilder get createdBy =>
      _$this._createdBy ??= MemoryCreatorResponseBuilder();
  set createdBy(MemoryCreatorResponseBuilder? createdBy) =>
      _$this._createdBy = createdBy;

  int? _pageCount;
  int? get pageCount => _$this._pageCount;
  set pageCount(int? pageCount) => _$this._pageCount = pageCount;

  int? _photoCount;
  int? get photoCount => _$this._photoCount;
  set photoCount(int? photoCount) => _$this._photoCount = photoCount;

  int? _textCount;
  int? get textCount => _$this._textCount;
  set textCount(int? textCount) => _$this._textCount = textCount;

  bool? _canDelete;
  bool? get canDelete => _$this._canDelete;
  set canDelete(bool? canDelete) => _$this._canDelete = canDelete;

  MemoryResponseBuilder() {
    MemoryResponse._defaults(this);
  }

  MemoryResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _title = $v.title;
      _outputType = $v.outputType;
      _status = $v.status;
      _generatedAt = $v.generatedAt;
      _createdBy = $v.createdBy?.toBuilder();
      _pageCount = $v.pageCount;
      _photoCount = $v.photoCount;
      _textCount = $v.textCount;
      _canDelete = $v.canDelete;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MemoryResponse other) {
    _$v = other as _$MemoryResponse;
  }

  @override
  void update(void Function(MemoryResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MemoryResponse build() => _build();

  _$MemoryResponse _build() {
    _$MemoryResponse _$result;
    try {
      _$result = _$v ??
          _$MemoryResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'MemoryResponse', 'id'),
            title: BuiltValueNullFieldError.checkNotNull(
                title, r'MemoryResponse', 'title'),
            outputType: BuiltValueNullFieldError.checkNotNull(
                outputType, r'MemoryResponse', 'outputType'),
            status: BuiltValueNullFieldError.checkNotNull(
                status, r'MemoryResponse', 'status'),
            generatedAt: BuiltValueNullFieldError.checkNotNull(
                generatedAt, r'MemoryResponse', 'generatedAt'),
            createdBy: _createdBy?.build(),
            pageCount: BuiltValueNullFieldError.checkNotNull(
                pageCount, r'MemoryResponse', 'pageCount'),
            photoCount: BuiltValueNullFieldError.checkNotNull(
                photoCount, r'MemoryResponse', 'photoCount'),
            textCount: BuiltValueNullFieldError.checkNotNull(
                textCount, r'MemoryResponse', 'textCount'),
            canDelete: BuiltValueNullFieldError.checkNotNull(
                canDelete, r'MemoryResponse', 'canDelete'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'createdBy';
        _createdBy?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MemoryResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

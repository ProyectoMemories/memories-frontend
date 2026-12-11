// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_album_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CreateAlbumRequest extends CreateAlbumRequest {
  @override
  final String name;
  @override
  final BaseCategory? baseCategory;
  @override
  final String? customCategory;
  @override
  final String? description;
  @override
  final Date? dateStart;
  @override
  final Date? dateEnd;

  factory _$CreateAlbumRequest(
          [void Function(CreateAlbumRequestBuilder)? updates]) =>
      (CreateAlbumRequestBuilder()..update(updates))._build();

  _$CreateAlbumRequest._(
      {required this.name,
      this.baseCategory,
      this.customCategory,
      this.description,
      this.dateStart,
      this.dateEnd})
      : super._();
  @override
  CreateAlbumRequest rebuild(
          void Function(CreateAlbumRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CreateAlbumRequestBuilder toBuilder() =>
      CreateAlbumRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CreateAlbumRequest &&
        name == other.name &&
        baseCategory == other.baseCategory &&
        customCategory == other.customCategory &&
        description == other.description &&
        dateStart == other.dateStart &&
        dateEnd == other.dateEnd;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, baseCategory.hashCode);
    _$hash = $jc(_$hash, customCategory.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, dateStart.hashCode);
    _$hash = $jc(_$hash, dateEnd.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CreateAlbumRequest')
          ..add('name', name)
          ..add('baseCategory', baseCategory)
          ..add('customCategory', customCategory)
          ..add('description', description)
          ..add('dateStart', dateStart)
          ..add('dateEnd', dateEnd))
        .toString();
  }
}

class CreateAlbumRequestBuilder
    implements Builder<CreateAlbumRequest, CreateAlbumRequestBuilder> {
  _$CreateAlbumRequest? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  BaseCategory? _baseCategory;
  BaseCategory? get baseCategory => _$this._baseCategory;
  set baseCategory(BaseCategory? baseCategory) =>
      _$this._baseCategory = baseCategory;

  String? _customCategory;
  String? get customCategory => _$this._customCategory;
  set customCategory(String? customCategory) =>
      _$this._customCategory = customCategory;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  Date? _dateStart;
  Date? get dateStart => _$this._dateStart;
  set dateStart(Date? dateStart) => _$this._dateStart = dateStart;

  Date? _dateEnd;
  Date? get dateEnd => _$this._dateEnd;
  set dateEnd(Date? dateEnd) => _$this._dateEnd = dateEnd;

  CreateAlbumRequestBuilder() {
    CreateAlbumRequest._defaults(this);
  }

  CreateAlbumRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _baseCategory = $v.baseCategory;
      _customCategory = $v.customCategory;
      _description = $v.description;
      _dateStart = $v.dateStart;
      _dateEnd = $v.dateEnd;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CreateAlbumRequest other) {
    _$v = other as _$CreateAlbumRequest;
  }

  @override
  void update(void Function(CreateAlbumRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CreateAlbumRequest build() => _build();

  _$CreateAlbumRequest _build() {
    final _$result = _$v ??
        _$CreateAlbumRequest._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'CreateAlbumRequest', 'name'),
          baseCategory: baseCategory,
          customCategory: customCategory,
          description: description,
          dateStart: dateStart,
          dateEnd: dateEnd,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

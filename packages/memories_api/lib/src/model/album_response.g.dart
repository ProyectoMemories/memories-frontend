// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AlbumResponse extends AlbumResponse {
  @override
  final String id;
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
  @override
  final AlbumRole role;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final BuiltList<TagResponse> tags;

  factory _$AlbumResponse([void Function(AlbumResponseBuilder)? updates]) =>
      (AlbumResponseBuilder()..update(updates))._build();

  _$AlbumResponse._(
      {required this.id,
      required this.name,
      this.baseCategory,
      this.customCategory,
      this.description,
      this.dateStart,
      this.dateEnd,
      required this.role,
      required this.createdAt,
      required this.updatedAt,
      required this.tags})
      : super._();
  @override
  AlbumResponse rebuild(void Function(AlbumResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumResponseBuilder toBuilder() => AlbumResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumResponse &&
        id == other.id &&
        name == other.name &&
        baseCategory == other.baseCategory &&
        customCategory == other.customCategory &&
        description == other.description &&
        dateStart == other.dateStart &&
        dateEnd == other.dateEnd &&
        role == other.role &&
        createdAt == other.createdAt &&
        updatedAt == other.updatedAt &&
        tags == other.tags;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, baseCategory.hashCode);
    _$hash = $jc(_$hash, customCategory.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, dateStart.hashCode);
    _$hash = $jc(_$hash, dateEnd.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jc(_$hash, tags.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumResponse')
          ..add('id', id)
          ..add('name', name)
          ..add('baseCategory', baseCategory)
          ..add('customCategory', customCategory)
          ..add('description', description)
          ..add('dateStart', dateStart)
          ..add('dateEnd', dateEnd)
          ..add('role', role)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt)
          ..add('tags', tags))
        .toString();
  }
}

class AlbumResponseBuilder
    implements Builder<AlbumResponse, AlbumResponseBuilder> {
  _$AlbumResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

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

  AlbumRole? _role;
  AlbumRole? get role => _$this._role;
  set role(AlbumRole? role) => _$this._role = role;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  ListBuilder<TagResponse>? _tags;
  ListBuilder<TagResponse> get tags =>
      _$this._tags ??= ListBuilder<TagResponse>();
  set tags(ListBuilder<TagResponse>? tags) => _$this._tags = tags;

  AlbumResponseBuilder() {
    AlbumResponse._defaults(this);
  }

  AlbumResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _baseCategory = $v.baseCategory;
      _customCategory = $v.customCategory;
      _description = $v.description;
      _dateStart = $v.dateStart;
      _dateEnd = $v.dateEnd;
      _role = $v.role;
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _tags = $v.tags.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumResponse other) {
    _$v = other as _$AlbumResponse;
  }

  @override
  void update(void Function(AlbumResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumResponse build() => _build();

  _$AlbumResponse _build() {
    _$AlbumResponse _$result;
    try {
      _$result = _$v ??
          _$AlbumResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'AlbumResponse', 'id'),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'AlbumResponse', 'name'),
            baseCategory: baseCategory,
            customCategory: customCategory,
            description: description,
            dateStart: dateStart,
            dateEnd: dateEnd,
            role: BuiltValueNullFieldError.checkNotNull(
                role, r'AlbumResponse', 'role'),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'AlbumResponse', 'createdAt'),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
                updatedAt, r'AlbumResponse', 'updatedAt'),
            tags: tags.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'tags';
        tags.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AlbumResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

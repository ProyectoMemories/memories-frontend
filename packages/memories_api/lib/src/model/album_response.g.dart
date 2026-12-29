// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AlbumResponseCoverEnum _$albumResponseCoverEnum_photo =
    const AlbumResponseCoverEnum._('photo');
const AlbumResponseCoverEnum _$albumResponseCoverEnum_upload =
    const AlbumResponseCoverEnum._('upload');

AlbumResponseCoverEnum _$albumResponseCoverEnumValueOf(String name) {
  switch (name) {
    case 'photo':
      return _$albumResponseCoverEnum_photo;
    case 'upload':
      return _$albumResponseCoverEnum_upload;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AlbumResponseCoverEnum> _$albumResponseCoverEnumValues =
    BuiltSet<AlbumResponseCoverEnum>(const <AlbumResponseCoverEnum>[
  _$albumResponseCoverEnum_photo,
  _$albumResponseCoverEnum_upload,
]);

Serializer<AlbumResponseCoverEnum> _$albumResponseCoverEnumSerializer =
    _$AlbumResponseCoverEnumSerializer();

class _$AlbumResponseCoverEnumSerializer
    implements PrimitiveSerializer<AlbumResponseCoverEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'photo': 'photo',
    'upload': 'upload',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'photo': 'photo',
    'upload': 'upload',
  };

  @override
  final Iterable<Type> types = const <Type>[AlbumResponseCoverEnum];
  @override
  final String wireName = 'AlbumResponseCoverEnum';

  @override
  Object serialize(Serializers serializers, AlbumResponseCoverEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AlbumResponseCoverEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AlbumResponseCoverEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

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
  final AlbumResponseCoverEnum? cover;
  @override
  final String? coverPhotoId;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final BuiltList<TagResponse> tags;
  @override
  final int standaloneDescriptionCount;
  @override
  final int memoryCount;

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
      this.cover,
      this.coverPhotoId,
      required this.createdAt,
      required this.updatedAt,
      required this.tags,
      required this.standaloneDescriptionCount,
      required this.memoryCount})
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
        cover == other.cover &&
        coverPhotoId == other.coverPhotoId &&
        createdAt == other.createdAt &&
        updatedAt == other.updatedAt &&
        tags == other.tags &&
        standaloneDescriptionCount == other.standaloneDescriptionCount &&
        memoryCount == other.memoryCount;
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
    _$hash = $jc(_$hash, cover.hashCode);
    _$hash = $jc(_$hash, coverPhotoId.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jc(_$hash, tags.hashCode);
    _$hash = $jc(_$hash, standaloneDescriptionCount.hashCode);
    _$hash = $jc(_$hash, memoryCount.hashCode);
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
          ..add('cover', cover)
          ..add('coverPhotoId', coverPhotoId)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt)
          ..add('tags', tags)
          ..add('standaloneDescriptionCount', standaloneDescriptionCount)
          ..add('memoryCount', memoryCount))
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

  AlbumResponseCoverEnum? _cover;
  AlbumResponseCoverEnum? get cover => _$this._cover;
  set cover(AlbumResponseCoverEnum? cover) => _$this._cover = cover;

  String? _coverPhotoId;
  String? get coverPhotoId => _$this._coverPhotoId;
  set coverPhotoId(String? coverPhotoId) => _$this._coverPhotoId = coverPhotoId;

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

  int? _standaloneDescriptionCount;
  int? get standaloneDescriptionCount => _$this._standaloneDescriptionCount;
  set standaloneDescriptionCount(int? standaloneDescriptionCount) =>
      _$this._standaloneDescriptionCount = standaloneDescriptionCount;

  int? _memoryCount;
  int? get memoryCount => _$this._memoryCount;
  set memoryCount(int? memoryCount) => _$this._memoryCount = memoryCount;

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
      _cover = $v.cover;
      _coverPhotoId = $v.coverPhotoId;
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _tags = $v.tags.toBuilder();
      _standaloneDescriptionCount = $v.standaloneDescriptionCount;
      _memoryCount = $v.memoryCount;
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
            cover: cover,
            coverPhotoId: coverPhotoId,
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'AlbumResponse', 'createdAt'),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
                updatedAt, r'AlbumResponse', 'updatedAt'),
            tags: tags.build(),
            standaloneDescriptionCount: BuiltValueNullFieldError.checkNotNull(
                standaloneDescriptionCount,
                r'AlbumResponse',
                'standaloneDescriptionCount'),
            memoryCount: BuiltValueNullFieldError.checkNotNull(
                memoryCount, r'AlbumResponse', 'memoryCount'),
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

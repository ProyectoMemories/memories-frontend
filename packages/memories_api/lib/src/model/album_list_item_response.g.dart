// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_list_item_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AlbumListItemResponseCoverEnum _$albumListItemResponseCoverEnum_photo =
    const AlbumListItemResponseCoverEnum._('photo');
const AlbumListItemResponseCoverEnum _$albumListItemResponseCoverEnum_upload =
    const AlbumListItemResponseCoverEnum._('upload');

AlbumListItemResponseCoverEnum _$albumListItemResponseCoverEnumValueOf(
    String name) {
  switch (name) {
    case 'photo':
      return _$albumListItemResponseCoverEnum_photo;
    case 'upload':
      return _$albumListItemResponseCoverEnum_upload;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AlbumListItemResponseCoverEnum>
    _$albumListItemResponseCoverEnumValues = BuiltSet<
        AlbumListItemResponseCoverEnum>(const <AlbumListItemResponseCoverEnum>[
  _$albumListItemResponseCoverEnum_photo,
  _$albumListItemResponseCoverEnum_upload,
]);

Serializer<AlbumListItemResponseCoverEnum>
    _$albumListItemResponseCoverEnumSerializer =
    _$AlbumListItemResponseCoverEnumSerializer();

class _$AlbumListItemResponseCoverEnumSerializer
    implements PrimitiveSerializer<AlbumListItemResponseCoverEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'photo': 'photo',
    'upload': 'upload',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'photo': 'photo',
    'upload': 'upload',
  };

  @override
  final Iterable<Type> types = const <Type>[AlbumListItemResponseCoverEnum];
  @override
  final String wireName = 'AlbumListItemResponseCoverEnum';

  @override
  Object serialize(
          Serializers serializers, AlbumListItemResponseCoverEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AlbumListItemResponseCoverEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AlbumListItemResponseCoverEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AlbumListItemResponse extends AlbumListItemResponse {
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
  final AlbumListItemResponseCoverEnum? cover;
  @override
  final String? coverPhotoId;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final AlbumOwnerResponse owner;

  factory _$AlbumListItemResponse(
          [void Function(AlbumListItemResponseBuilder)? updates]) =>
      (AlbumListItemResponseBuilder()..update(updates))._build();

  _$AlbumListItemResponse._(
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
      required this.owner})
      : super._();
  @override
  AlbumListItemResponse rebuild(
          void Function(AlbumListItemResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AlbumListItemResponseBuilder toBuilder() =>
      AlbumListItemResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AlbumListItemResponse &&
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
        owner == other.owner;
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
    _$hash = $jc(_$hash, owner.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AlbumListItemResponse')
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
          ..add('owner', owner))
        .toString();
  }
}

class AlbumListItemResponseBuilder
    implements Builder<AlbumListItemResponse, AlbumListItemResponseBuilder> {
  _$AlbumListItemResponse? _$v;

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

  AlbumListItemResponseCoverEnum? _cover;
  AlbumListItemResponseCoverEnum? get cover => _$this._cover;
  set cover(AlbumListItemResponseCoverEnum? cover) => _$this._cover = cover;

  String? _coverPhotoId;
  String? get coverPhotoId => _$this._coverPhotoId;
  set coverPhotoId(String? coverPhotoId) => _$this._coverPhotoId = coverPhotoId;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  AlbumOwnerResponseBuilder? _owner;
  AlbumOwnerResponseBuilder get owner =>
      _$this._owner ??= AlbumOwnerResponseBuilder();
  set owner(AlbumOwnerResponseBuilder? owner) => _$this._owner = owner;

  AlbumListItemResponseBuilder() {
    AlbumListItemResponse._defaults(this);
  }

  AlbumListItemResponseBuilder get _$this {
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
      _owner = $v.owner.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AlbumListItemResponse other) {
    _$v = other as _$AlbumListItemResponse;
  }

  @override
  void update(void Function(AlbumListItemResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AlbumListItemResponse build() => _build();

  _$AlbumListItemResponse _build() {
    _$AlbumListItemResponse _$result;
    try {
      _$result = _$v ??
          _$AlbumListItemResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'AlbumListItemResponse', 'id'),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'AlbumListItemResponse', 'name'),
            baseCategory: baseCategory,
            customCategory: customCategory,
            description: description,
            dateStart: dateStart,
            dateEnd: dateEnd,
            role: BuiltValueNullFieldError.checkNotNull(
                role, r'AlbumListItemResponse', 'role'),
            cover: cover,
            coverPhotoId: coverPhotoId,
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'AlbumListItemResponse', 'createdAt'),
            updatedAt: BuiltValueNullFieldError.checkNotNull(
                updatedAt, r'AlbumListItemResponse', 'updatedAt'),
            owner: owner.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'owner';
        owner.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AlbumListItemResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

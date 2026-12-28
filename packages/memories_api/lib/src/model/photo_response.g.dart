// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PhotoResponseDatePrecisionEnum _$photoResponseDatePrecisionEnum_year =
    const PhotoResponseDatePrecisionEnum._('year');
const PhotoResponseDatePrecisionEnum _$photoResponseDatePrecisionEnum_month =
    const PhotoResponseDatePrecisionEnum._('month');
const PhotoResponseDatePrecisionEnum _$photoResponseDatePrecisionEnum_day =
    const PhotoResponseDatePrecisionEnum._('day');

PhotoResponseDatePrecisionEnum _$photoResponseDatePrecisionEnumValueOf(
    String name) {
  switch (name) {
    case 'year':
      return _$photoResponseDatePrecisionEnum_year;
    case 'month':
      return _$photoResponseDatePrecisionEnum_month;
    case 'day':
      return _$photoResponseDatePrecisionEnum_day;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PhotoResponseDatePrecisionEnum>
    _$photoResponseDatePrecisionEnumValues = BuiltSet<
        PhotoResponseDatePrecisionEnum>(const <PhotoResponseDatePrecisionEnum>[
  _$photoResponseDatePrecisionEnum_year,
  _$photoResponseDatePrecisionEnum_month,
  _$photoResponseDatePrecisionEnum_day,
]);

Serializer<PhotoResponseDatePrecisionEnum>
    _$photoResponseDatePrecisionEnumSerializer =
    _$PhotoResponseDatePrecisionEnumSerializer();

class _$PhotoResponseDatePrecisionEnumSerializer
    implements PrimitiveSerializer<PhotoResponseDatePrecisionEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'year': 'year',
    'month': 'month',
    'day': 'day',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'year': 'year',
    'month': 'month',
    'day': 'day',
  };

  @override
  final Iterable<Type> types = const <Type>[PhotoResponseDatePrecisionEnum];
  @override
  final String wireName = 'PhotoResponseDatePrecisionEnum';

  @override
  Object serialize(
          Serializers serializers, PhotoResponseDatePrecisionEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PhotoResponseDatePrecisionEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PhotoResponseDatePrecisionEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PhotoResponse extends PhotoResponse {
  @override
  final String id;
  @override
  final Date takenOn;
  @override
  final PhotoResponseDatePrecisionEnum datePrecision;
  @override
  final int widthPx;
  @override
  final int heightPx;
  @override
  final PhotoUploaderResponse? uploadedBy;
  @override
  final DateTime createdAt;
  @override
  final LocationResponse? location;
  @override
  final DescriptionResponse? description;

  factory _$PhotoResponse([void Function(PhotoResponseBuilder)? updates]) =>
      (PhotoResponseBuilder()..update(updates))._build();

  _$PhotoResponse._(
      {required this.id,
      required this.takenOn,
      required this.datePrecision,
      required this.widthPx,
      required this.heightPx,
      this.uploadedBy,
      required this.createdAt,
      this.location,
      this.description})
      : super._();
  @override
  PhotoResponse rebuild(void Function(PhotoResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PhotoResponseBuilder toBuilder() => PhotoResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PhotoResponse &&
        id == other.id &&
        takenOn == other.takenOn &&
        datePrecision == other.datePrecision &&
        widthPx == other.widthPx &&
        heightPx == other.heightPx &&
        uploadedBy == other.uploadedBy &&
        createdAt == other.createdAt &&
        location == other.location &&
        description == other.description;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, takenOn.hashCode);
    _$hash = $jc(_$hash, datePrecision.hashCode);
    _$hash = $jc(_$hash, widthPx.hashCode);
    _$hash = $jc(_$hash, heightPx.hashCode);
    _$hash = $jc(_$hash, uploadedBy.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, location.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PhotoResponse')
          ..add('id', id)
          ..add('takenOn', takenOn)
          ..add('datePrecision', datePrecision)
          ..add('widthPx', widthPx)
          ..add('heightPx', heightPx)
          ..add('uploadedBy', uploadedBy)
          ..add('createdAt', createdAt)
          ..add('location', location)
          ..add('description', description))
        .toString();
  }
}

class PhotoResponseBuilder
    implements Builder<PhotoResponse, PhotoResponseBuilder> {
  _$PhotoResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  Date? _takenOn;
  Date? get takenOn => _$this._takenOn;
  set takenOn(Date? takenOn) => _$this._takenOn = takenOn;

  PhotoResponseDatePrecisionEnum? _datePrecision;
  PhotoResponseDatePrecisionEnum? get datePrecision => _$this._datePrecision;
  set datePrecision(PhotoResponseDatePrecisionEnum? datePrecision) =>
      _$this._datePrecision = datePrecision;

  int? _widthPx;
  int? get widthPx => _$this._widthPx;
  set widthPx(int? widthPx) => _$this._widthPx = widthPx;

  int? _heightPx;
  int? get heightPx => _$this._heightPx;
  set heightPx(int? heightPx) => _$this._heightPx = heightPx;

  PhotoUploaderResponseBuilder? _uploadedBy;
  PhotoUploaderResponseBuilder get uploadedBy =>
      _$this._uploadedBy ??= PhotoUploaderResponseBuilder();
  set uploadedBy(PhotoUploaderResponseBuilder? uploadedBy) =>
      _$this._uploadedBy = uploadedBy;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  LocationResponseBuilder? _location;
  LocationResponseBuilder get location =>
      _$this._location ??= LocationResponseBuilder();
  set location(LocationResponseBuilder? location) =>
      _$this._location = location;

  DescriptionResponseBuilder? _description;
  DescriptionResponseBuilder get description =>
      _$this._description ??= DescriptionResponseBuilder();
  set description(DescriptionResponseBuilder? description) =>
      _$this._description = description;

  PhotoResponseBuilder() {
    PhotoResponse._defaults(this);
  }

  PhotoResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _takenOn = $v.takenOn;
      _datePrecision = $v.datePrecision;
      _widthPx = $v.widthPx;
      _heightPx = $v.heightPx;
      _uploadedBy = $v.uploadedBy?.toBuilder();
      _createdAt = $v.createdAt;
      _location = $v.location?.toBuilder();
      _description = $v.description?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PhotoResponse other) {
    _$v = other as _$PhotoResponse;
  }

  @override
  void update(void Function(PhotoResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PhotoResponse build() => _build();

  _$PhotoResponse _build() {
    _$PhotoResponse _$result;
    try {
      _$result = _$v ??
          _$PhotoResponse._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'PhotoResponse', 'id'),
            takenOn: BuiltValueNullFieldError.checkNotNull(
                takenOn, r'PhotoResponse', 'takenOn'),
            datePrecision: BuiltValueNullFieldError.checkNotNull(
                datePrecision, r'PhotoResponse', 'datePrecision'),
            widthPx: BuiltValueNullFieldError.checkNotNull(
                widthPx, r'PhotoResponse', 'widthPx'),
            heightPx: BuiltValueNullFieldError.checkNotNull(
                heightPx, r'PhotoResponse', 'heightPx'),
            uploadedBy: _uploadedBy?.build(),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'PhotoResponse', 'createdAt'),
            location: _location?.build(),
            description: _description?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'uploadedBy';
        _uploadedBy?.build();

        _$failedField = 'location';
        _location?.build();
        _$failedField = 'description';
        _description?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PhotoResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

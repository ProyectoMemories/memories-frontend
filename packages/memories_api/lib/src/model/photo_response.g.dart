// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PhotoResponse extends PhotoResponse {
  @override
  final String id;
  @override
  final Date takenOn;
  @override
  final bool dayKnown;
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

  factory _$PhotoResponse([void Function(PhotoResponseBuilder)? updates]) =>
      (PhotoResponseBuilder()..update(updates))._build();

  _$PhotoResponse._(
      {required this.id,
      required this.takenOn,
      required this.dayKnown,
      required this.widthPx,
      required this.heightPx,
      this.uploadedBy,
      required this.createdAt,
      this.location})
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
        dayKnown == other.dayKnown &&
        widthPx == other.widthPx &&
        heightPx == other.heightPx &&
        uploadedBy == other.uploadedBy &&
        createdAt == other.createdAt &&
        location == other.location;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, takenOn.hashCode);
    _$hash = $jc(_$hash, dayKnown.hashCode);
    _$hash = $jc(_$hash, widthPx.hashCode);
    _$hash = $jc(_$hash, heightPx.hashCode);
    _$hash = $jc(_$hash, uploadedBy.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, location.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PhotoResponse')
          ..add('id', id)
          ..add('takenOn', takenOn)
          ..add('dayKnown', dayKnown)
          ..add('widthPx', widthPx)
          ..add('heightPx', heightPx)
          ..add('uploadedBy', uploadedBy)
          ..add('createdAt', createdAt)
          ..add('location', location))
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

  bool? _dayKnown;
  bool? get dayKnown => _$this._dayKnown;
  set dayKnown(bool? dayKnown) => _$this._dayKnown = dayKnown;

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

  PhotoResponseBuilder() {
    PhotoResponse._defaults(this);
  }

  PhotoResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _takenOn = $v.takenOn;
      _dayKnown = $v.dayKnown;
      _widthPx = $v.widthPx;
      _heightPx = $v.heightPx;
      _uploadedBy = $v.uploadedBy?.toBuilder();
      _createdAt = $v.createdAt;
      _location = $v.location?.toBuilder();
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
            dayKnown: BuiltValueNullFieldError.checkNotNull(
                dayKnown, r'PhotoResponse', 'dayKnown'),
            widthPx: BuiltValueNullFieldError.checkNotNull(
                widthPx, r'PhotoResponse', 'widthPx'),
            heightPx: BuiltValueNullFieldError.checkNotNull(
                heightPx, r'PhotoResponse', 'heightPx'),
            uploadedBy: _uploadedBy?.build(),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'PhotoResponse', 'createdAt'),
            location: _location?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'uploadedBy';
        _uploadedBy?.build();

        _$failedField = 'location';
        _location?.build();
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

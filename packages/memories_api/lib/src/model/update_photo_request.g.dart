// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_photo_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UpdatePhotoRequest extends UpdatePhotoRequest {
  @override
  final int? year;
  @override
  final int? month;
  @override
  final int? day;
  @override
  final LocationRequest? location;

  factory _$UpdatePhotoRequest(
          [void Function(UpdatePhotoRequestBuilder)? updates]) =>
      (UpdatePhotoRequestBuilder()..update(updates))._build();

  _$UpdatePhotoRequest._({this.year, this.month, this.day, this.location})
      : super._();
  @override
  UpdatePhotoRequest rebuild(
          void Function(UpdatePhotoRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UpdatePhotoRequestBuilder toBuilder() =>
      UpdatePhotoRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UpdatePhotoRequest &&
        year == other.year &&
        month == other.month &&
        day == other.day &&
        location == other.location;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, year.hashCode);
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jc(_$hash, day.hashCode);
    _$hash = $jc(_$hash, location.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UpdatePhotoRequest')
          ..add('year', year)
          ..add('month', month)
          ..add('day', day)
          ..add('location', location))
        .toString();
  }
}

class UpdatePhotoRequestBuilder
    implements Builder<UpdatePhotoRequest, UpdatePhotoRequestBuilder> {
  _$UpdatePhotoRequest? _$v;

  int? _year;
  int? get year => _$this._year;
  set year(int? year) => _$this._year = year;

  int? _month;
  int? get month => _$this._month;
  set month(int? month) => _$this._month = month;

  int? _day;
  int? get day => _$this._day;
  set day(int? day) => _$this._day = day;

  LocationRequestBuilder? _location;
  LocationRequestBuilder get location =>
      _$this._location ??= LocationRequestBuilder();
  set location(LocationRequestBuilder? location) => _$this._location = location;

  UpdatePhotoRequestBuilder() {
    UpdatePhotoRequest._defaults(this);
  }

  UpdatePhotoRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _year = $v.year;
      _month = $v.month;
      _day = $v.day;
      _location = $v.location?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UpdatePhotoRequest other) {
    _$v = other as _$UpdatePhotoRequest;
  }

  @override
  void update(void Function(UpdatePhotoRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UpdatePhotoRequest build() => _build();

  _$UpdatePhotoRequest _build() {
    _$UpdatePhotoRequest _$result;
    try {
      _$result = _$v ??
          _$UpdatePhotoRequest._(
            year: year,
            month: month,
            day: day,
            location: _location?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'location';
        _location?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'UpdatePhotoRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

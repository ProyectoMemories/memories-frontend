// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PlaceResponse extends PlaceResponse {
  @override
  final String name;
  @override
  final String detail;
  @override
  final num latitude;
  @override
  final num longitude;

  factory _$PlaceResponse([void Function(PlaceResponseBuilder)? updates]) =>
      (PlaceResponseBuilder()..update(updates))._build();

  _$PlaceResponse._(
      {required this.name,
      required this.detail,
      required this.latitude,
      required this.longitude})
      : super._();
  @override
  PlaceResponse rebuild(void Function(PlaceResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlaceResponseBuilder toBuilder() => PlaceResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlaceResponse &&
        name == other.name &&
        detail == other.detail &&
        latitude == other.latitude &&
        longitude == other.longitude;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, detail.hashCode);
    _$hash = $jc(_$hash, latitude.hashCode);
    _$hash = $jc(_$hash, longitude.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PlaceResponse')
          ..add('name', name)
          ..add('detail', detail)
          ..add('latitude', latitude)
          ..add('longitude', longitude))
        .toString();
  }
}

class PlaceResponseBuilder
    implements Builder<PlaceResponse, PlaceResponseBuilder> {
  _$PlaceResponse? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _detail;
  String? get detail => _$this._detail;
  set detail(String? detail) => _$this._detail = detail;

  num? _latitude;
  num? get latitude => _$this._latitude;
  set latitude(num? latitude) => _$this._latitude = latitude;

  num? _longitude;
  num? get longitude => _$this._longitude;
  set longitude(num? longitude) => _$this._longitude = longitude;

  PlaceResponseBuilder() {
    PlaceResponse._defaults(this);
  }

  PlaceResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _detail = $v.detail;
      _latitude = $v.latitude;
      _longitude = $v.longitude;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlaceResponse other) {
    _$v = other as _$PlaceResponse;
  }

  @override
  void update(void Function(PlaceResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlaceResponse build() => _build();

  _$PlaceResponse _build() {
    final _$result = _$v ??
        _$PlaceResponse._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'PlaceResponse', 'name'),
          detail: BuiltValueNullFieldError.checkNotNull(
              detail, r'PlaceResponse', 'detail'),
          latitude: BuiltValueNullFieldError.checkNotNull(
              latitude, r'PlaceResponse', 'latitude'),
          longitude: BuiltValueNullFieldError.checkNotNull(
              longitude, r'PlaceResponse', 'longitude'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

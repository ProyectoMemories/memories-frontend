// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo_order.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PhotoOrder _$takenDesc = const PhotoOrder._('takenDesc');
const PhotoOrder _$takenAsc = const PhotoOrder._('takenAsc');
const PhotoOrder _$uploadedDesc = const PhotoOrder._('uploadedDesc');
const PhotoOrder _$custom = const PhotoOrder._('custom');

PhotoOrder _$valueOf(String name) {
  switch (name) {
    case 'takenDesc':
      return _$takenDesc;
    case 'takenAsc':
      return _$takenAsc;
    case 'uploadedDesc':
      return _$uploadedDesc;
    case 'custom':
      return _$custom;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PhotoOrder> _$values = BuiltSet<PhotoOrder>(const <PhotoOrder>[
  _$takenDesc,
  _$takenAsc,
  _$uploadedDesc,
  _$custom,
]);

class _$PhotoOrderMeta {
  const _$PhotoOrderMeta();
  PhotoOrder get takenDesc => _$takenDesc;
  PhotoOrder get takenAsc => _$takenAsc;
  PhotoOrder get uploadedDesc => _$uploadedDesc;
  PhotoOrder get custom => _$custom;
  PhotoOrder valueOf(String name) => _$valueOf(name);
  BuiltSet<PhotoOrder> get values => _$values;
}

abstract class _$PhotoOrderMixin {
  // ignore: non_constant_identifier_names
  _$PhotoOrderMeta get PhotoOrder => const _$PhotoOrderMeta();
}

Serializer<PhotoOrder> _$photoOrderSerializer = _$PhotoOrderSerializer();

class _$PhotoOrderSerializer implements PrimitiveSerializer<PhotoOrder> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'takenDesc': 'taken_desc',
    'takenAsc': 'taken_asc',
    'uploadedDesc': 'uploaded_desc',
    'custom': 'custom',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'taken_desc': 'takenDesc',
    'taken_asc': 'takenAsc',
    'uploaded_desc': 'uploadedDesc',
    'custom': 'custom',
  };

  @override
  final Iterable<Type> types = const <Type>[PhotoOrder];
  @override
  final String wireName = 'PhotoOrder';

  @override
  Object serialize(Serializers serializers, PhotoOrder object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PhotoOrder deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PhotoOrder.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

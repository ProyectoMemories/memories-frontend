// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_category.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const BaseCategory _$family = const BaseCategory._('family');
const BaseCategory _$friends = const BaseCategory._('friends');
const BaseCategory _$partner = const BaseCategory._('partner');
const BaseCategory _$travel = const BaseCategory._('travel');
const BaseCategory _$celebrations = const BaseCategory._('celebrations');
const BaseCategory _$studies = const BaseCategory._('studies');
const BaseCategory _$work = const BaseCategory._('work');
const BaseCategory _$personal = const BaseCategory._('personal');

BaseCategory _$valueOf(String name) {
  switch (name) {
    case 'family':
      return _$family;
    case 'friends':
      return _$friends;
    case 'partner':
      return _$partner;
    case 'travel':
      return _$travel;
    case 'celebrations':
      return _$celebrations;
    case 'studies':
      return _$studies;
    case 'work':
      return _$work;
    case 'personal':
      return _$personal;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<BaseCategory> _$values =
    BuiltSet<BaseCategory>(const <BaseCategory>[
  _$family,
  _$friends,
  _$partner,
  _$travel,
  _$celebrations,
  _$studies,
  _$work,
  _$personal,
]);

class _$BaseCategoryMeta {
  const _$BaseCategoryMeta();
  BaseCategory get family => _$family;
  BaseCategory get friends => _$friends;
  BaseCategory get partner => _$partner;
  BaseCategory get travel => _$travel;
  BaseCategory get celebrations => _$celebrations;
  BaseCategory get studies => _$studies;
  BaseCategory get work => _$work;
  BaseCategory get personal => _$personal;
  BaseCategory valueOf(String name) => _$valueOf(name);
  BuiltSet<BaseCategory> get values => _$values;
}

abstract class _$BaseCategoryMixin {
  // ignore: non_constant_identifier_names
  _$BaseCategoryMeta get BaseCategory => const _$BaseCategoryMeta();
}

Serializer<BaseCategory> _$baseCategorySerializer = _$BaseCategorySerializer();

class _$BaseCategorySerializer implements PrimitiveSerializer<BaseCategory> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'family': 'family',
    'friends': 'friends',
    'partner': 'partner',
    'travel': 'travel',
    'celebrations': 'celebrations',
    'studies': 'studies',
    'work': 'work',
    'personal': 'personal',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'family': 'family',
    'friends': 'friends',
    'partner': 'partner',
    'travel': 'travel',
    'celebrations': 'celebrations',
    'studies': 'studies',
    'work': 'work',
    'personal': 'personal',
  };

  @override
  final Iterable<Type> types = const <Type>[BaseCategory];
  @override
  final String wireName = 'BaseCategory';

  @override
  Object serialize(Serializers serializers, BaseCategory object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  BaseCategory deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      BaseCategory.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

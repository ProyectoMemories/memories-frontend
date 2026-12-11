//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'base_category.g.dart';

/// Las 8 categorías base (RN-22). La app muestra el texto en español.
class BaseCategory extends EnumClass {
  @BuiltValueEnumConst(wireName: r'family')
  static const BaseCategory family = _$family;
  @BuiltValueEnumConst(wireName: r'friends')
  static const BaseCategory friends = _$friends;
  @BuiltValueEnumConst(wireName: r'partner')
  static const BaseCategory partner = _$partner;
  @BuiltValueEnumConst(wireName: r'travel')
  static const BaseCategory travel = _$travel;
  @BuiltValueEnumConst(wireName: r'celebrations')
  static const BaseCategory celebrations = _$celebrations;
  @BuiltValueEnumConst(wireName: r'studies')
  static const BaseCategory studies = _$studies;
  @BuiltValueEnumConst(wireName: r'work')
  static const BaseCategory work = _$work;
  @BuiltValueEnumConst(wireName: r'personal')
  static const BaseCategory personal = _$personal;

  static Serializer<BaseCategory> get serializer => _$baseCategorySerializer;

  const BaseCategory._(String name) : super(name);

  static BuiltSet<BaseCategory> get values => _$values;
  static BaseCategory valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class BaseCategoryMixin = Object with _$BaseCategoryMixin;

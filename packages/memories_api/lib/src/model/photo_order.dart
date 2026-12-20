//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'photo_order.g.dart';

/// En qué orden se ven las fotos del álbum (RN-87, D103).
class PhotoOrder extends EnumClass {
  @BuiltValueEnumConst(wireName: r'taken_desc')
  static const PhotoOrder takenDesc = _$takenDesc;
  @BuiltValueEnumConst(wireName: r'taken_asc')
  static const PhotoOrder takenAsc = _$takenAsc;
  @BuiltValueEnumConst(wireName: r'uploaded_desc')
  static const PhotoOrder uploadedDesc = _$uploadedDesc;
  @BuiltValueEnumConst(wireName: r'custom')
  static const PhotoOrder custom = _$custom;

  static Serializer<PhotoOrder> get serializer => _$photoOrderSerializer;

  const PhotoOrder._(String name) : super(name);

  static BuiltSet<PhotoOrder> get values => _$values;
  static PhotoOrder valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class PhotoOrderMixin = Object with _$PhotoOrderMixin;

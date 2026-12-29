//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'memory_output.g.dart';

class MemoryOutput extends EnumClass {
  @BuiltValueEnumConst(wireName: r'collage')
  static const MemoryOutput collage = _$collage;
  @BuiltValueEnumConst(wireName: r'book')
  static const MemoryOutput book = _$book;

  static Serializer<MemoryOutput> get serializer => _$memoryOutputSerializer;

  const MemoryOutput._(String name) : super(name);

  static BuiltSet<MemoryOutput> get values => _$values;
  static MemoryOutput valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class MemoryOutputMixin = Object with _$MemoryOutputMixin;

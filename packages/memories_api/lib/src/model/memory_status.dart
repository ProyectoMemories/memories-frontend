//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'memory_status.g.dart';

class MemoryStatus extends EnumClass {
  @BuiltValueEnumConst(wireName: r'generating')
  static const MemoryStatus generating = _$generating;
  @BuiltValueEnumConst(wireName: r'ready')
  static const MemoryStatus ready = _$ready;
  @BuiltValueEnumConst(wireName: r'failed')
  static const MemoryStatus failed = _$failed;

  static Serializer<MemoryStatus> get serializer => _$memoryStatusSerializer;

  const MemoryStatus._(String name) : super(name);

  static BuiltSet<MemoryStatus> get values => _$values;
  static MemoryStatus valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class MemoryStatusMixin = Object with _$MemoryStatusMixin;

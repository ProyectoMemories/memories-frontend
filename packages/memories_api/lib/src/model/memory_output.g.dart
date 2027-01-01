// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_output.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MemoryOutput _$collage = const MemoryOutput._('collage');
const MemoryOutput _$book = const MemoryOutput._('book');

MemoryOutput _$valueOf(String name) {
  switch (name) {
    case 'collage':
      return _$collage;
    case 'book':
      return _$book;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MemoryOutput> _$values =
    BuiltSet<MemoryOutput>(const <MemoryOutput>[
  _$collage,
  _$book,
]);

class _$MemoryOutputMeta {
  const _$MemoryOutputMeta();
  MemoryOutput get collage => _$collage;
  MemoryOutput get book => _$book;
  MemoryOutput valueOf(String name) => _$valueOf(name);
  BuiltSet<MemoryOutput> get values => _$values;
}

abstract class _$MemoryOutputMixin {
  // ignore: non_constant_identifier_names
  _$MemoryOutputMeta get MemoryOutput => const _$MemoryOutputMeta();
}

Serializer<MemoryOutput> _$memoryOutputSerializer = _$MemoryOutputSerializer();

class _$MemoryOutputSerializer implements PrimitiveSerializer<MemoryOutput> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'collage': 'collage',
    'book': 'book',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'collage': 'collage',
    'book': 'book',
  };

  @override
  final Iterable<Type> types = const <Type>[MemoryOutput];
  @override
  final String wireName = 'MemoryOutput';

  @override
  Object serialize(Serializers serializers, MemoryOutput object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MemoryOutput deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MemoryOutput.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

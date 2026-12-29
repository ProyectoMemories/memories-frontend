// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_status.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MemoryStatus _$generating = const MemoryStatus._('generating');
const MemoryStatus _$ready = const MemoryStatus._('ready');
const MemoryStatus _$failed = const MemoryStatus._('failed');

MemoryStatus _$valueOf(String name) {
  switch (name) {
    case 'generating':
      return _$generating;
    case 'ready':
      return _$ready;
    case 'failed':
      return _$failed;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MemoryStatus> _$values =
    BuiltSet<MemoryStatus>(const <MemoryStatus>[
  _$generating,
  _$ready,
  _$failed,
]);

class _$MemoryStatusMeta {
  const _$MemoryStatusMeta();
  MemoryStatus get generating => _$generating;
  MemoryStatus get ready => _$ready;
  MemoryStatus get failed => _$failed;
  MemoryStatus valueOf(String name) => _$valueOf(name);
  BuiltSet<MemoryStatus> get values => _$values;
}

abstract class _$MemoryStatusMixin {
  // ignore: non_constant_identifier_names
  _$MemoryStatusMeta get MemoryStatus => const _$MemoryStatusMeta();
}

Serializer<MemoryStatus> _$memoryStatusSerializer = _$MemoryStatusSerializer();

class _$MemoryStatusSerializer implements PrimitiveSerializer<MemoryStatus> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'generating': 'generating',
    'ready': 'ready',
    'failed': 'failed',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'generating': 'generating',
    'ready': 'ready',
    'failed': 'failed',
  };

  @override
  final Iterable<Type> types = const <Type>[MemoryStatus];
  @override
  final String wireName = 'MemoryStatus';

  @override
  Object serialize(Serializers serializers, MemoryStatus object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MemoryStatus deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MemoryStatus.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

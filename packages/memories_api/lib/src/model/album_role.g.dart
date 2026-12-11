// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_role.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AlbumRole _$owner = const AlbumRole._('owner');
const AlbumRole _$editor = const AlbumRole._('editor');
const AlbumRole _$viewer = const AlbumRole._('viewer');

AlbumRole _$valueOf(String name) {
  switch (name) {
    case 'owner':
      return _$owner;
    case 'editor':
      return _$editor;
    case 'viewer':
      return _$viewer;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AlbumRole> _$values = BuiltSet<AlbumRole>(const <AlbumRole>[
  _$owner,
  _$editor,
  _$viewer,
]);

class _$AlbumRoleMeta {
  const _$AlbumRoleMeta();
  AlbumRole get owner => _$owner;
  AlbumRole get editor => _$editor;
  AlbumRole get viewer => _$viewer;
  AlbumRole valueOf(String name) => _$valueOf(name);
  BuiltSet<AlbumRole> get values => _$values;
}

abstract class _$AlbumRoleMixin {
  // ignore: non_constant_identifier_names
  _$AlbumRoleMeta get AlbumRole => const _$AlbumRoleMeta();
}

Serializer<AlbumRole> _$albumRoleSerializer = _$AlbumRoleSerializer();

class _$AlbumRoleSerializer implements PrimitiveSerializer<AlbumRole> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'owner': 'owner',
    'editor': 'editor',
    'viewer': 'viewer',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'owner': 'owner',
    'editor': 'editor',
    'viewer': 'viewer',
  };

  @override
  final Iterable<Type> types = const <Type>[AlbumRole];
  @override
  final String wireName = 'AlbumRole';

  @override
  Object serialize(Serializers serializers, AlbumRole object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AlbumRole deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AlbumRole.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

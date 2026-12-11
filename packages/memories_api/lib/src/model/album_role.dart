//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'album_role.g.dart';

/// Rol de una cuenta en un álbum (RN-03).
class AlbumRole extends EnumClass {
  @BuiltValueEnumConst(wireName: r'owner')
  static const AlbumRole owner = _$owner;
  @BuiltValueEnumConst(wireName: r'editor')
  static const AlbumRole editor = _$editor;
  @BuiltValueEnumConst(wireName: r'viewer')
  static const AlbumRole viewer = _$viewer;

  static Serializer<AlbumRole> get serializer => _$albumRoleSerializer;

  const AlbumRole._(String name) : super(name);

  static BuiltSet<AlbumRole> get values => _$values;
  static AlbumRole valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class AlbumRoleMixin = Object with _$AlbumRoleMixin;

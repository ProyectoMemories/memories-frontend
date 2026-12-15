// Dobles de los miembros (A3b), compartidos por los tests.
import 'package:memories/repositories/album.dart';
import 'package:memories/repositories/members_repository.dart';

AlbumMember fakeMember(
  String firstName, {
  AlbumRole role = AlbumRole.editor,
  String? username,
  String paternalSurname = 'Ríos',
}) => AlbumMember(
  userId: 'u-$firstName',
  firstName: firstName,
  paternalSurname: paternalSurname,
  username: username ?? firstName.toLowerCase(),
  role: role,
);

final fakeOwner = fakeMember(
  'Victor',
  role: AlbumRole.owner,
  username: 'victor',
);

/// Doble del repositorio: responde lo que el test indique y guarda los
/// pedidos.
class FakeMembersRepository implements MembersRepository {
  Future<List<AlbumMember>> Function(String albumId) onMembers = (_) async => [
    fakeOwner,
    fakeMember('Ana'),
    fakeMember('Luis', role: AlbumRole.viewer),
  ];
  Future<AlbumMember> Function(String userId, AlbumRole role) onChangeRole = (
    userId,
    role,
  ) async => fakeMember(userId.replaceFirst('u-', ''), role: role);
  Future<void> Function(String userId) onRemove = (_) async {};
  Future<void> Function(String albumId) onLeave = (_) async {};

  int listed = 0;
  final List<(String, AlbumRole)> changed = [];
  final List<String> removed = [];
  final List<String> left = [];

  @override
  Future<List<AlbumMember>> members(String albumId) {
    listed++;
    return onMembers(albumId);
  }

  @override
  Future<AlbumMember> changeRole(
    String albumId,
    String userId,
    AlbumRole role,
  ) {
    changed.add((userId, role));
    return onChangeRole(userId, role);
  }

  @override
  Future<void> remove(String albumId, String userId) {
    removed.add(userId);
    return onRemove(userId);
  }

  @override
  Future<void> leave(String albumId) {
    left.add(albumId);
    return onLeave(albumId);
  }
}

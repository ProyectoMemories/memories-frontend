/// Miembros del álbum sin tipos del cliente generado (design.md §11.1).
library;

import 'album.dart';

/// Una persona del álbum como la ven los demás: sin correo (RN-78).
class AlbumMember {
  const AlbumMember({
    required this.userId,
    required this.firstName,
    required this.paternalSurname,
    required this.username,
    required this.role,
  });

  final String userId;
  final String firstName;
  final String paternalSurname;
  final String username;
  final AlbumRole role;

  String get fullName => '$firstName $paternalSurname';

  bool get isOwner => role == AlbumRole.owner;

  AlbumMember withRole(AlbumRole role) => AlbumMember(
    userId: userId,
    firstName: firstName,
    paternalSurname: paternalSurname,
    username: username,
    role: role,
  );

  @override
  bool operator ==(Object other) =>
      other is AlbumMember &&
      other.userId == userId &&
      other.firstName == firstName &&
      other.paternalSurname == paternalSurname &&
      other.username == username &&
      other.role == role;

  @override
  int get hashCode =>
      Object.hash(userId, firstName, paternalSurname, username, role);
}

import 'album.dart';

/// Invitación pendiente de un álbum (HU-11). Solo la ve el dueño (RN-78).
class Invitation {
  const Invitation({
    required this.id,
    required this.email,
    required this.role,
    required this.expiresAt,
  });

  final String id;
  final String email;
  final AlbumRole role;
  final DateTime expiresAt;
}

/// Quien invita, sin su correo (RN-78).
class Inviter {
  const Inviter({
    required this.firstName,
    required this.paternalSurname,
    required this.username,
  });

  final String firstName;
  final String paternalSurname;
  final String username;

  String get fullName => '$firstName $paternalSurname';
}

/// Lo que ve la persona invitada antes de aceptar (HU-12, D96 P3).
class InvitationPreview {
  const InvitationPreview({
    required this.albumId,
    required this.albumName,
    required this.role,
    required this.invitedBy,
    required this.expiresAt,
  });

  final String albumId;
  final String albumName;
  final AlbumRole role;

  /// Null si la cuenta que invitó ya no existe.
  final Inviter? invitedBy;
  final DateTime expiresAt;
}

/// Resultado de aceptar: el álbum y el rol con que quedé (el que ya tenía,
/// si era miembro).
class JoinedAlbum {
  const JoinedAlbum({required this.albumId, required this.role});

  final String albumId;
  final AlbumRole role;
}

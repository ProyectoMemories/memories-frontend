// Dobles de las invitaciones (A3), compartidos por los tests.
import 'package:memories/repositories/album.dart';
import 'package:memories/repositories/invitations_repository.dart';

final fakeExpiry = DateTime.utc(2026, 12, 12, 10);

Invitation fakeInvitation(
  String email, {
  String? id,
  AlbumRole role = AlbumRole.editor,
}) => Invitation(
  id: id ?? 'inv-$email',
  email: email,
  role: role,
  expiresAt: fakeExpiry,
);

InvitationPreview fakePreview({
  AlbumRole role = AlbumRole.editor,
  Inviter? invitedBy = const Inviter(
    firstName: 'Victor',
    paternalSurname: 'Vergara',
    username: 'victor',
  ),
}) => InvitationPreview(
  albumId: 'a1',
  albumName: 'Viaje a Cusco',
  role: role,
  invitedBy: invitedBy,
  expiresAt: fakeExpiry,
);

/// Doble del repositorio: responde lo que el test indique y guarda los
/// pedidos.
class FakeInvitationsRepository implements InvitationsRepository {
  Future<List<Invitation>> Function(String albumId) onPending = (_) async => [
    fakeInvitation('ana@correo.com'),
  ];
  Future<Invitation> Function(String albumId, String email, AlbumRole role)
  onInvite = (_, email, role) async =>
      fakeInvitation(email, id: 'nueva', role: role);
  Future<void> Function(String albumId, String id) onRevoke = (_, _) async {};
  Future<InvitationPreview> Function(String token) onPreview = (_) async =>
      fakePreview();
  Future<JoinedAlbum> Function(String token) onAccept = (_) async =>
      const JoinedAlbum(albumId: 'a1', role: AlbumRole.editor);

  final List<(String, String, AlbumRole)> invited = [];
  final List<String> revoked = [];
  final List<String> previewed = [];
  final List<String> accepted = [];

  @override
  Future<List<Invitation>> pending(String albumId) => onPending(albumId);

  @override
  Future<Invitation> invite(String albumId, String email, AlbumRole role) {
    invited.add((albumId, email, role));
    return onInvite(albumId, email, role);
  }

  @override
  Future<void> revoke(String albumId, String invitationId) {
    revoked.add(invitationId);
    return onRevoke(albumId, invitationId);
  }

  @override
  Future<InvitationPreview> preview(String token) {
    previewed.add(token);
    return onPreview(token);
  }

  @override
  Future<JoinedAlbum> accept(String token) {
    accepted.add(token);
    return onAccept(token);
  }
}

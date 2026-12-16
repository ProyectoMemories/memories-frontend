import '../../repositories/album.dart';
import '../../repositories/photo.dart';

/// Si se muestra "Borrar" en una foto: el dueño borra cualquiera; el editor,
/// solo las que subió (RN-54). Solo oculta el botón: decide la API.
///
/// Si la cuenta que la subió ya no existe ([Photo.uploadedBy] null), solo
/// el dueño puede borrarla.
bool canDeletePhoto(Album album, Photo photo, String? myUsername) {
  if (album.isOwner) return true;
  if (album.role == AlbumRole.viewer || myUsername == null) return false;
  return photo.uploadedBy?.username == myUsername;
}

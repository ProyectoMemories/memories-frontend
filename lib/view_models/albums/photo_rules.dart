import '../../repositories/album.dart';
import '../../repositories/photo.dart';

/// Si se muestran "Editar" y "Borrar" en una foto: el dueño cambia o borra
/// cualquiera; el editor, solo las que subió (RN-54, RN-83). Solo oculta los
/// botones: decide la API.
///
/// Si la cuenta que la subió ya no existe ([Photo.uploadedBy] null), solo
/// el dueño puede cambiarla o borrarla.
bool canChangePhoto(Album album, Photo photo, String? myUsername) {
  if (album.isOwner) return true;
  if (album.role == AlbumRole.viewer || myUsername == null) return false;
  return photo.uploadedBy?.username == myUsername;
}

/// Si se muestra "Escribir un texto" en una foto que todavía no tiene: lo
/// escriben quien la subió o el dueño (RN-91), las mismas personas que
/// cambian su fecha y lugar (RN-83). Con texto, mandan `canChange` y
/// `canDelete` de la API.
bool canWritePhotoText(Album album, Photo photo, String? myUsername) =>
    canChangePhoto(album, photo, myUsername);

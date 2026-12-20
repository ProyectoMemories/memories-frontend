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

/// Si se muestra "Ordenar a mano" (HU-30, RN-88, P5): el dueño siempre (al
/// guardar, el álbum pasa a "Personalizado"); el editor, solo si el álbum ya
/// está en "Personalizado", para no ordenar algo que nadie vería. El lector,
/// nunca. Solo oculta el botón: decide la API.
bool canArrange(Album album) => switch (album.role) {
  AlbumRole.owner => true,
  AlbumRole.editor => album.photoOrder == PhotoOrder.custom,
  AlbumRole.viewer => false,
};

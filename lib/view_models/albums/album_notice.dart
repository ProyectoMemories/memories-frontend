import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/album_member.dart';
import '../auth/session_notifier.dart';

/// Dónde se muestra el aviso: en Inicio, en el álbum, en sus miembros, en
/// una foto abierta o en los recuerdos del álbum.
enum AlbumNoticePlace { home, album, members, photo, memories }

typedef AlbumNoticeMessage = ({String text, AlbumNoticePlace place});

/// Aviso que se muestra al llegar a Inicio o al álbum después de crear,
/// editar o borrar ("Álbum creado", HU-02, HU-04 y HU-05). Vive fuera de la
/// ruta, como `profileNoticeProvider`; cada pantalla toma solo los suyos.
class AlbumNotice extends Notifier<AlbumNoticeMessage?> {
  @override
  AlbumNoticeMessage? build() {
    // Al cambiar la sesión se borra: no pasa a la cuenta siguiente.
    ref.watch(sessionProvider);
    return null;
  }

  void show(String text, AlbumNoticePlace place) =>
      state = (text: text, place: place);

  /// Devuelve el aviso de [place] y lo borra: se muestra una sola vez.
  String? take(AlbumNoticePlace place) {
    final message = state;
    if (message == null || message.place != place) return null;
    state = null;
    return message.text;
  }

  /// Avisa también si llega el mismo texto otra vez.
  @override
  bool updateShouldNotify(
    AlbumNoticeMessage? previous,
    AlbumNoticeMessage? next,
  ) => next != null;
}

final albumNoticeProvider = NotifierProvider<AlbumNotice, AlbumNoticeMessage?>(
  AlbumNotice.new,
);

const albumCreatedNotice = 'Álbum creado';
const albumUpdatedNotice = 'Álbum actualizado';
const albumDeletedNotice = 'Álbum borrado';
const invitationSentNotice = 'Invitación enviada · vence en 24 h';
const invitationRevokedNotice = 'Invitación anulada';
String joinedAlbumNotice(String albumName) => 'Ya eres parte de $albumName';
String roleChangedNotice(AlbumMember member) =>
    '${member.fullName} ahora es ${member.role.label}.';
String memberRemovedNotice(AlbumMember member) =>
    'Sacaste a ${member.fullName} del álbum.';
const memberGoneNotice = 'Esa persona ya no es miembro del álbum.';
String leftAlbumNotice(String albumName) => 'Saliste de $albumName.';
const photoDeletedNotice = 'Foto borrada.';
const coverUpdatedNotice = 'Portada actualizada.';
const coverRemovedNotice = 'Portada quitada.';
const photoGoneNotice = 'Esa foto ya no está en el álbum.';
const photoUpdatedNotice = 'Foto actualizada.';
const textSavedInAlbumNotice = 'Texto guardado en el álbum.';
const textSavedOnPhotoNotice = 'Texto guardado en la foto.';
const textChangedNotice = 'Texto corregido.';
const textDeletedNotice = 'Texto borrado.';
const textGoneNotice = 'Ese texto ya no está en el álbum.';

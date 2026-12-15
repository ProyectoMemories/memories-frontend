import '../../repositories/album.dart';

/// Cuánto falta para que venza una invitación (HU-11, HU-12). Se redondea
/// hacia abajo: "18 h" significa que quedan entre 18 y 19.
String expiresInText(DateTime expiresAt, DateTime now) {
  final left = expiresAt.difference(now);
  if (left <= Duration.zero) return 'Venció';
  if (left.inHours < 1) return 'Vence en menos de 1 h';
  return 'Vence en ${left.inHours} h';
}

/// Lo mismo para leer en voz alta ("18 horas").
String expiresInSpokenText(DateTime expiresAt, DateTime now) => expiresInText(
  expiresAt,
  now,
).replaceFirst(' 1 h', ' 1 hora').replaceFirst(RegExp(r' h$'), ' horas');

/// Qué permite cada rol al aceptar (V4AceptarInvitacion).
String roleAllows(AlbumRole role) => switch (role) {
  AlbumRole.owner => 'todo',
  AlbumRole.editor => 'podrás subir fotos y textos y generar recuerdos',
  AlbumRole.viewer => 'podrás ver y descargar',
};

/// Tope de personas por álbum: dueño, miembros e invitaciones pendientes
/// (RN-80). La API decide; la app solo lo muestra (P3 de A3b).
const maxPeoplePerAlbum = 10;

/// Personas que cuentan para el tope (RN-80): los miembros (dueño incluido)
/// y las invitaciones pendientes.
int albumPeopleCount(int members, int pending) => members + pending;

/// [people] cuenta al dueño, a los miembros y las pendientes.
bool isAlbumFull(int people) => people >= maxPeoplePerAlbum;

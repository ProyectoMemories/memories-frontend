// Recorrido completo de auth contra el backend local (specs/auth, design
// §1): registro (leyendo la política) → verificación → login → editar perfil
// (users, HU-02) → crear, editar, etiquetar y borrar un álbum (albums A1 y
// A2), invitar y anular (A3), ver las personas (A3b), y subir fotos,
// elegir, subir y quitar la portada, verla en Inicio y borrar una foto
// (A4a), ponerle lugar al subir, verlo y quitarlo con "Editar" (A4b),
// generar un collage, verlo, descargarlo y eliminarlo (memories M1) →
// cambiar
// contraseña → logout → recuperar la contraseña con
// el enlace del correo → reusar el enlace ya no sirve → desactivar la cuenta
// y volver a entrar (users, HU-03) → eliminarla y cancelar entrando (HU-04).
//
// Corre en el emulador y en Chrome con el Docker del backend levantado. Los
// comandos de los dos están en el README ("Recorrido completo"):
//   flutter test integration_test -d emulator-5554 \
//     --dart-define=API_BASE_URL=http://10.0.2.2:8001
//   flutter drive ... -d web-server (con chromedriver; ver README)
//
// Crea una cuenta nueva en cada corrida, con contraseñas de prueba que solo
// existen aquí. Los enlaces de los correos se leen de Mailpit. Las fotos no
// salen de la galería: un doble de `PhotoPicker` entrega PNG de 1 × 1. El
// buscador de lugares es un doble (la API real le preguntaría a Nominatim,
// que pide un contacto propio en el `.env`), y las teselas del mapa también,
// para no pedirle a OpenStreetMap en cada corrida.
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:memories/main.dart';
import 'package:memories/repositories/photo.dart';
import 'package:memories/repositories/photo_picker.dart';
import 'package:memories/repositories/places_repository.dart';
import 'package:memories/repositories/session/token_store.dart';
import 'package:memories/view_models/albums/download_photo_view_model.dart';
import 'package:memories/view_models/memories/download_memory_view_model.dart';
import 'package:memories/views/albums/album_card.dart';
import 'package:memories/views/albums/map_tiles.dart';
import 'package:memories/views/albums/photo_date_sheet.dart';
import 'package:memories/views/albums/photo_grid.dart';
import 'package:memories/views/albums/photo_place_card.dart';
import 'package:memories/views/albums/text_card.dart';
import 'package:memories/views/app_router.dart';
import 'package:memories/views/memories/choosable_tiles.dart';
import 'package:memories/views/widgets/app_checkbox_row.dart';
import 'package:memories/views/widgets/app_date_field.dart';
import 'package:memories/views/widgets/app_picker_field.dart';
import 'package:memories/views/widgets/app_text_field.dart';
import 'package:memories/views/widgets/date_wheel_sheet.dart';

/// Mailpit visto desde el emulador (en la PC es http://localhost:8025).
const _mailpitUrl = String.fromEnvironment(
  'MAILPIT_URL',
  defaultValue: 'http://10.0.2.2:8025',
);

/// Los dos tokens en memoria: el test no toca la sesión que la persona
/// tenga guardada en el Keystore del emulador.
class _InMemoryTokenStore implements TokenStore {
  SessionTokens? _tokens;

  @override
  Future<SessionTokens?> read() async => _tokens;

  @override
  Future<void> save(SessionTokens tokens) async => _tokens = tokens;

  @override
  Future<void> clear() async => _tokens = null;
}

/// PNG de 1 × 1 píxel: la API lo acepta como foto (RN-37).
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);

/// La galería del teléfono no se puede tocar desde la prueba: elegir fotos
/// entrega dos PNG, y elegir una, uno.
class _FakePhotoPicker implements PhotoPicker {
  PickedPhoto _photo(String name) =>
      PickedPhoto(name: name, bytes: Uint8List.fromList(_png));

  @override
  Future<PhotoPick> pickMany({int limit = PhotoPicker.maxPerBatch}) async =>
      PhotoPick(
        [_photo('playa.png'), _photo('cerro.png')].take(limit).toList(),
      );

  @override
  Future<PhotoPick> pickOne() async => PhotoPick([_photo('portada.png')]);
}

/// El buscador siempre encuentra Machu Picchu; la API guarda el lugar de
/// verdad al subir.
class _FakePlacesRepository implements PlacesRepository {
  static const _place = Place(
    name: 'Machu Picchu',
    detail: 'Aguas Calientes, Cusco, Perú',
    latitude: -13.163141,
    longitude: -72.544963,
  );

  @override
  Future<List<Place>> search(String query) async => const [_place];

  @override
  Future<Place?> reverse(double latitude, double longitude) async => _place;
}

/// Cada tesela es el mismo PNG de 1 × 1.
class _FakeTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(_png);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final suffix = DateTime.now().millisecondsSinceEpoch.toString();
  final username = 'it.$suffix';
  // Editar perfil lo cambia; desde ahí se entra con este.
  final newUsername = 'it.edit.$suffix';
  final email = 'it.$suffix@ejemplo.pe';
  const firstPassword = 'Recorrido-de-prueba-1';
  const secondPassword = 'Recorrido-de-prueba-2';
  const thirdPassword = 'Recorrido-de-prueba-3';

  testWidgets('registro, verificación, login, contraseñas y salir', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        tokenStoreProvider.overrideWithValue(_InMemoryTokenStore()),
        photoPickerProvider.overrideWithValue(_FakePhotoPicker()),
        placesRepositoryProvider.overrideWithValue(_FakePlacesRepository()),
        mapTilesProvider.overrideWithValue(_FakeTileProvider.new),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MemoriesApp(),
      ),
    );
    await _waitFor(tester, find.text('Entrar'));

    // Registro en dos pasos.
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Crear cuenta'));
    await _type(tester, 'Nombre', 'Prueba');
    await _type(tester, 'Apellido paterno', 'Recorrido');
    await _pickBirthDate(tester, '01/05/2000');
    await _tap(tester, find.text('Siguiente'));
    await _type(tester, 'Nombre de usuario', username);
    await _type(tester, 'Correo', email);
    await _type(tester, 'Contraseña', firstPassword);
    // La política se lee desde la casilla y al volver lo escrito sigue
    // (privacy-policy, HU-01).
    await _tap(tester, find.text('política de privacidad'));
    await _waitFor(tester, find.textContaining('Versión '));
    await _waitFor(tester, find.text('Política de privacidad de Memories'));
    await _tap(tester, find.byTooltip('Volver'));
    await _waitFor(tester, find.text(email));
    // El cuadro de la casilla: el centro de la frase cae sobre el enlace.
    final checkbox = find.byType(AppCheckboxRow);
    await tester.ensureVisible(checkbox);
    await tester.tapAt(tester.getTopLeft(checkbox) + const Offset(12, 12));
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(FilledButton, 'Crear cuenta'));
    await _waitFor(tester, find.text('Revisa tu correo'));

    // Verificación con el enlace que llegó a Mailpit. En Android el enlace
    // del correo todavía no abre la app (D65): se abre su ruta.
    final token = await _linkToken(email, 'verify-email');
    container.read(routerProvider).go('/verify-email?token=$token');
    await _waitFor(tester, find.text('Correo verificado'));
    await _tap(tester, find.text('Iniciar sesión'));

    // Login: Inicio saluda con el nombre de la cuenta nueva.
    await _logIn(tester, username, firstPassword);
    await _waitFor(tester, find.textContaining(RegExp(r', Prueba$')));

    // Editar perfil (HU-02 de users): apellidos y usuario nuevos.
    await _tap(tester, find.text('Perfil'));
    await _waitFor(tester, find.text('@$username · $email'));
    await _tap(tester, find.text('Editar perfil'));
    await _type(tester, 'Apellido paterno', 'Editado');
    await _type(tester, 'Apellido materno · opcional', 'Segundo');
    await _type(tester, 'Nombre de usuario', newUsername);
    await _tap(tester, find.text('Guardar cambios'));
    await _waitFor(tester, find.text('Perfil actualizado'));
    await _waitFor(tester, find.text('Prueba Editado'));
    await _waitFor(tester, find.text('@$newUsername · $email'));
    // El aviso taparía el botón de guardar de la pantalla siguiente.
    await _waitFor(tester, find.text('Perfil actualizado'), gone: true);

    // Álbumes (albums A1): crear, editar y borrar uno; después, de vuelta a
    // Perfil para seguir.
    await _albums(tester, container, 'amiga.$suffix@ejemplo.pe');
    await _tap(tester, find.text('Perfil'));

    // Cambiar contraseña: cierra la sesión y vuelve al login con el aviso.
    await _tap(tester, find.text('Cambiar contraseña'));
    await _type(tester, 'Contraseña actual', firstPassword);
    await _type(tester, 'Contraseña nueva', secondPassword);
    await _type(tester, 'Confirma la contraseña nueva', secondPassword);
    await _tap(tester, find.text('Guardar contraseña'));
    await _waitFor(tester, find.text('Contraseña cambiada. Inicia sesión.'));

    // La contraseña vieja ya no sirve; la nueva sí, con el usuario nuevo.
    await _logIn(tester, newUsername, firstPassword);
    await _waitFor(
      tester,
      find.text('El usuario o la contraseña no son correctos.'),
    );
    await _logIn(tester, newUsername, secondPassword);
    await _waitFor(tester, find.textContaining(RegExp(r', Prueba$')));

    // Cerrar sesión.
    await _tap(tester, find.text('Perfil'));
    await _tap(tester, find.text('Cerrar sesión'));
    await _waitFor(tester, find.text('Entrar'));

    // Recuperar la contraseña con el enlace del correo (HU-04).
    await _tap(tester, find.text('¿Olvidaste tu contraseña?'));
    await _type(tester, 'Correo', email);
    await _tap(tester, find.text('Enviar enlace'));
    await _waitFor(tester, find.text('Te enviamos el enlace'));
    // En la vida real el enlace se abre después, desde el correo: se espera a
    // que el aviso se vaya para que no tape el botón de guardar.
    await _waitFor(tester, find.text('Te enviamos el enlace'), gone: true);
    final resetToken = await _linkToken(email, 'reset-password');
    container.read(routerProvider).go('/reset-password?token=$resetToken');
    await _waitFor(tester, find.text('Crea una contraseña nueva'));
    await _type(tester, 'Contraseña nueva', thirdPassword);
    await _type(tester, 'Confirma la contraseña nueva', thirdPassword);
    await _tap(tester, find.text('Guardar contraseña'));
    await _waitFor(tester, find.text('Contraseña cambiada. Inicia sesión.'));

    // El mismo enlace ya no sirve: la pantalla se abre (la app no puede
    // saberlo antes), pero al guardar la API lo rechaza. Antes se espera a
    // que se vaya el aviso, que taparía el botón.
    await _waitFor(
      tester,
      find.text('Contraseña cambiada. Inicia sesión.'),
      gone: true,
    );
    container.read(routerProvider).go('/reset-password?token=$resetToken');
    await _waitFor(tester, find.text('Crea una contraseña nueva'));
    await _type(tester, 'Contraseña nueva', 'Recorrido-de-prueba-4');
    await _type(
      tester,
      'Confirma la contraseña nueva',
      'Recorrido-de-prueba-4',
    );
    await _tap(tester, find.text('Guardar contraseña'));
    await _waitFor(tester, find.text('El enlace venció'));
    await _tap(tester, find.text('Iniciar sesión'));

    // La contraseña sigue siendo la del primer uso del enlace.
    await _logIn(tester, newUsername, thirdPassword);
    await _waitFor(tester, find.textContaining(RegExp(r', Prueba$')));

    // Desactivar la cuenta (users, HU-03): vuelve a Iniciar sesión con el
    // aviso, y entrar otra vez la reactiva (RN-68).
    await _closeAccount(
      tester,
      'Desactivar cuenta',
      thirdPassword,
      'Tu cuenta está desactivada. Para volver, inicia sesión.',
    );
    await _logIn(tester, newUsername, thirdPassword);
    await _waitFor(tester, find.textContaining(RegExp(r', Prueba$')));

    // Eliminar la cuenta (users, HU-04): vuelve a Iniciar sesión con el
    // aviso, y entrar antes de 30 días cancela la eliminación (RN-14).
    await _closeAccount(
      tester,
      'Eliminar cuenta',
      thirdPassword,
      'Tu cuenta se eliminará en 30 días. Para cancelarlo, inicia sesión '
          'antes.',
    );
    await _logIn(tester, newUsername, thirdPassword);
    await _waitFor(tester, find.textContaining(RegExp(r', Prueba$')));
  });
}

/// Desde Perfil: Inicio sin álbumes → crear uno → editarlo → ponerle y
/// quitarle etiquetas → borrarlo escribiendo su nombre → Inicio vacío otra
/// vez (albums, HU-01 a HU-08).
Future<void> _albums(
  WidgetTester tester,
  ProviderContainer container,
  String inviteeEmail,
) async {
  await _tap(tester, find.text('Inicio'));
  await _tap(tester, find.text('Crear mi primer álbum'));
  await _type(tester, 'Nombre del álbum', 'Viaje de prueba');
  await _tap(tester, find.text('Viajes'));
  await _type(tester, 'Descripción · opcional', 'Creado por el recorrido.');
  await _tap(tester, find.text('Crear álbum'));
  await _waitFor(tester, find.text('Eres dueño'));
  await _waitFor(tester, find.text('Álbum creado'), gone: true);

  await _tap(tester, find.byTooltip('Más opciones del álbum'));
  await _tap(tester, find.text('Editar álbum'));
  await _type(tester, 'Nombre del álbum', 'Viaje editado');
  await _tap(tester, find.text('Guardar cambios'));
  await _waitFor(tester, find.text('Viaje editado'));
  await _waitFor(tester, find.text('Álbum actualizado'), gone: true);

  await _tags(tester);
  await _invitations(tester, container, inviteeEmail);
  await _photos(tester, container);
  await _texts(tester);

  await _tap(tester, find.byTooltip('Más opciones del álbum'));
  await _tap(tester, find.text('Borrar álbum'));
  await _type(
    tester,
    'Escribe el nombre del álbum para confirmar',
    'viaje editado',
  );
  await _tap(tester, find.widgetWithText(FilledButton, 'Borrar álbum'));
  await _waitFor(tester, find.text('Todavía no tienes álbumes.'));
  await _waitFor(tester, find.text('Álbum borrado'), gone: true);
}

/// En el álbum abierto: pone `#Cusco` y `lima`, quita `lima`, cierra la hoja
/// y el álbum muestra solo `#cusco` (albums A2, HU-06 a HU-08).
Future<void> _tags(WidgetTester tester) async {
  await _tap(tester, find.text('Etiqueta'));
  for (final name in ['#Cusco', 'lima']) {
    await _type(tester, 'Nueva etiqueta', name);
    await _tap(tester, find.text('Agregar'));
  }
  await _waitFor(tester, find.text('#lima'));
  await _waitFor(tester, find.text('#cusco'));
  await _tap(tester, find.byTooltip('Quitar #lima'));
  await _waitFor(tester, find.text('#lima'), gone: true);
  // Tocar fuera cierra la hoja.
  await tester.tapAt(const Offset(10, 10));
  await _waitFor(tester, find.text('Nueva etiqueta'), gone: true);
  await _waitFor(tester, find.text('#cusco'));
}

/// En el álbum abierto: invita a [email] como lector, abre su enlace con
/// esta cuenta (es para otro correo, RN-76), vuelve al álbum, anula la
/// invitación desde el ícono de Miembros y regresa al álbum (albums A3,
/// HU-10 a HU-12; A3b, HU-13).
Future<void> _invitations(
  WidgetTester tester,
  ProviderContainer container,
  String email,
) async {
  await _tap(tester, find.byTooltip('Más opciones del álbum'));
  await _tap(tester, find.text('Miembros'));
  await _tap(tester, find.text('Invitar al álbum'));
  await _type(tester, 'Correo de la persona', email);
  await _tap(tester, find.text('Lector'));
  await _tap(tester, find.text('Enviar invitación'));
  await _waitFor(tester, find.text('$email · Lector'));
  await _waitFor(
    tester,
    find.text('Invitación enviada · vence en 24 h'),
    gone: true,
  );

  final token = await _linkToken(email, 'invitations');
  container.read(routerProvider).go('/invitations?token=$token');
  await _waitFor(tester, find.text('Esta invitación es para otro correo'));
  await _tap(tester, find.text('Ir a Inicio'));
  await _tap(tester, find.text('Viaje editado'));

  // A3b: el ícono de la barra también abre Miembros, con la lista de
  // personas (yo como dueño y la invitación pendiente cuentan para el tope).
  await _tap(tester, find.byTooltip('Miembros del álbum'));
  await _waitFor(tester, find.text('Dueño'));
  await _waitFor(tester, find.text('PERSONAS · 2 DE 10'));
  await _tap(tester, find.text('Anular'));
  await _tap(tester, find.text('Anular invitación'));
  await _waitFor(tester, find.text('$email · Lector'), gone: true);
  await _waitFor(tester, find.text('Invitación anulada'), gone: true);
  await _tap(tester, find.byTooltip('Volver'));
  await _waitFor(tester, find.text('Eres dueño'));
}

/// En el álbum "Viaje editado", sin fotos: sube dos → elige la primera de
/// portada desde "Foto" → la borra (deja el álbum sin portada) → sube una
/// imagen de portada desde "⋯" → la ve en la tarjeta de Inicio → la quita
/// (albums A4a, HU-17 a HU-21).
Future<void> _photos(WidgetTester tester, ProviderContainer container) async {
  await _tap(tester, find.text('Subir fotos'));
  // A4b: el lugar va a las dos fotos.
  await _tap(tester, find.text('Agregar lugar'));
  await _type(tester, 'Buscar un lugar', 'machu picchu');
  await _tap(tester, find.byTooltip('Buscar'));
  await _tap(tester, find.text('Machu Picchu'));
  await _tap(tester, find.text('Usar este lugar'));
  await _waitFor(tester, find.text('Machu Picchu, Cusco'));
  // A4d: solo el año, también para las dos ("Usar esta fecha" está marcada:
  // los PNG no traen fecha).
  await _tap(
    tester,
    find.byWidgetPredicate(
      (widget) =>
          widget is AppPickerField && widget.label == 'Fecha de la foto',
    ),
  );
  await _spin(tester, PhotoDateSheet.monthKey, 0);
  await _tap(tester, find.text('Usar esta fecha'));
  await _tap(tester, find.text('Subir 2 fotos'));
  await _waitFor(tester, find.text('2 fotos subidas al álbum'));
  await _waitForTiles(tester, 2);
  // La insignia del pin: la foto con lugar ya llegó de la API.
  await _waitFor(
    tester,
    find.descendant(
      of: find.byType(PhotoThumbnail),
      matching: find.byIcon(Icons.location_on_outlined),
    ),
  );

  await _arrange(tester);
  await _memories(tester);

  // El lugar y la fecha con solo el año llegaron de la API; "Editar" le
  // pone marzo y el día 1 y le quita el lugar en un solo PATCH.
  await _tap(tester, find.byType(PhotoThumbnail));
  await _waitFor(tester, find.byType(PhotoPlaceCard));
  await _waitFor(tester, find.textContaining(RegExp(r'^\d{4}$')));
  // Con "Descargar" arriba, "Editar" queda al pie: que no lo tape un aviso.
  await _waitFor(tester, find.byType(SnackBar), gone: true);
  await _tap(tester, find.text('Editar'));
  await _tap(
    tester,
    find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(AppPickerField),
    ),
  );
  await _spin(tester, PhotoDateSheet.monthKey, 3);
  await _spin(tester, PhotoDateSheet.dayKey, 1);
  await _tap(tester, find.text('Usar esta fecha'));
  await _tap(
    tester,
    find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byTooltip('Quitar lugar'),
    ),
  );
  await _tap(tester, find.text('Guardar cambios'));
  await _waitFor(tester, find.text('Foto actualizada.'));
  await _waitFor(tester, find.byType(PhotoPlaceCard), gone: true);
  await _waitFor(tester, find.textContaining(RegExp(r'^1 DE ')));

  // A4c (HU-33): baja la foto por GET …/file y la guarda o la descarga.
  await _tap(tester, find.text('Descargar'));
  await _waitFor(
    tester,
    find.text(kIsWeb ? photoDownloadedNotice : photoSavedNotice),
  );
  await _waitFor(tester, find.byType(SnackBar), gone: true);

  // A5 (HU-42): el texto de la foto va por PUT y se ve entre comillas.
  // Al borrar la foto, la API borra también su texto (RN-64).
  await _tap(tester, find.text('Escribir un texto'));
  await _type(tester, 'Texto', 'Llegamos al amanecer.');
  await _tap(tester, find.text('Guardar en la foto'));
  await _waitFor(tester, find.text('“Llegamos al amanecer.”'));
  await _waitFor(tester, find.byType(SnackBar), gone: true);

  await _tap(tester, find.text('Usar como portada'));
  await _waitFor(tester, find.text('Es la portada'));
  await _tap(tester, find.text('Borrar'));
  await _waitFor(
    tester,
    find.text(
      'Es la portada: el álbum quedará sin portada.',
      findRichText: true,
    ),
  );
  await _tap(tester, find.text('Borrar foto'));
  await _waitFor(tester, find.text('Foto borrada.'));
  await _waitForTiles(tester, 1);

  await _tap(tester, find.byTooltip('Más opciones del álbum'));
  await _tap(tester, find.text('Portada'));
  await _waitFor(tester, find.text('Sin portada'));
  await _tap(tester, find.text('Subir una imagen'));
  await _waitFor(tester, find.text('Portada actualizada.'));

  container.read(routerProvider).go(AppRoutes.home);
  await _waitFor(tester, find.byKey(albumCoverShadeKey));
  await _tap(tester, find.byType(AlbumCard));

  await _tap(tester, find.byTooltip('Más opciones del álbum'));
  await _tap(tester, find.text('Portada'));
  await _tap(tester, find.text('Quitar portada'));
  await _waitFor(tester, find.text('Portada quitada.'));
  await _waitFor(tester, find.text('Portada quitada.'), gone: true);
}

/// En el álbum con dos fotos: genera un collage con las dos, espera a que
/// la API lo arme, lo abre, lo descarga y lo elimina; vuelve al álbum
/// (memories M1 y M1c, HU-02 a HU-07). Las pantallas de recuerdos tienen
/// indicadores que giran mientras esperan: se toca con [_press], sin
/// `pumpAndSettle`.
Future<void> _memories(WidgetTester tester) async {
  // "Orden guardado." taparía el pie del paso 1.
  await _waitFor(tester, find.byType(SnackBar), gone: true);
  await _tap(tester, find.text('Recuerdos · 0'));
  await _waitFor(tester, find.text('Todavía no hay recuerdos en este álbum.'));
  await _press(tester, find.widgetWithText(FilledButton, 'Generar recuerdo'));
  final tiles = find.byType(ChoosablePhotoTile);
  await _press(tester, tiles.at(1));
  await _press(tester, tiles.first);
  await _press(tester, find.text('Siguiente'));
  await _type(tester, 'Título', 'Collage de prueba');
  await _press(tester, find.widgetWithText(FilledButton, 'Generar recuerdo'));

  // "Armando tu recuerdo" pregunta cada 2 s y abre el visor solo.
  await _waitFor(
    tester,
    find.text('Descargar'),
    timeout: const Duration(seconds: 60),
  );
  expect(find.text('Collage de prueba'), findsOneWidget);
  await _press(tester, find.text('Descargar'));
  await _waitFor(
    tester,
    find.text(kIsWeb ? memoryDownloadedNotice : memorySavedNotice),
  );
  await _waitFor(tester, find.byType(SnackBar), gone: true);

  await _press(tester, find.text('Eliminar'));
  await _press(tester, find.widgetWithText(FilledButton, 'Eliminar recuerdo'));
  await _waitFor(tester, find.text('Recuerdo eliminado.'));
  await _waitFor(tester, find.text('Todavía no hay recuerdos en este álbum.'));
  await _waitFor(tester, find.byType(SnackBar), gone: true);
  await _tap(tester, find.byTooltip('Volver'));
  await _waitFor(tester, find.text('Recuerdos · 0'));
}

/// Como [_tap], pero sin esperar a que todo quede quieto.
Future<void> _press(WidgetTester tester, Finder finder) async {
  await _waitFor(tester, finder);
  await tester.ensureVisible(finder.first);
  await tester.pump();
  await tester.tap(finder.first);
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// En el álbum: escribe un texto suelto, lo corrige y lo borra (albums A5,
/// HU-40, HU-43, HU-44).
Future<void> _texts(WidgetTester tester) async {
  await _tap(tester, find.text('Escribir'));
  await _type(tester, 'Texto', 'Fue el mejor viaje.');
  await _tap(tester, find.text('Guardar en el álbum'));
  // Los textos tienen su pestaña (memories M1c).
  await _tap(tester, find.text('Textos'));
  await _waitFor(tester, find.text('TEXTOS SUELTOS · 1'));
  await _waitFor(tester, find.text('“Fue el mejor viaje.”'));
  await _waitFor(tester, find.byType(SnackBar), gone: true);

  await _tap(tester, find.byType(TextCard));
  await _tap(tester, find.text('Corregir texto'));
  await _type(tester, 'Texto', 'Fue el mejor viaje de todos.');
  await _tap(tester, find.text('Guardar cambios'));
  await _waitFor(tester, find.text('“Fue el mejor viaje de todos.”'));
  await _waitFor(tester, find.byType(SnackBar), gone: true);

  await _tap(tester, find.byType(TextCard));
  await _tap(tester, find.text('Borrar texto'));
  await _tap(tester, find.widgetWithText(FilledButton, 'Borrar texto'));
  await _waitFor(tester, find.text('Texto borrado.'));
  await _waitFor(tester, find.text('Todavía no hay textos sueltos.'));
  await _waitFor(tester, find.byType(SnackBar), gone: true);
  await _tap(tester, find.text('Fotos'));
}

/// En el álbum con dos fotos, el dueño pasa la primera al segundo lugar y
/// guarda (albums A4e, HU-30, D104). Con el teclado (Ctrl + →): el arrastre
/// lo cubren los tests de widget, y en el navegador `pump` no espera de
/// verdad el tiempo de mantener apretado.
Future<void> _arrange(WidgetTester tester) async {
  final tiles = find.byType(PhotoThumbnail);
  await _waitFor(tester, tiles.at(1));
  Focus.of(tester.element(tiles.first)).requestFocus();
  await tester.pump();
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await _tap(tester, find.text('Guardar orden'));
  await _waitFor(tester, find.text('Orden guardado.'));
  await _waitFor(tester, find.text('Guardar orden'), gone: true);
}

/// Desde Inicio: Perfil → la fila → la hoja con la contraseña → el aviso del
/// login (desactivar y eliminar tienen la misma forma).
Future<void> _closeAccount(
  WidgetTester tester,
  String action,
  String password,
  String notice,
) async {
  await _tap(tester, find.text('Perfil'));
  await _tap(tester, find.text(action));
  await _waitFor(tester, find.byType(BottomSheet));
  await _type(tester, 'Contraseña actual', password);
  await _tap(
    tester,
    find.descendant(of: find.byType(BottomSheet), matching: find.text(action)),
  );
  await _waitFor(tester, find.text(notice));
}

Finder _field(String label) => find.descendant(
  of: find.widgetWithText(AppTextField, label.toUpperCase()),
  matching: find.byType(TextField),
);

/// Escribe en el campo con esa etiqueta. Primero lo toca: en Chrome, el texto
/// escrito en un campo sin foco lo pisa el campo real del navegador.
Future<void> _type(WidgetTester tester, String label, String text) async {
  final field = _field(label);
  await tester.ensureVisible(field);
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _waitFor(tester, finder);
  await tester.ensureVisible(finder.first);
  // Un cuadro tras el scroll: si no, el toque cae donde estaba el botón.
  await tester.pump();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> _logIn(
  WidgetTester tester,
  String identifier,
  String password,
) async {
  await _waitFor(tester, find.text('Entrar'));
  await _type(tester, 'Correo o nombre de usuario', identifier);
  await _type(tester, 'Contraseña', password);
  await _tap(tester, find.text('Entrar'));
  await _retryIfThrottled(tester);
}

/// El login admite 5 intentos por minuto por IP (D77) y el recorrido entra
/// más veces. Si la API lo frena, se espera la cuenta regresiva y se vuelve a
/// tocar Entrar, como haría una persona. Cuando se mira la pantalla, la
/// respuesta ya llegó (`_tap` asienta los cuadros). La API manda
/// `Retry-After`, así que el aviso tiene cuenta regresiva y se va solo.
Future<void> _retryIfThrottled(WidgetTester tester) async {
  final throttled = find.textContaining(
    'Demasiados intentos',
    findRichText: true,
  );
  final end = DateTime.now().add(const Duration(seconds: 5));
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (find.text('Entrar').evaluate().isEmpty) return;
    if (throttled.evaluate().isNotEmpty) {
      await _waitFor(
        tester,
        throttled,
        gone: true,
        timeout: const Duration(seconds: 70),
      );
      await _tap(tester, find.text('Entrar'));
      return _retryIfThrottled(tester);
    }
  }
}

/// Hoja de la fecha (design §4): año, mes y día con las ruedas, y
/// "Usar esta fecha".
Future<void> _pickBirthDate(WidgetTester tester, String date) async {
  final [day, month, year] = date.split('/').map(int.parse).toList();
  final field = tester.widget<AppDateField>(find.byType(AppDateField));
  await _tap(tester, find.byType(AppDateField));
  await _spin(tester, DateWheelSheet.yearKey, year - field.firstDate.year);
  await _spin(tester, DateWheelSheet.monthKey, month - 1);
  await _spin(tester, DateWheelSheet.dayKey, day - 1);
  await _tap(tester, find.text('Usar esta fecha'));
}

Future<void> _spin(WidgetTester tester, Key wheel, int index) async {
  final list = tester.widget<ListWheelScrollView>(
    find.descendant(
      of: find.byKey(wheel),
      matching: find.byType(ListWheelScrollView),
    ),
  );
  (list.controller! as FixedExtentScrollController).jumpToItem(index);
  await tester.pumpAndSettle();
}

/// Espera a que la cuadrícula tenga [count] fotos (`.at(i)` lanza un error
/// mientras haya menos, en vez de no encontrar nada).
Future<void> _waitForTiles(WidgetTester tester, int count) => _waitFor(
  tester,
  find.byWidgetPredicate(
    (widget) =>
        widget is PhotoThumbnail &&
        find.byType(PhotoThumbnail).evaluate().length == count,
    description: '$count fotos en la cuadrícula',
  ),
);

/// Espera a que aparezca [finder] (o a que se vaya, con [gone]): las
/// respuestas de la API real tardan. Bombea cuadros sueltos porque una rueda
/// de carga no deja asentarse.
Future<void> _waitFor(
  WidgetTester tester,
  Finder finder, {
  bool gone = false,
  Duration timeout = const Duration(seconds: 20),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isEmpty == gone) return;
  }
  // Los textos simples que se ven en pantalla, para saber dónde se quedó.
  final visible = find
      .byType(Text)
      .evaluate()
      .map((element) => (element.widget as Text).data)
      .whereType<String>()
      .join(' | ');
  throw TestFailure(
    '${gone ? 'No se fue a tiempo' : 'No apareció a tiempo'}: $finder. '
    'En pantalla: $visible',
  );
}

/// Token del correo más reciente de [email] en Mailpit con un enlace a
/// [path] (`verify-email`, `reset-password` o `invitations`). Los correos salen en segundo
/// plano (D74): se espera unos segundos.
Future<String> _linkToken(String email, String path) async {
  final dio = Dio(BaseOptions(baseUrl: _mailpitUrl));
  addTearDown(dio.close);
  final link = RegExp('$path\\?token=([^\\s]+)');
  for (var attempt = 0; attempt < 20; attempt++) {
    final search = await dio.get<Map<String, dynamic>>(
      '/api/v1/search',
      queryParameters: {'query': 'to:"$email"'},
    );
    // Mailpit los devuelve del más nuevo al más viejo.
    final messages = search.data?['messages'] as List<dynamic>? ?? const [];
    for (final summary in messages.cast<Map<String, dynamic>>()) {
      final message = await dio.get<Map<String, dynamic>>(
        '/api/v1/message/${summary['ID']}',
      );
      final text = message.data?['Text'] as String? ?? '';
      final match = link.firstMatch(text);
      if (match != null) return match.group(1)!;
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
  throw TestFailure('No llegó el correo con $path a $email');
}

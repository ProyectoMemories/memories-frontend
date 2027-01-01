# Álbumes en la app — diseño

Cómo se construye lo de `requirements.md`. Fase: UX/UI y Arquitectura. MVVM con
Riverpod (D13, D57) y la estructura del CLAUDE.md §5. Usa el tema de
`specs/auth/design.md` §3.

## 1. Pasos

| Paso | Rama | Qué entrega | Se prueba |
|---|---|---|---|
| A1 | `feat/albums-crud` | Cliente regenerado, repositorio, lista en Inicio, crear, ver, editar y borrar | Tests del repositorio, de los ViewModels y widget tests; contra el backend local (PR #40) en Chrome y el emulador |

Sin dependencias nuevas.

## 2. Datos

- **Cliente** regenerado desde el backend local en la rama del PR #40
  (`packages/generate_memories_api.ps1`). Si el contrato cambia antes de
  fusionar el backend, se vuelve a generar.
- **Repositorio** `lib/repositories/albums_repository.dart`
  (`AlbumsRepository`), con el `AlbumsApi` generado y el mismo `dio`
  (interceptor de sesión). Errores por `ApiError`, como en users.
  - `Future<AlbumPage> myAlbums({String? cursor})` → `GET /albums` (20 por
    página).
  - `Future<Album> album(String id)` → `GET /albums/{id}`.
  - `Future<Album> create(AlbumDraft draft)` → `POST /albums`.
  - `Future<Album> update(String id, AlbumChanges changes)` →
    `PATCH /albums/{id}`. Como en U2 (design de users §8), el cliente
    generado omite los `null`, y aquí hacen falta para borrar la descripción,
    la fecha o la otra categoría. Lo resuelve `patchWithNulls`
    (`lib/repositories/patch_with_nulls.dart`), que ahora usan users y
    albums: cuerpo del serializador generado, los `null` necesarios y el
    mismo `dio`.
  - `Future<void> delete(String id)` → `DELETE /albums/{id}`. Un 404 cuenta
    como borrado (HU-05).
- **Modelos** (`lib/repositories/album.dart`, que el repositorio exporta;
  las vistas nunca ven `AlbumResponse`):
  - `Album`: `id`, `name`, `category` (`AlbumCategory`), `description`,
    `dates` (`AlbumDates?`) y `role` (`AlbumRole`: owner, editor, viewer).
    La API ya los da ordenados del más nuevo al más antiguo, así que la app
    no necesita `created_at`.
  - `AlbumCategory`: una base (`BaseCategory`, enum con las 8 de RN-22 y su
    texto en español) **o** un texto personalizado. `label` da lo que se
    muestra.
  - `AlbumDates`: `start` y `end?` (sin `end` es un solo día).
  - `AlbumPage(items, nextCursor)`, `AlbumDraft` (lo del formulario) y
    `AlbumChanges` (solo lo que cambió, con "quitar" explícito para
    descripción y fecha).
- **Fechas en texto** (`lib/views/albums/album_dates_text.dart`, con los meses de `spanish_dates.dart`): "12 mar 2026",
  "12–16 mar 2026", "28 feb – 3 mar 2026" y "28 dic 2025 – 2 ene 2026". Para el
  lector de pantalla, la forma larga: "del 12 al 16 de marzo de 2026".

## 3. ViewModels (`lib/view_models/albums/`)

- **`myAlbumsProvider`** (`AsyncNotifier<AlbumList>`): la lista de Inicio.
  - Mira `sessionProvider`, como `myProfileProvider`: sin sesión vale vacío y
    al entrar con otra cuenta vuelve a pedir (RNF-02).
  - `loadMore()` con el cursor (falla sin perder lo ya cargado, como
    `AccountsViewModel`) y `reload()`.
  - `owned` y `shared` separan por rol (HU-01).
  - Sin `autoDispose`: volver a Inicio no vuelve a pedir.
  - Inicio muestra la lista de antes mientras recarga tras crear o borrar
    (`isRefreshing`), pero no si cambió la sesión (`isReloading`): esa es de
    otra cuenta (RNF-02). Si la recarga falla, `RetryMessage` en lugar de la
    lista vieja, y `loadMore` no pide.
- **`albumProvider(id)`** (`AsyncNotifier.family`, `autoDispose`): el álbum
  abierto. Un `ApiError` 404 queda como estado "no disponible".
- **`AlbumFormViewModel`** (`autoDispose`), compartido por crear y editar:
  - Estado: nombre, categoría base o personalizada, modo de fecha (sin fecha,
    un día, rango), fechas, descripción, `FormStatus` y errores por campo.
  - Valida antes de enviar (nombre, categoría, rango) con los textos de
    HU-02.
  - Crear: `create` y devuelve el `Album`. Editar: arma `AlbumChanges` contra
    el álbum original; sin cambios no llama a la API.
  - 409 `album_name_taken` → error en el nombre; 403 → error general (HU-04).
  - Al terminar, invalida `myAlbumsProvider` y `albumProvider(id)`.
- **`DeleteAlbumViewModel`** (`autoDispose`): `confirms(typed)` compara sin
  mayúsculas ni espacios a los lados (como `confirmsUsername`); `delete()`
  invalida la lista, no el álbum: sigue montado bajo la hoja y pedirlo de
  nuevo daría 404 y un parpadeo de "no disponible".
- Avisos ("Álbum creado", "Álbum actualizado", "Álbum borrado") con un
  `albumNoticeProvider`, como `profileNoticeProvider`.

## 4. Pantallas (medido en el mockup "Recuerdos 4.0 Movil")

Colores del mockup que faltan en el tema (`AppColors`):

| Uso | Color |
|---|---|
| Fondo de la tarjeta por categoría (donde irá la portada) | Viajes `#8B6446`, Familia `#6E5A48`, Amigos `#A0785A`, Celebraciones `#7C5850`, Estudios `#857A55`, Trabajo `#5F6B5A`, Pareja `#7C5850`, Personal `#6E5A48`, personalizada `#8B6446` (aprobado: el mockup solo da cuatro; los demás salen de sus otras fotos de relleno) |
| Chip de la categoría en el álbum | fondo `toastIcon` (`#E2A93B`), texto `textPrimary` |
| Chip elegido en el formulario | fondo `textPrimary`, texto `onPrimary` |
| Chip sin elegir | fondo `iconTile`, texto `#3E3128`; "Personalizada" con borde punteado `#B9A88F` y fondo transparente |
| Selector de dos o tres partes | fondo `iconTile`, radio 14, padding 4; parte elegida `surface` con sombra suave, radio 11, 42 px de alto, Nunito Sans 800 14 px |

**Inicio** (`lib/views/home_view.dart`, se queda donde está):

- Bajo el título: etiqueta "MIS ÁLBUMES" (Nunito Sans 800, 12 px,
  espaciado .05em, `label`) y la cuadrícula; luego "COMPARTIDOS CONMIGO" si
  hay.
- **`AlbumCard`** (`lib/views/albums/album_card.dart`): polaroid como
  `PolaroidHeader` (fondo `surface`, padding 8/8/0, radio 4, sombra
  `polaroidShadow`), giro alterno −2°, 1.5°, 1°, −1.5°. Bloque de 104 px del
  color de la categoría con su nombre abajo a la izquierda (Nunito Sans 800,
  11 px, `onPrimary`). Nombre en Fraunces 700, 15 px, hasta 2 líneas; fecha o
  rol en Nunito Sans 700, 12 px, `textSecondary`.
- Cuadrícula: 2 columnas, separación 16 vertical y 14 horizontal. En PC (más
  de 600 px de ancho) 3 columnas y bloque de 150 px, como W4Inicio.
- Sin álbumes: texto centrado y `PrimaryButton` "Crear mi primer álbum".
- La barra inferior ya existe: su botón "Álbum" deja de estar desactivado.
- El mockup de PC (W4Inicio) tiene una barra lateral; aquí se mantiene la
  barra inferior de hoy en las dos plataformas (como Perfil). Cambiarla sería
  otra decisión.

**Nuevo álbum / Editar álbum** (`lib/views/albums/album_form_view.dart`,
rutas `/albums/new` y `/albums/:id/edit`):

- Barra con cerrar (X) a la izquierda y el título al centro (Nunito Sans 800,
  15 px), como `AuthTopBar`.
- Campos con `AppTextField`; categorías en `Wrap` de chips (38 px de alto,
  separación 7; se suben a 44 px para cumplir el tamaño mínimo); fecha con el
  selector y `AppDateField`. La hoja de ruedas de la fecha de nacimiento pasa
  a ser genérica (`showDateWheelSheet(title: …)`): "¿Qué día fue?", "¿Desde
  cuándo?" y "¿Hasta cuándo?". Fechas entre 1900 y el 31 de diciembre del año
  siguiente (aprobado: Drive no fija límites; así se puede crear el álbum
  de un viaje que viene).
- Descripción de varias líneas (4 líneas visibles), con contador.
- Botón fijo abajo (desde 2026-12-17 sin franja: `BottomActions`, §13): "Crear
  álbum" o "Guardar cambios" (ícono ✓).
- Ancho máximo `AppLayout.wideWidth` (el de todas las pantallas, §13).

**Álbum** (`lib/views/albums/album_view.dart`, ruta `/albums/:id`):

- Barra: volver a la izquierda; "⋯" a la derecha solo si `role == owner`.
- Chip de la categoría (28 px, 12 px); nombre en Fraunces 700, 30 px;
  "Eres dueño · 12–16 mar 2026" en 13 px, `textSecondary`.
- Descripción en una `card` (radio 16) con `quoteStyle(15)` (Nunito Sans 400; ver 18.1).
- Lugar de las fotos: texto `textSecondary` "Pronto podrás subir fotos aquí."
- Cargando: indicador; error: `RetryMessage`; 404: "Este álbum ya no está
  disponible." y "Volver a Inicio".
- Ancho máximo `AppLayout.wideWidth`.

**Hojas** (con `showAppSheet`):

- **Opciones** (`album_options_sheet.dart`): título Fraunces 700, 22 px, y
  filas de 58 px con ícono, título 800 15 px, subtítulo 700 12 px y flecha.
  Es la misma fila de Perfil: se reutiliza.
- **Borrar** (`delete_album_sheet.dart`): título Fraunces 700, 24 px;
  puntos con `SheetPoints`; campo de confirmación; `PrimaryButton(isDanger)`
  y botón secundario "Cancelar".

**Rutas** (`app_router.dart`): `/albums/new`, `/albums/:id` y
`/albums/:id/edit` (subruta del álbum: guardar vuelve a él). `new` va antes
que `:id` para no leerse como un id.

**Ajustes para que todo sea uniforme** (hechos en A1):

- Las etiquetas "MIS ÁLBUMES", "CATEGORÍA" y "FECHA" usan el mismo estilo que
  las de los campos (`labelMedium`, 13 px), no 12 px como el mockup.
- Los títulos de las hojas ("Opciones", "¿Borrar …?") usan `titleLarge`,
  como las hojas de Perfil, no 22 o 24 px.
- "+ Personalizada" lleva borde continuo, no punteado (Flutter no lo dibuja
  sin una dependencia).
- Componentes compartidos nuevos: `AppChoiceChip` (también lo usan ahora los
  filtros de Administración, que pasan al estilo del mockup), `AppSegmented`,
  `OptionRow` (la fila de Perfil) y `LoadMore` ("Cargar más", también en
  Administración).

## 5. Errores

| Caso | Qué pasa |
|---|---|
| 401 | El interceptor renueva; si no puede, a Iniciar sesión |
| 404 al abrir | "Este álbum ya no está disponible." |
| 404 al borrar | Como borrado (HU-05) |
| 404 al editar | "Este álbum ya no está disponible." con "Volver a Inicio" |
| 403 `album_permission_denied` | "Solo el dueño puede cambiar este álbum." |
| 409 `album_name_taken` | En el campo del nombre |
| 422 | No debería llegar (se valida antes); si llega, el mensaje general de los formularios |
| Sin conexión o 5xx | Lista y álbum: `RetryMessage`. Formularios y hojas: mensaje general, se puede volver a intentar |

## 6. Pruebas (con `engineering:testing-strategy`)

- Repositorio con un dio falso: traduce `AlbumResponse` (base y
  personalizada, con y sin fechas); `update` manda los `null` correctos;
  `delete` con 404 no falla; cursor de la página.
- Fechas en texto: un día, mismo mes, otro mes, otro año, y la forma larga.
- `myAlbumsProvider`: sin sesión no pide; **cambiar de cuenta muestra solo la
  cuenta nueva** (RNF-02), también en Inicio mientras carga; `loadMore`
  agrega, su error no borra lo cargado y una página que llega después de
  recargar se descarta; `owned`/`shared`.
- `AlbumFormViewModel`: validaciones, 409 en el nombre, 403, editar sin
  cambios no llama, cambiar a personalizada y quitar la fecha arman bien
  `AlbumChanges`.
- `DeleteAlbumViewModel`: comparación del nombre; no vuelve a pedir el
  álbum borrado (el 404 como éxito lo prueba el repositorio).
- Widget tests: Inicio (lista, vacía, cargando, error, "Cargar más",
  compartidos); formulario (crear, editar, errores, bloqueado mientras
  guarda); álbum (dueño con "⋯", lector sin "⋯", 404); hoja de borrar (botón
  desactivado hasta escribir el nombre).
- `integration_test`: crear, editar y borrar un álbum en el recorrido.
- Manual: Chrome (puerto 3000) y emulador, con las dos cuentas de prueba (una
  no ve los álbumes de la otra).

## 7. Riesgos

- **Contrato del backend sin fusionar** (PR #40): si cambia, se regenera el
  cliente antes de fusionar este PR.
- **`null` en el PATCH**: lo resuelve el repositorio (§2) y tiene test.
- **Lista vieja tras crear, editar o borrar**: se invalidan los providers
  (§3), con test.
- **Nombres largos** en las tarjetas: 2 líneas y "…".
- **Largos con emojis compuestos**: el contador de Flutter cuenta grafemas y
  la API, code points. Un texto al límite con esos emojis puede volver con
  422 ("Revisa los datos del álbum."). Es raro; se acepta.

---

## 8. A2 · Etiquetas

### 8.1 Datos

- **Cliente** regenerado desde el backend local en la rama del PR #41. Cambia
  `AlbumResponse` (ahora con `tags`) y la lista usa `AlbumSummaryResponse`.
- **Modelo** (`album.dart`): `AlbumTag(name, removable)`; `Album.tags`
  (`List<AlbumTag>`, vacía en los álbumes de la lista) y `Album.canTag`
  (dueño o editor, RN-05: solo para mostrar el botón; decide la API).
- **Repositorio** (`AlbumsRepository`):
  - `Future<List<AlbumTag>> addTag(String albumId, String name)` →
    `POST /albums/{id}/tags`; devuelve todas las del álbum.
  - `Future<void> removeTag(String albumId, String name)` →
    `DELETE /albums/{id}/tags/{name}` (el repositorio codifica el nombre
    con `Uri.encodeComponent`: el cliente generado lo pone tal cual).
- **Nombre de la etiqueta** (`lib/view_models/albums/tag_name.dart`):
  `normalizeTag(text)` quita espacios a los lados y un `#` al inicio y pasa a
  minúsculas; `isValidTag` revisa 1 a 50 caracteres de letras, dígitos o `_`
  (`RegExp(r'^[\p{L}\p{Nd}_]+$', unicode: true)`). Es una guía para
  responder rápido: la regla la decide la API (RN-41, RN-73), que además
  normaliza a NFC.

### 8.2 ViewModel

- **`AlbumViewModel`** gana `setTags(List<AlbumTag>)` y `removeTag(name)`:
  cambian solo las etiquetas del álbum ya cargado, sin volver a pedirlo.
- **`AlbumTagsViewModel(albumId)`** (`Notifier.autoDispose.family`), la
  hoja "Etiquetas". Estado: `FormStatus`, error del campo, error general y
  el nombre que se está quitando (para desactivar su ×).
  - `add(text)`: normaliza y valida; si no es válida, error en el campo y no
    llama. Si es válida, `addTag` y `setTags` con lo que devuelve la API;
    aviso "Etiqueta agregada".
  - `remove(name)`: `removeTag`, y `setTags` sin esa etiqueta; aviso
    "Etiqueta quitada".
  - 404 → `reload()` del álbum (queda "no disponible"); la hoja se cierra
    cuando el álbum pasa a no disponible (también si eso pasa tras un 403). 403 → error general y `reload()` del álbum. 422
    (`validation_error` o `invalid_tag`) → error del campo. Red → mensaje
    general.
  - Las etiquetas que muestra la hoja salen de `albumProvider(id)`: un solo
    lugar con la verdad.

### 8.3 Pantallas

**Álbum** (`album_view.dart`), bajo el chip de la categoría (a lo ancho,
como en A1; aprobado por Victor en la prueba manual del 2026-12-11):

- las etiquetas centradas, en una línea que salta si no caben (`Wrap`,
  separación 6), cada una como texto `#cusco`, Nunito Sans 700, 12 px, color
  `primary` (`#7A2E2A`), sin fondo, padding horizontal 4, alto 28;
- si `album.canTag`, debajo y centrada, una pastilla "+ Etiqueta" con borde
  `chipDashed` (el de "+ Personalizada"), de alto 28 y área táctil de 44,
  que abre la hoja. El lector de pantalla la lee "Agregar etiqueta".
  (`AppChoiceChip` mide 38: se veía desparejo junto a la categoría.)

**Hoja "Etiquetas"** (`album_tags_sheet.dart`, con `showAppSheet`):

- Título "Etiquetas" (`titleLarge`, como las demás hojas).
- Las etiquetas del álbum en `Wrap` de pastillas `#cusco` (fondo
  `iconTile`, 14 px 700, alto 44), con × de 44 px si `removable`. Sin
  etiquetas: "Todavía no tiene etiquetas.". Mientras se guarda un cambio,
  ninguna × responde.
- Debajo, `AppTextField` "Nueva etiqueta" (prefijo `#`, ayuda "Letras,
  números y _, sin espacios. Hasta 50.", `textInputAction` "hecho" que
  agrega) y `PrimaryButton` "Agregar" a lo ancho, como en las demás hojas
  (desactivado con el campo vacío o mientras guarda).
- `FormMessage` para el error general.

**Ajuste para que todo sea uniforme:** el mockup muestra la hoja de editar con
"ETIQUETAS · opcional"; no se agrega (decisión de Victor, requirements A2).

### 8.4 Pruebas

- `tag_name.dart`: `#Cusco` → `cusco`; espacios, guion, 51 letras y vacío
  no valen; tildes, ñ, dígitos y `_` sí.
- Repositorio con dio falso: `tags` del detalle (con `removable`), la lista
  sin etiquetas, `addTag` devuelve la lista, `removeTag` arma la ruta.
- `AlbumTagsViewModel`: agregar actualiza `albumProvider` sin volver a pedir;
  inválida no llama; quitar; 404 deja el álbum "no disponible"; 403 recarga;
  422 va al campo; error de red no cambia las etiquetas.
- Widget: dueño ve "+ Etiqueta" y lector no; etiquetas como `#nombre`; la hoja
  agrega (Enter y botón), muestra × solo en `removable` y quita; errores.
- `integration_test`: poner y quitar una etiqueta en el recorrido de álbumes.
- Manual: Chrome y emulador, con dos cuentas que usan la misma etiqueta.

### 8.5 Riesgos

- **Contrato sin fusionar** (backend PR #41): si cambia, se regenera el
  cliente antes de fusionar.
- **La regla de la app y la de la API difieren** en letras raras (la app no
  normaliza a NFC): la API responde 422 y se muestra en el campo.
- **La respuesta llega con el álbum ya cerrado** (la persona cerró la hoja
  y volvió a Inicio): `setTags`, `removeTag` y `reload` no hacen nada si el
  álbum ya se liberó (`ref.mounted`). Tiene test.
- **Dos personas cambian etiquetas a la vez:** la hoja muestra lo que devolvió
  la última llamada; una etiqueta puesta por otro se ve al reabrir el álbum.
  Se acepta (no hay tiempo real en el MVP). Si eso hace llegar a 10, el
  422 `too_many_tags` recarga el álbum al momento (§9).

## 9. A2b · Tope de 10 etiquetas

- **Cliente:** se regenera desde el backend de A2b (cambia solo la
  descripción del 422; el modelo es el mismo).
- **`ApiErrorCode.tooManyTags('too_many_tags')`.**
- **`tag_name.dart`:** `maxTagsPerAlbum = 10` (RN-75) y
  `isTagLimitReached(List<AlbumTag> tags) => tags.length >= maxTagsPerAlbum`.
  La regla final la decide la API: esto solo desactiva el campo.
- **`AlbumTagsViewModel`:**
  - `add`: si el álbum ya tiene 10 y la etiqueta no está entre ellas, no
    llama a la API y deja el error del tope en el campo (llegar ahí solo es
    posible si el campo estaba activo un instante antes).
  - 422 `too_many_tags` → error en el campo "Un álbum puede tener hasta 10
    etiquetas." y `reload()` del álbum (otra persona agregó a la vez).
- **Hoja:** con 10 etiquetas, el campo queda bloqueado con el estilo del
  correo en Editar perfil (`AppTextField(readOnly: true)`: fondo apagado,
  texto suave y candado; pedido de Victor: lo bloqueado por una regla se ve
  así) y "Agregar" desactivado; la ayuda cambia a "Ya tiene 10 etiquetas, el máximo. Quita
  una para poner otra.". El resto igual.
- **Pruebas:** `isTagLimitReached` (9 y 10); VM con 10 no llama a la API;
  422 `too_many_tags` va al campo y recarga; widget: con 10, campo y botón
  desactivados y la ayuda nueva; quitar una los activa.
- **Riesgo:** un álbum con más de 10 (solo en bases de prueba de antes)
  se ve igual y no deja agregar hasta bajar de 10.

## 10. A3 · Invitaciones

Medido en el mockup (2026-12-11, con permiso de Victor): V4OpcionesAlbum,
V4Miembros, V4Invitar, V4InvitacionEnviada y V4AceptarInvitacion. No hace
falta abrirlo otra vez para A3b: V4Miembros ya está anotado aquí.

### 10.1 Datos

- **Cliente:** se regenera desde el backend de A3 (PR #43): trae
  `InvitationsApi` o los métodos nuevos de `AlbumsApi` (lo que genere
  `dart-dio`) y los modelos `InviteRequest`, `InvitationResponse`,
  `InvitationPreviewResponse` y `JoinedAlbumResponse`.
- **`ApiErrorCode`:** `alreadyMember`, `cannotInviteYourself`, `albumFull`,
  `invitationNotFound`, `invitationExpired`,
  `invitationForAnotherAccount`.
- **`lib/repositories/invitation.dart`:** `Invitation(id, email, role,
  expiresAt)`, `InvitationPreview(albumId, albumName, role, invitedBy?,
  expiresAt)` con `Inviter(firstName, paternalSurname, username)`, y
  `JoinedAlbum(albumId, role)`. `role` usa el `AlbumRole` que ya existe.
- **`lib/repositories/invitations_repository.dart`** (aparte de
  `albums_repository.dart`, que ya va por 140 líneas): `invite(albumId,
  email, role)`, `pending(albumId)`, `revoke(albumId, invitationId)`,
  `preview(token)` y `accept(token)`. Los errores pasan por `ApiError`,
  como en el resto.

### 10.2 ViewModels (`lib/view_models/albums/`)

- **`AlbumInvitationsViewModel`** (`AsyncNotifier` por álbum, autoDispose):
  carga `pending`; `revoke(id)` la quita de la lista al responder y deja el
  aviso "Invitación anulada" en `albumNoticeProvider`; 404 → estado "no
  disponible".
- **`InviteViewModel`** (por álbum): correo, rol (`editor` por defecto) y
  `FormStatus`. `send()` valida el correo, llama a `invite`, agrega la
  invitación a `AlbumInvitationsViewModel` (sin otra petición; si el correo
  ya estaba, reemplaza su fila) y deja el aviso "Invitación enviada · vence
  en 24 h". Errores en el campo según HU-10.
- **`InvitationViewModel`** (por token, autoDispose): estados `loading`,
  `ready(preview)`, `accepting`, `accepted(joined)`, `signedOut`,
  `expired`, `notFound`, `otherAccount` y `failed` (red, con reintentar).
  Sin sesión no llama a la API. Al aceptar invalida `myAlbumsProvider` y
  deja el aviso "Ya eres parte de …".
- **`expiresInText(DateTime expiresAt, DateTime now)`**
  (`invitation_text.dart`): "Vence en 18 h", "Vence en menos de 1 h",
  "Venció". Recibe `now` (de `todayProvider`) para poder probarlo.

### 10.3 Pantallas

**Opciones del álbum:** fila nueva "Miembros" (ícono de personas,
subtítulo "Invitar y ver invitaciones"; en A3b pasa a "Invitar, cambiar
rol o sacar", como el mockup) entre "Editar" y "Borrar".

**Miembros** (`album_members_view.dart`, ruta `/albums/:id/members`):

- Barra con volver y título "Miembros" (15 px, 800), como Editar álbum.
- Tu fila: círculo de 40 px con el color de la categoría, tu nombre "(tú)"
  en 800 15 px, "Creaste el álbum" en 700 12 px `textSecondary` y "Dueño" a
  la derecha (800 13 px). Filas de 62 px con borde inferior `divider`.
- "INVITACIONES PENDIENTES" con el estilo de etiqueta de siempre
  (`labelMedium`, como "MIS ÁLBUMES") y una `card` por pendiente: ícono de
  sobre en `primary`, "correo · Editor" en 800 14 px, "Vence en 18 h" en
  700 12 px y un chip "Anular" en `danger` de 44 px, que abre la hoja
  `revoke_invitation_sheet.dart` (como "Sacar del álbum": título,
  `SheetPoints`, botón rojo con `isLoading`, "Cancelar" y `PopScope`).
- Debajo, la ayuda del mockup: "Editor: sube fotos y textos y genera
  recuerdos. Lector: solo ve y descarga."
- Botón fijo abajo como el formulario del álbum: "Invitar al álbum" con
  ícono "+".
- Cargando, error con `RetryMessage` y 404 como la pantalla del álbum.
- Ancho máximo `AppLayout.wideWidth` (el de todas las pantallas, §13).

**Invitar al álbum** (`invite_view.dart`, ruta `/albums/:id/members/invite`):

- Barra con cerrar (X) y título "Invitar al álbum".
- `AppTextField` "Correo de la persona" (teclado de correo,
  `correo@ejemplo.com`) con la ayuda "Si no tiene cuenta, tendrá 24 horas
  para crearla.".
- "PERMISO" y `AppSegmented` de dos partes con subtítulo ("Sube y genera",
  "Solo ve"): se le agrega a `AppSegmented` un `subtitleOf` opcional (56 px
  de alto cuando lo usa), sin cambiar a quienes ya lo usan.
- `card` con ícono de sobre: "La invitación es de un solo uso y vence en 24
  horas. Si vence, puedes enviar otra."
- Botón fijo "Enviar invitación" con ícono de sobre; `isBusy` al enviar.
- Al enviar bien: `pop` a "Miembros", que muestra el aviso.

**Aceptar invitación** (`invitation_view.dart`, ruta `/invitations`):

- Sin barra (como el mockup). Chip "Abriste una invitación" con ícono de
  sobre, centrado.
- Dos polaroids superpuestas (`PolaroidHeader`), −6° y 3°; la de adelante
  con el color de "personalizada" y el nombre del álbum en Fraunces 700
  15 px (P4).
- Título Fraunces 700 26 px centrado: "Victor Vergara te invitó a su
  álbum" (si `invitedBy` es null: "Te invitaron a un álbum"); "Entrarás
  como **Editor**: podrás subir fotos y textos y generar recuerdos." /
  "como **Lector**: podrás ver y descargar." (15 px `textSecondary`);
  "La invitación vence en 20 horas" (800 12 px).
- Abajo: `PrimaryButton` "Aceptar invitación".
- Sin sesión: mismo encabezado, texto "Entra con la cuenta de ese correo
  para verla", `PrimaryButton` "Iniciar sesión" y `SecondaryButton` "No
  tengo cuenta: crearla".
- Errores: `AuthMessageScaffold` (como verificar correo) con el texto de
  HU-12 y "Ir a Inicio"; con otra cuenta, "Cerrar sesión".
- Ancho máximo `AppLayout.wideWidth` (el de todas las pantallas, §13).

### 10.4 Rutas y sesión

- `AppRoutes.invitation = '/invitations'` es una ruta de enlace (D80): se
  ve con o sin sesión, como `/verify-email`. Va en `_linkPaths` y
  `_authPaths`.
- **Volver después de entrar:** "Iniciar sesión" lleva a
  `/login?from=/invitations?token=…`. `redirectFor`, con sesión en
  `/login`, sigue el `from` si es de esta app (`_sameSiteLocation`) y no es
  una ruta de auth; si no, Inicio como hoy. Solo se cambia eso.
- "No tengo cuenta: crearla" lleva a `/register` (P2). "Revisa tu correo"
  agrega la línea de P2 solo si se llegó desde una invitación: lo marca
  `invitationSignupProvider`, en memoria (llevar un parámetro por las tres
  pantallas del registro sería más frágil; el enlace sigue en el correo).
- `/albums/:id/members` y `/albums/:id/members/invite` son subrutas del
  álbum, como `edit`.

### 10.5 Pruebas (con `engineering:testing-strategy`)

- Repositorio con un dio falso: los cinco métodos y sus errores.
- `expiresInText`: 18 h, 59 min, vencida.
- `redirectFor`: `/invitations` sin sesión se queda; `/login?from=…` con
  sesión va al `from`; un `from` de otro sitio o de auth va a Inicio.
- VMs: invitar (correo inválido no llama; 409 y 422 ×2 al campo, 429
  como error general; reinvitar reemplaza la fila), anular, y todos los estados de
  `InvitationViewModel`.
- Widgets: Miembros (con y sin pendientes, anular), Invitar (enviar y
  errores), Aceptar invitación (con sesión, sin sesión y cada error).
- `integration_test`: invitar, leer el enlace en Mailpit, abrirlo con la
  cuenta equivocada ("es para otro correo") y anular. Aceptar con una
  segunda cuenta queda en la prueba manual (crear otra cuenta en el
  recorrido lo alargaría mucho).
- Acceso entre cuentas (RNF-02): lo cubre la API; en la app, con otra
  cuenta se ve el 403 y no el álbum.

### 10.6 Riesgos

- **Correo que no llega:** el dueño ve la pendiente y puede invitar otra
  vez (aviso en la ayuda).
- **Abrir el enlace en Android:** el enlace es de la app web
  (`WEB_APP_ORIGIN`). En el emulador se prueba pegando la ruta; los enlaces
  que abren la app Android son otra decisión (fuera de A3).
- **Contador de personas:** la app no sabe cuántos miembros hay hasta A3b;
  el tope (RN-80) solo llega como 422 `album_full` en el campo.

## 11. A3b · Miembros

Sin abrir otra vez el mockup: V4Miembros está en §10.3 (filas de 62 px,
círculo de 40 px, nombre 800 15 px, línea de abajo 700 12 px
`textSecondary`, rol a la derecha 800 13 px).

### 11.1 Datos

- **Cliente:** se regenera desde el backend de A3b (PR #44): los cuatro
  métodos de miembros en `AlbumsApi`, `MemberResponse`,
  `MemberListResponse`, `MemberRoleRequest`, y `AlbumListItemResponse` con
  `owner` en la lista.
- **`ApiErrorCode`:** `ownerRoleFixed`, `ownerCannotLeave`,
  `memberNotFound`.
- **`lib/repositories/album_member.dart`:** `AlbumMember(userId, firstName,
  paternalSurname, username, role)` con `fullName`. `Album` suma `owner`
  (`AlbumOwner(firstName, paternalSurname, username)`), solo en la lista
  (en el álbum abierto es null).
- **`lib/repositories/members_repository.dart`** (aparte: los otros dos ya
  pasan de 120 líneas): `members(albumId)`, `changeRole(albumId, userId,
  role)`, `remove(albumId, userId)` y `leave(albumId)`.

### 11.2 ViewModels (`lib/view_models/albums/`)

- **`AlbumMembersViewModel`** (`AsyncNotifier<List<AlbumMember>?>` por
  álbum, autoDispose, sin reintentos; `null` = no disponible, 404):
  - `changeRole(member, role)`: reemplaza la fila con lo que responde la
    API y avisa "Ana Ríos ahora es Lector."; 404 `member_not_found` →
    recarga y avisa "Esa persona ya no es miembro del álbum."; devuelve el
    error general si falla.
  - `remove(member)`: la quita de la lista y avisa "Sacaste a Ana Ríos del
    álbum."; devuelve el error si falla.
- **`LeaveAlbumViewModel`** (uno solo, autoDispose, `FormStatus`; el álbum
  llega en `leave(album)`): `leave(album)`
  llama a la API, invalida `myAlbumsProvider` y deja en Inicio el aviso
  "Saliste de Viaje a Cusco."; 404 → igual que si hubiera salido (ya no
  está).
- **`albumPeopleCount`** (`members.length + pendientes`) y
  `isAlbumFull` (≥ `maxPeoplePerAlbum = 10`) en `invitation_text.dart` (P3).

### 11.3 Pantallas

**Barra del álbum (P1):** `IconButton` `Icons.group_outlined` (46 px,
"Miembros del álbum") antes de "⋯", para todos los roles. En "⋯", la fila
"Miembros" pasa a "Invitar, cambiar rol o sacar".

**Miembros** (`album_members_view.dart`, mismo `/albums/:id/members`):

- Mira mi rol en `albumProvider` y los miembros en
  `albumMembersProvider`. Solo el dueño mira además
  `albumInvitationsProvider` (a los demás la API les da 403).
- La lista reemplaza a `_OwnerRow`: `MemberRow` (`member_row.dart`) por
  persona, con círculo (dueño: color del álbum; los demás: `avatar`), nombre
  y apellido (+ " (tú)" si el @usuario es el mío, de `myProfileProvider`),
  "@usuario" debajo y el rol. El dueño toca las filas de los demás (P2),
  que llevan `Icons.chevron_right` (`textSecondary`) después del rol.
- Sobre la lista, la etiqueta "PERSONAS" (`labelMedium`); para el dueño,
  "PERSONAS · 3 DE 10" (P3), contando miembros y pendientes.
- Dueño: pendientes, ayuda y "Invitar al álbum" como en A3. Con 10 personas
  el botón se desactiva y la ayuda dice el texto de P3.
- Editor o lector: sin pendientes; la ayuda queda; el botón fijo es
  `PrimaryButton` "Salir del álbum" (`isDanger`, ícono `logout`).

**Hoja del miembro** (`member_options_sheet.dart`, `showAppSheet`): título
con el nombre, `@usuario` debajo, filas como "Opciones del álbum": "Hacer
lector"/"Hacer editor" (ícono `swap_horiz`) y "Sacar del álbum" (`danger`,
ícono `person_remove_outlined`). Cambiar el rol cierra la hoja y llama al
VM; sacar abre la confirmación.

**Confirmaciones** (`remove_member_sheet.dart` y `leave_album_sheet.dart`):
como "¿Borrar …?" pero sin escribir el nombre: título, `SheetPoints` con el
texto de HU-15 o HU-16, `PrimaryButton` rojo con `isBusy` y "Cancelar".
Mientras espera no se cierra (`PopScope`).

**Inicio (P4):** en "COMPARTIDOS CONMIGO", `AlbumCard` muestra "De Ana
Ríos · Editor" en una línea con `ellipsis` (sin dueño: solo el rol). En voz
alta se lee completo.

### 11.4 Pruebas

- Repositorio con un dio falso: los cuatro métodos, `owner` en la lista y
  los errores nuevos.
- VMs: lista; cambiar el rol (bien, mismo rol, 404 `member_not_found`
  recarga); sacar; salir (invalida la lista de Inicio, aviso, 404).
- `isAlbumFull` (9 y 10).
- Widgets: Miembros como dueño (filas que se tocan, hoja, confirmar
  sacar, tope de 10) y como lector (sin pendientes ni toques, salir con
  confirmación y vuelta a Inicio); barra del álbum con el ícono para los
  tres roles; tarjeta compartida con "De … · Editor".
- `integration_test`: el dueño abre Miembros por el ícono y ve su fila con
  "Dueño". Cambiar el rol, sacar y salir necesitan una segunda cuenta que
  acepte: quedan para la prueba manual (como aceptar en A3).

### 11.5 Riesgos

- **Rol cambiado mientras miro:** si el dueño me pasa a lector con el álbum
  abierto, la API me niega la acción (403); la app ya lo muestra como
  error general. Al volver a abrir el álbum se ve el rol nuevo.
- **Me sacan con "Miembros" abierto:** la próxima acción da 404 y se ve
  "Este álbum ya no está disponible.".

## 12. A4a · Fotos y portada

Medido en el mockup una sola vez (2026-12-15). Las propuestas P1 a P6 están en
requirements.

### 12.1 Medidas del mockup

| Pantalla | Medidas |
|---|---|
| Álbum (V4Album) | Botones "Subir fotos" y "Escribir" en 2 columnas, `btn2` (borde 2 px `primary`, radio 16) de 48 px y 15 px, separación 8. Etiqueta `lbl` (800, 12 px, .05em). Cuadrícula de 3 columnas, separación 5, celdas de 104 px de alto, radio 6. |
| Lector (V4AlbumLector) | Tarjeta `card` (radio 16, padding 12/14) con ícono de ojo `primary` 18 px y texto 700 13 px, interlineado 1.45. Sin botones. |
| PC (W4Album) | Botones a la derecha del título (48 px, ancho según texto). Cuadrícula `auto-fill` de 150 px mínimo, celdas de 150 px, separación 8. |
| Subir fotos (V4SubirFotos) | Barra con ✕ y "Subir fotos" (800 15 px). Tira de miniaturas de 64 px, radio 8, separación 10; la elegida con contorno 3 px `primary` a 2 px; las otras con opacidad .75; "+" con borde punteado 2 px `#B9A88F`. Selectores `sel` (52 px, borde 1.5 `#DCCDB8`, radio 14) en columnas 1 : 1.4 : 1.1. Ayuda 700 12 px `textSecondary`. Abajo, en `BottomActions` (sin franja desde 2026-12-17, §13): casilla de 24 px (radio 7, `primary`) y el botón principal. |
| Fotos subidas (V4FotosSubidas) | Aviso oscuro (`textPrimary`, radio 14) con ✓ `toastIcon`: el `AppToast` de siempre. |
| Foto (V4Foto) | Foto arriba de 330 px. "Volver" (46 px) va fuera de la foto, en una barra fija arriba (no se va con el scroll y está también mientras carga) con el nombre del álbum cortado con "…" si es largo (`AuthTopBar`, la misma barra del álbum y del registro: flecha de 46 px con ícono de 24 px en el mismo lugar): dentro de la foto se confundía con la flecha de la foto anterior (pedido de Victor, 2026-12-27). Fecha con `lbl`; "Subida por" 700 13 px `textSecondary`. Botones `btn2` de 50 px en 2 columnas; "Borrar" en `danger`. |
| Borrar foto (V4BorrarFoto) | Hoja con miniatura de 64 px (radio 8) junto al título Fraunces 700 24 px; puntos de 15 px; botón `danger` y "Cancelar". |
| Editar álbum (V4EditarAlbum) | Fila de la portada: `card` con miniatura de 52 px (radio 6), texto 800 14 px y chip "Cambiar" de 40 px. Se usa en la hoja "Portada" (P4). |

**Ajustes para que todo sea uniforme:**

- "FOTOS" y "FECHA DE LA FOTO" usan `labelMedium` (13 px), como las demás
  etiquetas desde A1.
- Los botones del álbum usan `SecondaryButton` (el de "Cancelar") en su
  altura de siempre; no se agrega otra altura de 48 px.
- Los títulos de las hojas usan `titleLarge`, como desde A1.
- Fecha de la foto: **un solo campo** "FECHA DE LA FOTO" con la misma caja
  que las fechas de "Nuevo álbum" y de nacimiento (52 px, radio 14), que
  abre la misma hoja de ruedas (día, mes y año), con "Sin día" como
  primera opción del día. El mockup tenía tres selectores sueltos; se
  cambió para que se vea y se use igual que las otras fechas de la app, y
  para no abrir una lista de 127 años. La caja pasa a
  `widgets/app_picker_field.dart` (`AppPickerField`), y `AppDateField` la
  usa.
- El "+" de la tira lleva borde continuo de `chipDashed`: Flutter no
  dibuja bordes punteados sin otra dependencia.
- La foto de "Foto" se ve completa sobre `textPrimary` (no se recorta);
  la cuadrícula sí recorta (`BoxFit.cover`).

### 12.2 Datos

- **Cliente:** se regenera desde el backend de A4a (PR #45): `PhotosApi` (o
  los métodos en `AlbumsApi`, según cómo los agrupe el generador),
  `PhotoResponse`, `PhotoListResponse`, `UploaderResponse`,
  `SetCoverRequest`, y `cover` y `cover_photo_id` en `AlbumResponse` y
  `AlbumListItemResponse`.
- **`ApiErrorCode`:** `photoTooLarge`, `unsupportedPhotoType`,
  `invalidPhotoDate`, `invalidCursor`. El 503 `storage_unavailable` no
  necesita uno propio: `ApiError.fromDio` ya convierte todo 5xx en
  `network`, que tiene el mismo mensaje.
- **`lib/repositories/photo.dart`:**
  - `Photo(id, takenOn, width, height, uploadedBy, createdAt)`; `takenOn`
    es un `PhotoDate` con el día en null si la API dice `day_known: false`
    (RN-81). `uploadedBy` es `AlbumOwner?` (ya existe: nombre, apellido,
    usuario; null = cuenta eliminada).
  - `PhotoPage(items, nextCursor)`.
  - `PhotoDate(year, month, day?)` con `isFuture(now)`.
  - `PickedPhoto(name, bytes)`: lo que llega de `image_picker`, sin tipos
    del paquete fuera del repositorio.
- **`Album`** suma `cover` (`AlbumCover?`: `photo(photoId)` o `upload`).
  `AlbumsRepository.toAlbum` queda público: `PhotosRepository` lo usa para
  el álbum que devuelven las acciones de la portada.
- **`lib/repositories/photos_repository.dart`** (`PhotosRepository`):
  - `photos(albumId, {cursor})` → `GET …/photos`.
  - `upload(albumId, PickedPhoto, PhotoDate)` → `POST …/photos` (multipart
    con `MultipartFile.fromBytes`: sirve en web).
  - `delete(albumId, photoId)` → `DELETE`; un 404 cuenta como borrada.
  - `setCover(albumId, photoId)`, `uploadCover(albumId, PickedPhoto)`,
    `removeCover(albumId)`: devuelven el `Album` (quitar: nada).
  - `thumbnail(albumId, photoId)`, `file(albumId, photoId)` y
    `cover(albumId)` devuelven un `ImageProvider` (`ApiImage`, abajo).
- **`ApiImage`** (`lib/repositories/api_image.dart`): `ImageProvider` que
  pide los bytes con el mismo `dio` (sesión e interceptor) y los decodifica.
  La clave es la ruta, así el `imageCache` de Flutter guarda las ya vistas
  y no las vuelve a pedir al ir y volver. Como pide bytes, un error de la
  API también llega en bytes: lo lee como JSON para no perder el `code`.
  Los métodos de bytes del cliente generado devuelven `void` (la API no
  declara un esquema binario), así que usa el `dio` del cliente con la
  marca de token (`bearerAuthExtra`, ahora en `api_client.dart`). Las vistas solo ven un
  `ImageProvider`, nunca `dio` (§7 del CLAUDE.md).
- **`lib/repositories/photo_picker.dart`** (`PhotoPicker`): envuelve
  `image_picker` (`pickMultiImage` y `pickImage` con `maxWidth` y
  `maxHeight` 3840 e `imageQuality` 90, P2) y devuelve `PickedPhoto`. En los
  tests se reemplaza por un doble.

### 12.3 ViewModels (`lib/view_models/albums/`)

- **`AlbumPhotosViewModel`** (`AsyncNotifier<PhotoList>` por álbum,
  autoDispose): `items`, `loadMore()` (como `myAlbumsProvider`: un error no
  borra lo cargado; un `invalid_cursor` recarga desde el inicio),
  `reload()`, `add(photos)` y `remove(photoId)` para no volver a pedir todo
  tras subir o borrar. `add` las pone en el orden de la API (fecha con día 1
  si no se sabe, subida e id, de más nuevo a más viejo); si una va después
  de la última cargada y hay más páginas, no se agrega: llega con "Cargar
  más" y así no se repite. Mira `sessionProvider` (RNF-02).
- **`UploadPhotosViewModel`** (autoDispose, por álbum): estado con las
  fotos elegidas (`PickedPhoto`, `PhotoDate`, error), la elegida, "usar la
  misma fecha", y `progress` (2 de 3).
  - `pick()`, `remove(index)`, `select(index)`, `setDate(date)`.
  - `upload()`: de a una; las que suben pasan a `AlbumPhotosViewModel.add`;
    las que fallan se quedan con su motivo (§12.6). 403 o 404 detienen todo.
  - Fecha inicial (P3): mes de inicio del álbum, o el mes actual si no
    tiene fecha o si empieza en el futuro.
  - El estado, los motivos (`UploadProblem`) y los avisos van en
    `upload_photos_state.dart`. `upload()` devuelve cómo terminó
    (`allUploaded`, `someFailed` con su aviso, `stopped`, `ignored`) para
    que la vista sepa si vuelve al álbum. Si no sube ninguna, el aviso dice
    "No se subió ninguna foto." en lugar de "Se subieron 0 de 3 fotos.".
  - Cambiar la fecha quita el motivo "fecha no válida" de esa foto; los
    demás motivos siguen hasta reintentar.
- **`DeletePhotoViewModel`** (autoDispose, `delete_photo_view_model.dart`):
  `delete(album, photo)` para la hoja "Borrar foto", con su estado de
  envío y error (403: "Solo puedes borrar las fotos que subiste."). Al
  borrar avisa "Foto borrada." en el álbum, llama a
  `AlbumPhotosViewModel.remove` y, si era la portada, invalida el álbum y
  `myAlbumsProvider`.
- **`AlbumCoverViewModel`** (autoDispose, por álbum): `choose(photoId,
  {place})`, `upload()` (usa `PhotoPicker`; cancelar no hace nada) y
  `remove()`. "Usar como portada" en "Foto" también usa `choose`, con
  `place: AlbumNoticePlace.photo` (lugar nuevo) para que el aviso salga en
  la foto y no después en el álbum. Al terminar invalida `albumProvider(id)`
  y `myAlbumsProvider`, y saca del `imageCache` la portada vieja (`evict`),
  porque la ruta `…/cover` no cambia. Un error queda en el estado (la hoja
  lo muestra); un 404 dice "Esa foto ya no está en el álbum." y recarga el
  álbum y la cuadrícula.
- **`canDeletePhoto(album, photo, myUsername)`** en
  `view_models/albums/photo_rules.dart`: dueño o el editor que la subió
  (RN-54); una foto de una cuenta eliminada, solo el dueño. Solo oculta el
  botón: decide la API.
- **`photoDateText`** y **`photoDateLabel`** en
  `views/albums/photo_date_text.dart`, junto a `album_dates_text.dart` (usan
  `spanish_dates.dart`, que es de las vistas): "12 de marzo de 2026" o
  "marzo de 2026" (RN-81), y en mayúsculas para la etiqueta.
- Cada vez que la sesión cambia (salir, entrar, sesión vencida) se vacía el
  `imageCache`, para que la cuenta siguiente no vea imágenes de la anterior
  (RNF-02). Lo hace `MemoriesApp` (`main.dart`) con un `ref.listen`: así el
  `SessionNotifier` no depende de Flutter.

### 12.4 Pantallas

**Álbum** (`album_view.dart`, que ya tenía 377 líneas: el encabezado pasa a
`album_header.dart`, su fila de categoría y etiquetas a
`album_category_and_tags.dart` y las fotos a `album_photos_section.dart`;
la pantalla es un `CustomScrollView`). Las vistas piden las imágenes a
`photoImagesProvider` (`view_models/albums/photo_images.dart`: miniatura,
foto y portada como `ImageProvider`), nunca al repositorio. `Album` suma
`canUpload` (dueño o editor), como `canTag`:

- Dueño y editor: `SecondaryButton` "Subir fotos" (ícono `upload`) a todo el
  ancho en el teléfono; en PC (más de 600 px), a la derecha del título.
- Lector: `ViewerNoticeCard` (texto de HU-18).
- "FOTOS" y `SliverPhotoGrid` (`photo_grid.dart`): 3 columnas, separación 5, alto
  104 px; en PC `SliverGridDelegateWithMaxCrossAxisExtent(150)` con alto 150
  y separación 8. Cada celda: `PhotoTile` con `Image(ApiImage)`,
  `BoxFit.cover`, radio 6, color del álbum mientras carga. `LoadMore` debajo.
- Vacío y error como en HU-18.

**Subir fotos** (`upload_photos_view.dart`, ruta `/albums/:id/photos/new`):
abre la galería al entrar (si se cancela sin elegir, vuelve al álbum).
Si después se quitan todas las de la tira, dice "No hay fotos elegidas." y
ofrece "Elegir fotos" (prueba manual del 2026-12-29: quedaba vacía).
Tira (`picked_photo_strip.dart`), "FOTO 1 DE 3", el campo "Fecha de la
foto" (`AppPickerField`) que abre `photo_date_sheet.dart` (ruedas de día
con "Sin día" primero, mes y año de 1900 al actual; no deja pasar de hoy),
ayuda, y abajo la casilla (solo con más de una foto) y `PrimaryButton`
("Subir 3 fotos" / "Subiendo 2 de 3…" / "Reintentar 1 foto"; el texto
mientras carga es `loadingLabel`, nuevo y opcional en `PrimaryButton`).
Mientras sube, cerrar o volver abre `leave_upload_sheet.dart` ("¿Dejar de
subir?", "Dejar de subir" en rojo y "Seguir subiendo"); la foto que
termina después de salir igual pasa a la cuadrícula. Error de una foto:
texto `danger` bajo la fecha y un punto rojo en su miniatura.

**Foto** (`photo_view.dart`, ruta `/albums/:id/photos/:photoId`):
`PageView` sobre las fotos ya cargadas (pide más al llegar al final, P6),
`InteractiveViewer` para acercar, `Image(ApiImage file)` con
`BoxFit.contain` sobre `textPrimary`, alto `min(55 % de la pantalla, 480)`.
"Volver" flotante como el mockup; en PC, flechas a los lados y teclado
(←, →, Esc). La fecha, "Subida por…" y los botones van en
`photo_details.dart`. "Borrar" es un `SecondaryButton` con `isDanger`
(nuevo: borde y texto rojos). Debajo: fecha, "Subida por…", y botones en 2 columnas:
"Usar como portada" (dueño) y "Borrar" (`danger`, si `canDeletePhoto`). Si
ninguno aplica, no hay fila de botones.

**Hojas** (`showAppSheet`):

- **Borrar foto** (`delete_photo_sheet.dart`): miniatura de 64 px y título,
  `SheetPoints` (HU-19), `PrimaryButton(isDanger)` con `isBusy` y "Cancelar";
  `PopScope` mientras espera.
- **Portada** (`album_cover_sheet.dart`, desde la fila nueva de "⋯"): fila
  de la portada de ahora (miniatura de 52 px o el color del álbum con "Sin
  portada") y `OptionRow`s: "Elegir una foto del álbum" (`photo_library`),
  "Subir una imagen" (`upload`) y "Quitar portada" (`danger`,
  `hide_image`). "Subir una imagen" dice debajo "No se suma a las fotos del
  álbum". Quitar no pide confirmación (se puede volver a poner). Mientras una
  acción espera, las filas quedan sin `onTap` (`OptionRow.onTap` pasa a ser
  opcional) y un error queda en la hoja con `FormMessage`. Elegir cierra la
  hoja y abre `choose_cover_view.dart` (ruta `/albums/:id/cover`): "Elegir
  portada", "Toca la foto que quieres de portada." y la misma `PhotoGrid`; al
  tocar una se aplica y vuelve, y un error sale como aviso.

**Inicio** (`album_card.dart`): si `album.cover` no es null, el bloque de 104
px (150 en PC) muestra `Image(ApiImage)` con `BoxFit.cover` (la miniatura
de la foto, o `…/cover` si es subida) y un degradado de `textPrimary` al
60 % abajo para que se lea la categoría (`AppColors.coverShade`; el
degradado aparece con la imagen, no antes). Mientras carga o si falla, el
color de la categoría. La imagen llega por `photoImagesProvider.cover`.

**Rutas** (`app_router.dart`): `/albums/:id/photos/new`,
`/albums/:id/photos/:photoId` y `/albums/:id/cover`, subrutas del álbum.
`new` va antes que `:photoId`. Abrir `/albums/:id/photos/:photoId` desde un
enlace (sin la lista cargada) pide la primera página; si la foto no está
ahí, dice "Esa foto ya no está en el álbum." con "Volver al álbum". No se
muestra sola: la API no tiene un endpoint con la fecha y quién subió una
sola foto, y sin eso "Foto" quedaría a medias.

### 12.5 Errores

| Caso | Qué pasa |
|---|---|
| 413 `photo_too_large` | En la foto: "Pesa más de 5 MB." (portada: en la hoja) |
| 422 `unsupported_photo_type` | "No es JPEG, PNG ni WebP." |
| 422 `invalid_photo_date` | "Elige una fecha válida que no esté en el futuro." |
| 503 `storage_unavailable`, red | Subir: "No se pudo subir. Intenta de nuevo." Lista: `RetryMessage` |
| 403 al subir | "Solo el dueño y los editores pueden subir fotos." |
| 403 al borrar | "Solo puedes borrar las fotos que subiste." |
| 403 en la portada | "Solo el dueño puede cambiar la portada." |
| 404 del álbum | "Este álbum ya no está disponible." |
| 404 de una foto al borrar | Como borrada |
| 404 de una foto al abrir o como portada | Aviso "Esa foto ya no está en el álbum." y se recarga la lista |
| 400 `invalid_cursor` | Se recarga desde el principio |

### 12.6 Pruebas (con `engineering:testing-strategy`)

- Repositorio con un dio falso: lista y cursor; subir arma el multipart
  (archivo, año, mes, día solo si hay); borrar con 404 no falla; portada
  (elegir, subir, quitar); `cover` y `cover_photo_id` en `Album`; los cinco
  errores nuevos.
- `ApiImage`: dos instancias con la misma ruta son iguales (caché); un error
  de la API llega como error de imagen.
- `photoDateText` (con y sin día) y `canDeletePhoto` (dueño, editor suyo,
  editor ajeno, lector, cuenta eliminada).
- VMs: `AlbumPhotosViewModel` (cambio de cuenta, `loadMore`, `add`,
  `remove`); `UploadPhotosViewModel` (fecha inicial con y sin fecha del
  álbum, misma fecha o una por foto, todo bien, una falla con cada motivo,
  403 detiene, reintentar solo las que fallaron);
  `DeletePhotoViewModel` (borrar la portada invalida la lista);
  `AlbumCoverViewModel` (los tres caminos y el `evict`).
- Widgets: álbum como dueño, editor y lector (botón, tarjeta, vacío,
  cuadrícula, "Cargar más"); Subir fotos (fechas, casilla, progreso,
  errores por foto); Foto (botones según rol, deslizar); hoja de borrar
  (texto extra si es la portada); hoja de portada; tarjeta de Inicio con y
  sin portada. Las imágenes se prueban con un `ImageProvider` falso.
- `integration_test`: subir una foto PNG pequeña (bytes en el test, con un
  `PhotoPicker` doble), verla en la cuadrícula, ponerla de portada, verla en
  Inicio y borrarla.
- Manual: Chrome (puerto 3000) y emulador, con fotos reales de varios MB,
  y con la segunda cuenta como editor y como lector.

### 12.7 Riesgos

- **Memoria en web:** las fotos elegidas viven en memoria hasta subir. Con
  P2 cada una queda en 1 a 3 MB; se limita a 20 por vez ("Puedes subir
  hasta 20 fotos por vez.").
- **Cómo genera `dart-dio` los endpoints de bytes:** si el método generado
  no devuelve los bytes (la API no declara el esquema binario), `ApiImage`
  usa el `dio` compartido con la ruta del cliente. Se revisa al regenerar.
- **Portada subida con la misma ruta:** si otra persona la cambia, esta
  sesión puede ver la vieja hasta recargar la app (la caché de Flutter no
  mira el `ETag`). Las fotos no tienen el problema: su ruta lleva el id.
  Se acepta; las propias se resuelven con `evict`.
- **`image_picker` en web** usa `<input type=file>`: no hay galería, sino el
  selector de archivos; está bien para PC.
- **Fotos de iPhone (HEIC)** elegidas desde Android o PC: la API las
  rechaza (RN-37) y se ve "No es JPEG, PNG ni WebP.". En Android,
  `image_picker` con `imageQuality` suele convertirlas a JPEG.
- **La lista cambia con "Foto" abierta** (termina una subida pendiente,
  se borra otra foto): la página vuelve a la foto que se veía
  (`jumpToPage` al índice de `_currentId`), para que la imagen, sus datos y
  "Borrar" sean de la misma. `AlbumPhotosViewModel.add` y `remove` no hacen
  nada si la cuadrícula ya se cerró.
- **Selector de archivos en web al recargar `/photos/new`:** sin un toque
  previo, Chrome podría no abrirlo. Se revisa en la prueba manual.

## 13. Un solo ancho en la web (2026-12-15)

Victor pidió que en la web todas las pantallas usen el ancho de Inicio y
del álbum (720 px, `AppLayout.wideWidth`), salvo Iniciar sesión, que se
queda en 420 px (`narrowWidth`) bajo su polaroid. `MaxWidthBox` usa 720 por
defecto y las hojas (`bottomSheetTheme`) también. En el teléfono no cambia
nada: la pantalla es más angosta que los dos anchos.

**Barra de desplazamiento al borde (2026-12-17, pedido de Victor).** Una
lista nunca va dentro de `MaxWidthBox`: si no, en PC su barra queda pegada
al contenido de 720 px. La lista ocupa toda la ventana y su contenido se
centra con `CenteredScrollArea` (`max_width_box.dart`): el `builder` recibe
el margen de cada lado, que se suma al padding de la lista, y el ancho de la
ventana. Las pantallas con `SingleChildScrollView` lo ponen afuera y
`MaxWidthBox` adentro, como las de auth. La barra de arriba, los pies y los
estados sin lista (cargando, error, vacío) van en su propio `MaxWidthBox`.
Las hojas miden 720 y su barra se queda en su borde. En el teléfono el
margen es 0. Pantallas: Inicio, álbum, "Foto", "Subir fotos", "Lugar de la
foto", "Elegir portada", Perfil, Administración y la invitación.

**Pie sin franja (2026-12-17, pedido de Victor).** El pie con el botón
principal ya no tiene fondo `surface` ni borde arriba: la franja de otro
color se veía suelta. Va sobre el fondo de la pantalla con `BottomActions`
(`widgets/bottom_actions.dart`: `SafeArea`, padding 20/12/20/20 y
`MaxWidthBox`). Lo usan `AuthFormScaffold` (todos sus formularios), "Subir
fotos" y "Lugar de la foto"; toda pantalla nueva con botón abajo lo usa. La
barra inferior de Inicio y Perfil sí conserva su fondo: es navegación, no un
pie.

## 14. A4b · Lugar de las fotos y cambiar la fecha

Requisitos: HU-21 a HU-24 y P1 a P6 (aprobados el 2026-12-17). Backend: PR #46,
fusionado. Medido en el mockup una sola vez (2026-12-17).

### 14.1 Medidas del mockup

| Pantalla | Medidas |
|---|---|
| Álbum (V4Album) | Insignia de lugar: círculo de 24 px `surface`, abajo a la derecha a 6 px, pin de 14 px `primary`. Sin leyenda junto a "FOTOS" (se quitó el 2026-12-17). |
| Subir fotos (V4SubirFotos) | `card` (padding 10, separación 8). Cabecera "LUGAR · opcional" (`lbl`). Mapa de 80 px, radio 12, fondo `#E6DCC8`, con pin y atribución. Fila: pin 18 px `primary`, nombre 800 15 px, chip "Cambiar" (44 px) y ✕ "Quitar lugar" de 44×44 en `danger`. Casilla "Usar esta fecha y lugar en las 3 fotos". "Desde la foto" no aplica (D59). |
| Lugar de la foto (V4CambiarLugar) | Barra con flecha y "Lugar de la foto". Campo de 52 px, radio 14, borde 2 px `primary`, lupa de 22 px, texto 700 16 px. Mapa de 150 px, radio 12. Filas de 60 px con borde inferior `divider`: pin 20 px `primary`, nombre 800 15 px, detalle 700 12 px `textSecondary`; la elegida con un cuadro de 24 px `primary` (radio 7) con ✓. Nota 12 px `textSecondary`. Abajo, en `BottomActions` (sin franja desde 2026-12-17, §13), el botón principal "Usar este lugar" con ✓. |
| Foto (V4Foto) | `card` (padding 8, separación 8, radio 16). Mapa de 96 px, radio 12, fondo `#E6DCC8`; pin de 32 px `primary` con borde `surface`. Atribución abajo a la derecha: 700 10 px `textSecondary` sobre `surface` al 85 %, radio 4. Fila: pin 18 px + nombre 800 14 px. |

**Ajustes para que todo sea uniforme:**

- "LUGAR · OPCIONAL" en `labelMedium` y mayúsculas, como "FECHA DE LA FOTO".
- Sin lugar, la caja "Agregar lugar" es `AppPickerField` (52 px, radio 14),
  igual que la fecha: las dos se ven y se usan igual.
- El campo de búsqueda usa `AppTextField` con el borde de foco de siempre
  (2 px `primary`), no un borde fijo, y la acción "Buscar" del teclado.
- El nombre del lugar va en 800 15 px en las tres pantallas (el mockup usa
  14 en "Foto").
- El fondo del mapa mientras cargan las teselas es un color nuevo del tema,
  `AppColors.mapBackground` (`#E6DCC8`).
- La tarjeta del lugar es un solo widget (`PhotoPlaceCard`) en "Subir
  fotos", "Editar foto" y "Foto"; en "Foto" sin botones.

### 14.2 Datos

- **Cliente:** se regenera desde el backend de A4b: `PhotoResponse.location`
  (`LocationResponse`), `UpdatePhotoRequest`, `LocationRequest`, `PlacesApi`
  (`PlaceResponse`, `PlaceListResponse`) y los campos `location_name`,
  `latitude` y `longitude` del multipart (el esquema se llama ahora
  `PhotoForm`).
- **`ApiErrorCode`:** `invalidLocation`, `placeNotFound`,
  `tooManyPlaceSearches`. El 503 `place_search_unavailable` ya llega como
  `network` (`fromDio` convierte todo 5xx); la pantalla de lugares tiene su
  propio texto para ese caso.
- **`lib/repositories/photo.dart`:** `PhotoLocation(name, latitude,
  longitude)` (`double`), `Photo.location` (`PhotoLocation?`) y
  `Photo.copyWith`. Sin tipos de `latlong2` fuera de las vistas.
- **`lib/repositories/place.dart`:** `Place(name, detail, latitude,
  longitude)` y `toLocation()`, que arma el nombre guardado (P2) y lo corta a
  150 caracteres.
- **`PhotosRepository`:**
  - `upload(albumId, photo, date, {location})` suma los tres campos de
    lugar si hay.
  - `update(albumId, photoId, PhotoChanges)` → `PATCH`. `PhotoChanges(date?,
    location, locationChanged)`: la fecha va con los tres campos
    (`day: null` es "sin día"); el lugar solo si `locationChanged`, y
    `location: null` lo quita. Como el cliente generado no distingue "no
    mandar" de `null` en un campo opcional, se revisa al regenerar (§14.7).
- **`lib/repositories/places_repository.dart`** (`PlacesRepository`):
  `search(query)` → `List<Place>`; `reverse(latitude, longitude)` →
  `Place?` (404 `place_not_found` es null).

### 14.3 ViewModels (`lib/view_models/albums/`)

- **`PlacePickerViewModel`** (`place_picker_view_model.dart`, autoDispose,
  con el lugar inicial como parámetro): estado con `results`, `selected`
  (`Place?` o el lugar inicial), `point` (el punto tocado), `status`
  (`idle`, `searching`, `naming`, `noName`, `error`) y `message`.
  - `search(text)`: valida 2 letras sin llamar a la API; si no, busca.
  - `select(index)`; `pickPoint(lat, lon)` llama a `reverse`.
  - Las respuestas viejas se descartan (un número de pedido): si toco el
    mapa dos veces, gana el último toque.
  - Errores a texto: 429, red/503 y el "sin resultados" de HU-23.
- **`UploadPhotosViewModel`:** `UploadItem.location`; `setLocation(location?)`
  sigue la casilla como `setDate` (`sameDate` pasa a `sameDetails`);
  `upload` manda el lugar; nuevo `UploadProblem.invalidLocation` ("Elige
  otro lugar para esta foto."), que se quita al cambiar el lugar.
- **`EditPhotoViewModel`** (`edit_photo_view_model.dart`, autoDispose, por
  álbum y foto): `date`, `location`, `hasChanges`, `isSaving`,
  `errorMessage`; `setDate`, `setLocation`, `save()`. Al guardar llama a
  `AlbumPhotosViewModel.replace(photo)` (nuevo: saca la vieja y la pone en
  su lugar según la fecha, con la misma regla de `add`) y avisa "Foto
  actualizada." en `AlbumNoticePlace.photo`. 404: avisa "Esa foto ya no está
  en el álbum." y recarga la lista.
- **`canDeletePhoto` pasa a `canChangePhoto`** (RN-83 usa la regla de
  RN-54): un solo nombre para "Borrar" y "Editar".

### 14.4 Pantallas

- **`PhotoMap`** (`views/albums/photo_map.dart`): `FlutterMap` fijo
  (`InteractionOptions(flags: InteractiveFlag.none)`, salvo en el selector),
  `TileLayer` con `https://tile.openstreetmap.org/{z}/{x}/{y}.png` y
  `userAgentPackageName: io.github.proyectomemories.memories`, un
  `MarkerLayer` con el pin y la atribución propia (texto de §14.1, P6). Zoom
  15 con un lugar; sin lugar, el mundo (zoom 1, §14.8). El proveedor de teselas sale
  de `mapTilesProvider` (`views/albums/map_tiles.dart`) para que las
  pruebas usen uno falso sin red. El mapa tiene `Semantics(label: "Mapa de
  …")` y `ExcludeSemantics` adentro.
- **`PhotoPlaceCard`** (`photo_place_card.dart`): mapa (80 px en "Subir
  fotos" y "Editar foto", 96 en "Foto") y la fila del nombre; con
  `onChange` y `onRemove` muestra "Cambiar" y la ✕.
- **`PhotoPlaceField`** (`photo_place_field.dart`): "LUGAR · OPCIONAL" y,
  sin lugar, `AppPickerField` "Agregar lugar"; con lugar, `PhotoPlaceCard`.
  Lo usan "Subir fotos" y "Editar foto". Abre el selector y devuelve lo
  elegido.
- **Lugar de la foto** (`place_picker_view.dart`, `Navigator.push` con
  `fullscreenDialog`, P4): barra con flecha y título, campo, `PhotoMap`
  interactivo (150 px; en PC 240) que mueve el pin al tocar, lista
  (`place_result_row.dart`), nota y barra de abajo con `PrimaryButton` "Usar
  este lugar". Devuelve `PhotoLocation`.
- **Subir fotos:** `PhotoPlaceField` bajo la fecha; la casilla dice "Usar
  esta fecha y lugar en las N fotos".
- **Foto:** `PhotoDetails` suma `PhotoPlaceCard` entre "Subida por…" y los
  botones, y "Editar" (`SecondaryButton`, ícono `edit`) junto a "Borrar"
  (P3). "Usar como portada" pasa a su propia fila a todo el ancho cuando hay
  tres botones.
- **Editar foto** (`edit_photo_sheet.dart`, `showAppSheet`): título "Editar
  foto", `AppPickerField` de la fecha (abre `photo_date_sheet`),
  `PhotoPlaceField`, `FormMessage` con el error, `PrimaryButton` "Guardar
  cambios" (`isBusy`, desactivado sin cambios) y "Cancelar". `PopScope`
  mientras guarda.
- **Cuadrícula:** `PhotoTile` suma la insignia (§14.1) si hay lugar y el
  lector dice "con lugar guardado". La leyenda "lugar" junto a "FOTOS" se
  quitó el 2026-12-17 (no se entendía).
- **PC (web):** todo dentro de los 720 px de §13; el mapa del selector más
  alto (240 px) porque sobra pantalla.

### 14.5 Errores

| Caso | Qué pasa |
|---|---|
| Buscar con menos de 2 letras | "Escribe al menos 2 letras." sin llamar a la API |
| Búsqueda sin resultados | "No encontramos ese lugar. Prueba con otro nombre o toca el mapa." |
| 429 `too_many_place_searches` | "Espera un momento antes de buscar otra vez." |
| 503 `place_search_unavailable`, red | "No pudimos buscar lugares ahora. Intenta de nuevo o marca el punto en el mapa." |
| 404 `place_not_found` (tocar el mapa) | "Lugar sin nombre" y "Toca otro punto o busca el lugar."; no se puede usar |
| 422 `invalid_location` al subir | En la foto: "Elige otro lugar para esta foto." |
| 422 `invalid_location` al editar | En la hoja: "Elige otro lugar." |
| 422 `invalid_photo_date` al editar | "Elige una fecha válida que no esté en el futuro." |
| 403 al editar | "Solo puedes cambiar las fotos que subiste." |
| 404 de la foto al editar | Aviso "Esa foto ya no está en el álbum." y se recarga la lista |
| Teselas que no cargan | Fondo `mapBackground` con el pin; el nombre se ve igual |

### 14.6 Pruebas (con `engineering:testing-strategy`)

- `Place.toLocation` (P2): con tres, dos, uno y ningún tramo; nombre largo
  cortado a 150.
- Repositorios con un dio falso: el multipart con y sin lugar; el `PATCH`
  manda solo lo que cambia (solo fecha, solo lugar, quitar lugar);
  `search`, `reverse` con 404 como null, y los tres errores nuevos.
- VMs: `PlacePickerViewModel` (validación, resultados, vacío, 429, red,
  tocar el mapa con y sin nombre, respuesta vieja descartada, lugar
  inicial); `UploadPhotosViewModel` (lugar en todas o en una, motivo
  `invalidLocation`); `EditPhotoViewModel` (sin cambios no llama, guarda y
  reemplaza en la lista, 403, 404, 422); `AlbumPhotosViewModel.replace`
  (cambia de posición al cambiar la fecha); `canChangePhoto`.
- Widgets (con teselas falsas): selector (buscar, elegir, "Lugar sin
  nombre", botón desactivado); "Subir fotos" con lugar; "Foto" con y sin
  lugar y "Editar" según rol; hoja "Editar foto"; insignia de la
  cuadrícula.
- `integration_test`: subir una foto con lugar elegido desde un `PlacesRepository`
  doble (no se llama a Nominatim en las pruebas), verla en "Foto", cambiar
  su fecha y quitarle el lugar. El buscador real solo en la prueba manual
  (necesita `GEOCODER_CONTACT` en el `.env` de cada uno).
- Manual: Chrome (puerto 3000) y emulador, buscando "Machu Picchu" y
  tocando el mapa, con la segunda cuenta como editor (no ve "Editar" en
  fotos ajenas) y como lector.

### 14.7 Riesgos

- **"No mandar" contra `null` en el `PATCH`:** `dart-dio` con
  `built_value` puede no mandar un campo en null, y "quitar lugar" necesita
  mandar `"location": null`. Si el cliente generado no lo permite, ese
  `PATCH` se arma con el `dio` del cliente y un mapa JSON (como `ApiImage`
  con los bytes), solo en `PhotosRepository`.
- **Teselas de OpenStreetMap:** su política no permite uso masivo ni sirve
  para producción con muchos usuarios; ya está en "Pendientes para el
  lanzamiento" (D99). `flutter_map` guarda las teselas en caché y el mapa es
  fijo en "Foto", así se piden pocas. Cambiar de proveedor es cambiar la URL
  en `PhotoMap`.
- **Privacidad:** el servidor de teselas ve la IP y la zona que se mira
  (D99, pendiente legal ya abierto). La app no manda el nombre ni el usuario.
- **Pruebas sin red:** `flutter_test` falla con pedidos HTTP reales; por eso
  `mapTilesProvider` (§14.4).
- **Tamaño de la app web:** `flutter_map` suma unos cientos de KB; se
  revisa el `flutter build web` antes del PR.
- **Tocar el mapa sin querer al desplazar** en el selector: el mapa tiene
  alto fijo y la lista va debajo, no encima.

### 14.8 Ajustes al implementar

- **El `PATCH` va por `patchWithNulls`** (riesgo de §14.7 confirmado): el
  `UpdatePhotoRequest` generado no manda los campos en null, y "sin día" y
  "quitar el lugar" los necesitan. Es el mismo helper que ya usan el perfil
  y el álbum: el cuerpo sale del serializador generado y se le agregan
  `day` o `location` en null.
- `Photo.copyWith` quedó como `Photo.withDetails(takenOn, location)`: es lo
  único que cambia al editar.
- `readApi` (en `api_error.dart`) reemplaza el `_call` que se repetía igual
  en cinco repositorios.
- `PhotoMap` crea **un** proveedor de teselas por mapa y lo guarda:
  `TileLayer` lo cierra al salir, y crear uno en cada `build` dejaba
  conexiones abiertas. Tiene su propio `MapController` y se mueve solo
  cuando cambia el punto (en el selector, sin cambiar el acercamiento que
  eligió la persona), así que no recibe un controlador de afuera.
- `AlbumPhotosViewModel.replace` deja la foto editada en la lista aunque
  su fecha nueva la mande después de la última cargada (si no, "Foto" diría
  que ya no está); `loadMore` junta las páginas sin repetir ids.
- Las tarjetas del lugar no llevan sombra, como `ViewerNoticeCard`: en la
  app ninguna tarjeta la tiene.
- `integration_test` usa un `PlacesRepository` doble y teselas falsas: el
  recorrido no le pregunta a Nominatim ni a OpenStreetMap.
- `PlacePickerStatus` no tiene `error`: un error de la búsqueda es un
  `message` con el estado `idle`, así la pantalla sigue mostrando lo que
  ya tenía. Los campos se llaman `chosen` (el lugar que se usará),
  `selectedIndex` y `pin` en vez de `selected` y `point`.
- **Buscar suelta el lugar anterior** (`chosen` vuelve a null y el pin se
  queda donde estaba): los resultados reemplazan su fila y "Usar este
  lugar" solo debe usar un lugar marcado con ✓ que se vea. Para quedarse
  con el anterior basta "Volver".
- El mapa sin lugar usa zoom 1, no 2: en los 150 px del selector se ven
  más continentes y es más fácil empezar a buscar el punto.
- El recorrido de `integration_test` le pone día a la foto (subió sin día) y
  le quita el lugar en un mismo `PATCH`, contra la API real.
- "Foto": la foto ya no va pegada arriba de borde a borde. Lleva 24 px
  arriba, 20 a los lados y radio 16, en el celular y en PC (pedido de Victor
  en la prueba manual, 2026-12-17).
- La tarjeta del lugar lleva un mapa de 120 px en "Subir fotos", "Editar
  foto" y "Foto" (el mockup tenía 80 y 96; Victor lo vio apretado en la
  prueba manual, 2026-12-17).

## 15. A4d · Fecha flexible de las fotos

Requisitos: HU-25 a HU-28 y P1 a P5. El mockup no tiene estas piezas: se usan
`AppPickerField`, `DateWheels` y `AppCheckboxRow`, que ya existen.

### 15.1 Datos

- **Cliente:** se regenera desde el backend de A4d (PR #47).
  - `PhotoResponse.datePrecision` (`year`, `month` o `day`) reemplaza a `dayKnown`.
  - En el multipart, `month` pasa a ser opcional.
  - `UpdatePhotoRequest` no cambia.
- **`PhotoDate`** (`lib/repositories/photo.dart`) pasa a `PhotoDate(year, [month, day])`, con `month` y `day` opcionales.
  - Un día sin mes no se puede crear: lo impide un `assert`, y las ruedas no lo permiten.
  - `isFuture` compara solo lo que se sabe: "2026" no es futuro en 2026.
- **`PhotosRepository`:**
  - `upload` manda `month` y `day` solo si los hay.
  - `_toPhoto` arma la fecha según `datePrecision`.
  - `update` sigue con `patchWithNulls`: "Sin mes" manda `month: null` y `day: null`.
- **`lib/repositories/photo_taken_date.dart`** (P1): `photoTakenDate(Uint8List bytes) → PhotoDate?`.
  - Lee solo el JPEG: el segmento APP1 `Exif`, el IFD0, el puntero al IFD de EXIF y las etiquetas `0x9003` (`DateTimeOriginal`) o `0x9004` (`DateTimeDigitized`). Su formato es `AAAA:MM:DD HH:MM:SS`.
  - Lee el orden de bytes `II` o `MM` y revisa cada largo antes de leer. Ante cualquier cosa rara, devuelve null, nunca un error.
  - No sigue el puntero al IFD del GPS.
- **`PickedPhoto`** suma `takenOn` (`PhotoDate?`), la fecha leída.
- **`PhotoPicker`** (P2):
  - **Android:** como hoy; lee la fecha de los bytes que devuelve `image_picker`.
  - **Web:** `pickMultiImage` y `pickImage` sin `maxWidth`, `maxHeight` ni `imageQuality`, así llega el original. Lee la fecha y llama a `shrinkPhoto(bytes)`.
  - `shrinkPhoto(bytes)` vive en `lib/repositories/photo_shrink_web.dart`, con un `photo_shrink.dart` que la importa según la plataforma; en Android no hace nada.
    - Decodifica con `createImageBitmap`.
    - Si un lado pasa de 3840 px, la achica.
    - La guarda en su mismo formato, con calidad 90 en JPEG y WebP (`OffscreenCanvas.convertToBlob`), como hace `image_picker_for_web`: un PNG no pierde su transparencia.
    - Un PNG o WebP sin nada que achicar queda como está. Un JPEG sin nada que achicar se vuelve a guardar y se usa el más liviano de los dos.
    - Si el navegador no abre la imagen, queda como está y la API decide.
- **`pubspec.yaml`:** `web: 1.1.2` pasa de transitiva a directa, con su comentario.

### 15.2 ViewModels

- **`UploadItem`** suma `fromPhoto` (`bool`): la fecha salió de la foto. `withDate` lo apaga.
- **`UploadPhotosState`**: `sameDetails` se divide en `sameDate` y `samePlace`.
- **`UploadPhotosViewModel`:**
  - **`pick()`:** cada foto con `takenOn` válida (no futura, desde 1900) empieza con esa fecha y `fromPhoto: true`. Las demás toman la fecha de la foto que se ve si `sameDate` está marcada, o la fecha inicial de hoy si no.
  - **La primera vez que se eligen fotos:** `sameDate` empieza en false si alguna trajo fecha (P5), y en true si ninguna.
  - **Al sumar con "+":** si alguna de las nuevas trajo fecha, `sameDate` se desmarca, para no mostrar "Usar esta fecha" marcada con fechas distintas. El lugar nuevo es el de la que se ve, como antes.
  - "Desde la foto" sale con un ícono antes del texto: `AppPickerField.helperIcon` (nuevo).
  - **`setSameDate(bool)` y `setSamePlace(bool)`:** al marcar, copian la fecha o el lugar de la que se ve a todas.
  - **`setDate` y `setLocation`:** cada uno sigue su propia casilla.
- **`EditPhotoViewModel`:** sin cambios de lógica. Usa el `PhotoDate` nuevo.

### 15.3 Pantallas

- **`PhotoDateSheet`:**
  - La rueda del mes tiene 13 opciones: "Sin mes" y los 12 meses.
  - Con "Sin mes", la rueda del día muestra solo "Sin día" y no se mueve (`DateWheel.enabled`, nuevo, con `ExcludeSemantics` y la lectura "no disponible").
  - Elegir un mes desde "Sin mes" deja el día en "Sin día".
  - Con el año actual, los meses llegan hasta el actual, como hoy.
- **`photo_date_text.dart`:**
  - `photoDateText` da "2024", "marzo de 2024" o "12 de marzo de 2024".
  - `photoSpokenLabel` da "Foto de 2024", "Foto de marzo de 2024" o "Foto del 12 de marzo de 2024".
- **"Subir fotos":**
  - El texto bajo "Fecha de la foto" es "Desde la foto", con `Icons.photo_camera_outlined` de 14 px, si `fromPhoto`; si no, "El año es obligatorio; el mes y el día, opcionales."
  - Abajo, dos `AppCheckboxRow` separadas por 4 px: "Usar esta fecha en las N fotos" y "Usar este lugar en las N fotos".
- **Ancho:** nada cambia. Todo sigue en 720 px en PC, con la barra de desplazamiento al borde (§13).

### 15.4 Errores

Sin códigos nuevos. 422 `invalid_photo_date` sigue siendo "Elige una fecha
válida que no esté en el futuro.". Si leer la fecha falla, la foto empieza con
la fecha inicial, sin mensaje.

### 15.5 Pruebas (con `engineering:testing-strategy`)

- **`photoTakenDate`:** con JPEG armados en la prueba:
  - con `DateTimeOriginal`, en orden `II` y en `MM`;
  - solo con `DateTimeDigitized`;
  - sin EXIF;
  - cortado a la mitad;
  - con largos falsos;
  - con una fecha imposible ("0000:00:00");
  - un PNG.
  
  En ningún caso lanza un error.
- **`PhotoDate`, `isFuture` y `photoDateText`:** los tres niveles.
- **`PhotosRepository`:** con un dio falso, `upload` sin mes, y `_toPhoto` con cada `date_precision`.
- **`UploadPhotosViewModel`:**
  - fecha leída o fecha inicial;
  - una fecha futura no se usa;
  - `sameDate` empieza desmarcada si alguna foto trajo fecha;
  - cada casilla por su lado;
  - `fromPhoto` se apaga al cambiar la fecha;
  - sumar fotos con "+".
- **Widget:**
  - "Sin mes" en la hoja (el día no se mueve; la vista previa dice "2024");
  - "Desde la foto" en "Subir fotos";
  - las dos casillas.
- **`shrinkPhoto`:** sin prueba automática, porque necesita el navegador. Se prueba a mano en Chrome con una foto del celular de más de 3840 px: debe subir con su fecha y pesar menos de 5 MB.
- **`integration_test`:** subir una foto con solo el año y verla como "2024".

### 15.6 Riesgos

- **El contrato se rompe:** hasta que entre este PR, `main` no lee las fotos. Va lo antes posible después del #47.
- **Base local:** la `0001` cambió. Cada integrante recrea su base (README del backend).
- **Fechas mal leídas:**
  - Algunas apps guardan `DateTimeOriginal` en la hora local sin zona; se usa tal cual, porque solo importa el día.
  - Un reloj mal puesto puede dar una fecha falsa pero válida: por eso se marca "Desde la foto" y se puede cambiar.
- **Web, fotos HEIC** (iPhone pasado a la PC): el navegador casi nunca las abre y la API no las acepta. Siguen fuera, como hoy ("No es JPEG, PNG ni WebP.").
- **Web, memoria:** se lee el original completo (hasta unos 20 MB por foto). Con 20 fotos, el navegador las procesa de a una.

## 16. A4e · Orden de las fotos

Requisitos: HU-30 a HU-32 y P1 a P5 de A4e revisada (**aprobados** el
2026-12-20, D104). Usa el backend A4e revisado (PR #50) con el cliente
regenerado. La primera versión (D103: cuatro modos y pantalla "Ordenar
fotos") se quitó entera.

### 16.1 Repositorios

- `Album` ya no tiene `photoOrder`; suma `canArrange` (dueño o editor).
  `AlbumChanges` ya no manda el orden.
- `PhotosRepository.arrange(albumId, List<String> photoIds)`: `PUT
  …/photos/order`. `ApiErrorCode`: `photoOrderOutdated`,
  `photoOrderChanged` e `invalidPhotoOrder`.

### 16.2 ViewModels

- `AlbumPhotosViewModel`: las fotos en el orden en que llegan. `add` suma
  las subidas al final (solo si ya está todo cargado; si no, llegan con
  "Cargar más"); `replace` deja la foto editada en su lugar. Con 409
  `photo_order_changed` en "Cargar más", vuelve a la primera página sin
  error.
- `PhotoArrangementViewModel` (nuevo, `photo_arrangement_view_model.dart`):
  el borrador del orden (`draftIds`, null sin cambios) sobre las fotos
  cargadas. `PhotoArrangement.arrange(loaded)` da lo que se ve: lo del
  borrador que sigue cargado y, detrás, lo que no está en él (subidas,
  páginas nuevas). `move(from, to)` (si queda igual que lo guardado, el
  borrador se borra), `discard()` y `save()`:
  - pide todas las páginas de nuevo (si alguien reordena mientras tanto,
    reintenta hasta 3 veces) y manda lo movido y después el resto;
  - bien: aviso "Orden guardado." y `AlbumPhotosViewModel.applyOrder` deja
    lo cargado en el orden nuevo sin volver a pedirlo (así no se ve un
    momento el de antes); si faltan páginas, "Cargar más" recibe 409 y
    vuelve a empezar;
  - 409 `photo_order_outdated` (solo si alguien sube o borra entre la carga
    y el `PUT`, una carrera muy corta): mensaje y el borrador sigue;
  - 403: aviso "Ya no puedes ordenar…", recarga el álbum y las fotos;
  - 404: recarga el álbum (dice "no disponible").

### 16.3 Vistas

- `album_photos_section.dart`: si `album.canArrange` y hay 2 fotos o más,
  el texto de ayuda y `SliverReorderablePhotoGrid` con lo que da
  `arrange`; si no, `SliverPhotoGrid`. Un toque abre la foto en las dos.
- `reorderable_photo_grid.dart`: cada miniatura es `DragTarget` y se
  arrastra con el dedo (mantener) o el mouse (después de moverse un poco;
  los dos gestos en `photo_draggables.dart`); una parada de Tab por foto,
  Enter la abre, Ctrl + ←/→ la mueve, y las acciones del lector "Mover
  antes/después" (en la web Flutter no las pasa al lector: ahí, teclado).
- `arrange_footer.dart`: `ArrangeFooter` ("Guardar orden", "Descartar" y el
  mensaje de error) en `bottomNavigationBar` del álbum, para que los
  avisos salgan encima y no lo tapen. `BottomActions` mide solo lo que
  mide (`MaxWidthBox.heightFactor`), así sirve también ahí.
- `album_view.dart`: `PopScope` y la flecha "Volver" piden confirmar con
  `leave_arrange_sheet.dart` si hay borrador.

### 16.4 Pruebas

- `photo_arrangement_view_model_test`: mover, descartar, `arrange`, guardar
  con varias páginas (sin volver a pedir lo cargado), reintento con
  `photo_order_changed` y su tope, 409, 403, 404, sin conexión.
- `album_arrange_test` (widget): dueño y editor arrastran con el mouse y
  guardan; lector sin arrastre; dedo; toque abre la foto; descartar;
  lector de pantalla; teclado (Ctrl + →, una sola parada de Tab por foto y
  Enter la abre); páginas que faltaban; 409; 403; salir con cambios.
- `integration_test`: `_arrange` mueve con Ctrl + → y guarda (en el
  navegador `pump` no espera el tiempo de mantener apretado).

### 16.5 Riesgos

- Mantener apretado para arrastrar y deslizar para hacer scroll conviven
  en el teléfono: el arrastre solo empieza después de la pausa.
- El borrador vive mientras el álbum está abierto (también al abrir una
  foto encima); "Foto" sigue mostrando el orden guardado.
- Mientras se guarda, "Volver" no hace nada (el botón ya muestra que
  carga). En la web, el Atrás del navegador no pasa por `PopScope`: sale
  sin preguntar y el borrador se pierde.
- Si la lista vuelve a empezar con un borrador puesto (otro guardó un orden
  y "Cargar más" recibe 409), las fotos del borrador que no están en la
  página 1 no se ven hasta "Cargar más". Guardar igual funciona.

### 16.8 Arreglos de "Subir fotos" en la prueba manual (2026-12-20)

Victor encontró dos fallas en "Subir fotos" (A4a y A4d) al probar A4e; se
corrigen en el mismo PR (CLAUDE.md §14):

- **Se podía elegir un SVG.** En web `image_picker` abre el selector con
  `image/*`, y un SVG cuenta como imagen; la API lo rechazaba recién al
  subir ("No es JPEG, PNG ni WebP."). Ahora:
  - en web, `photo_files_web.dart` abre el selector solo con `.jpg`,
    `.jpeg`, `.png` y `.webp` (con `package:web`, que ya es dependencia
    directa); en Android sigue `image_picker`, cuya galería solo muestra
    fotos;
  - como el diálogo igual deja elegir "Todos los archivos", `PhotoPicker`
    mira los primeros bytes (`photo_type.dart`, el mismo chequeo que ya
    usaba `shrinkPhoto`). Lo que no es JPEG, PNG ni WebP no se agrega y
    vuelve en `PhotoPick.rejected`: "«logo.svg» no se agregó: solo se
    aceptan fotos JPEG, PNG o WebP." en "Subir fotos" y en la hoja
    "Portada".
- **La casilla no estaba centrada** en su zona de toque (44 px): el cuadro y
  el texto iban arriba. `AppCheckboxRow` ahora los centra; también cambia
  la casilla de la política en Registro 2.
- *(D103, ya quitado con D104)* El aviso del álbum tapaba "Guardar orden"
  en la pantalla aparte; ahora el pie va en `bottomNavigationBar` y los
  avisos salen encima (§16.3).
- **Ajustes del `reviewer`** al selector de web:
  - `pickPhotoFiles` devuelve los archivos sin leer (`PhotoFile`, con su
    `read`). `PhotoPicker` corta en el límite **antes** de leer
    (`PhotoPick.tooMany` avisa que sobraron) y lee y achica de a uno, así
    que nunca tiene todos los originales en memoria (60 fotos de 20 MB eran
    más de 1 GB).
  - El `<input>` va oculto dentro del documento y se quita al terminar. El
    evento `cancel` existe desde Chrome 113, Firefox 91 y Safari 16.4; en
    navegadores más viejos, cerrar el diálogo sin elegir deja la elección
    esperando, sin trabar la pantalla (no hay estado "eligiendo").
  - Un archivo que no se puede leer (se borró entre elegirlo y leerlo) no
    rompe la elección: queda entre los rechazados.
  - Si todo lo elegido se rechaza, "Usar esta fecha" no cambia; el aviso
    nombra hasta tres archivos ("y N más").


## 17. A4c · Descargar fotos (D105)

Requisitos: HU-33 y HU-34 (requirements A4c). Sin cambios en la API: se
usa `GET /albums/{id}/photos/{photo_id}/file` (HU-18).

### 17.1 Repositorio

- `PhotosRepository.download(albumId, photoId)` → `ApiFile`
  (`bytes` y `contentType`, de la cabecera `content-type`).
- Pide los bytes con el mismo `dio` que `ApiImage` (token y renovación
  iguales). La lectura de bytes y el error JSON dentro de los bytes
  (`_withJsonBody`) salen de `api_image.dart` a una función compartida,
  `getApiBytes(dio, path)`, que usan los dos (DRY).

### 17.2 Guardar el archivo (`photo_saver.dart`)

- `PhotoSaver.save(bytes, fileName, contentType)` con import condicional, como
  `photo_picker`:
  - **Android** (`photo_saver_android.dart`): `gal` 3.0.1,
    `Gal.putImageBytes(bytes, album: 'Memories', name: …)`. `gal` pone la
    extensión según el formato real, así que el nombre va sin ella; sin
    archivo temporal ni `dart:io`. Si el sistema niega el permiso (Android 10
    o anterior) o no hay espacio, lanza `PhotoSaveError` con
    `PhotoSaveProblem.denied` o `noSpace`.
  - **Web** (`photo_saver_web.dart`): `Blob` con el tipo de la foto, URL de
    objeto y un `<a download="…">` que se toca y se quita; la URL se libera
    a los 30 s (liberarla enseguida puede cortar la descarga). Sin dependencias nuevas (`package:web`).
- `photoSaverProvider` para cambiarlo por un doble en las pruebas.
- El manifiesto de Android suma `WRITE_EXTERNAL_STORAGE` con
  `maxSdkVersion="29"` (hasta Android 10) y
  `requestLegacyExternalStorage="true"` (álbum en Android 10), como pide la
  documentación de `gal` 3.0.1.

### 17.3 Nombre del archivo (`photo_download_name.dart`)

- `photoDownloadName(photo, contentType)`: `memories-` + fecha según su
  nivel (`2026-03-12`, `2026-03` o `2026`) + `-` + los 8 primeros
  caracteres del id sin guiones + extensión (`jpg`, `png` o `webp`; si el
  tipo no se reconoce, `jpg`). Función pura, con pruebas.

### 17.4 ViewModel

- **`DownloadPhotoViewModel`** (`download_photo_view_model.dart`,
  autoDispose, por `(albumId, photoId)`), estado `bool` (`true` mientras baja).
- `download(photo)`: lee el repositorio, el saver y los avisos antes del
  `await`; baja, arma el nombre y guarda.
  - Bien: aviso en "Foto" (`AlbumNoticePlace.photo`): "Foto guardada en tu
    teléfono." en Android y "Foto descargada." en web.
  - 404: `photoGoneNotice` y `albumPhotosProvider(...).reload()`, como al
    editar.
  - Sin red: "No se pudo descargar la foto. Revisa tu conexión e inténtalo
    de nuevo."
  - `PhotoSaveProblem.denied`: "Para guardar fotos, Memories necesita
    permiso. Puedes darlo en Ajustes."
  - `PhotoSaveProblem.noSpace`: "No hay espacio en el teléfono para guardar
    la foto."
  - Otro error: `AuthMessages.general`.
  - Los errores (salvo el 404) se devuelven como mensaje para el aviso de
    la vista, igual que la portada.

### 17.5 Vista

- `PhotoDetails`: "Descargar" (`SecondaryButton`, ícono
  `Icons.download_outlined`, `isLoading` mientras baja) en la primera fila,
  a todo el ancho y para todos los roles. Debajo, `_ButtonRows` con
  "Editar", "Borrar" y la portada, como hoy.
- El aviso de resultado usa `AppToast` (se anuncia solo al lector).

### 17.6 Pruebas

- Repositorio: bytes y tipo; 404 con el código de la API.
- `photoDownloadName`: los tres niveles de fecha y los tres tipos.
- ViewModel con dobles del repositorio y del saver: bien (Android y web),
  404 recarga, red, permiso negado, no se puede tocar dos veces.
- Widget: "Descargar" para dueño, editor y lector; al tocarlo, el aviso.
- `integration_test` (Chrome): abrir una foto, "Descargar" y esperar
  "Foto descargada.".

### 17.7 Riesgos

- El emulador no arranca todavía: la parte de Android se prueba solo con
  dobles hasta que se pueda probar en un teléfono.
- En web, el archivo pasa por la memoria del navegador (hasta 5 MB): no es
  un problema con una foto a la vez.

## 18. A5 · Textos del álbum (RF-10)

Requisitos: HU-40 a HU-45 (requirements A5). API: A5 del backend (PR #53).
P1 a P7 aprobadas el 2026-12-27 (D107).

### 18.1 Medido en el mockup

- **V4TextoGuardado:**
  - "Subir fotos" y "Escribir" (ícono de tres líneas), `btn2` lado a lado con 8 px entre ellos. El mockup los hace de 48 px; aquí se usa `SecondaryButton` con su alto de siempre, para que sean iguales a los de "Foto".
  - Leyenda junto al título: ícono de 13 px + "texto", ícono + "lugar", 12 px w700 `textSecondary`, 10 px entre las dos.
  - Ícono en la miniatura: círculo de 24 px `surface` con el ícono de 14 px `primary`, abajo a la izquierda a 6 px (el del lugar, abajo a la derecha).
  - Tarjeta del texto suelto: `surface` (radio 16; sin sombra, como la tarjeta del lector), padding 12/14, ícono de 18 px `primary` a la izquierda con 10 px de espacio; texto en `quoteStyle(15)`, entre comillas “…”; debajo, 3 px, el autor en 12 px w700 `textSecondary`. Si se puede tocar, a la derecha un ícono `more_horiz` de 20 px `textSecondary` (solo señal: el botón sigue siendo toda la tarjeta).
  - **Ajustado en la prueba manual de M1 (2026-12-29):** el mockup usaba Fraunces itálica para los textos, pero desentonaba con el resto. `quoteStyle` pasa a Nunito Sans 400, interlineado 1,5, `textPrimary`, en el campo, la tarjeta, "Foto", la descripción del álbum y los pasos de "Generar recuerdo". Y sin el ícono no se notaba que la tarjeta abre "Corregir texto" y "Borrar texto".
  - Aviso oscuro "Texto guardado en el álbum" con el visto en dorado (`AppToast`).
- **V4Descripcion:** X "Cerrar" a la izquierda y "Escribir" en la barra; h1 "Un texto para el álbum"; subtítulo "Cuenta algo que las fotos no muestran. Después podrás usarlo al generar un recuerdo."; etiqueta TEXTO; campo en `quoteStyle(16)`, alto mínimo 260; contador "112 / 2000" a la derecha; pie con "Guardar en el álbum".
- **V4Foto:** el texto debajo de la fecha, `quoteStyle(17)`, entre comillas, con borde izquierdo de 3 px dorado (`#E2A93B`; hoy existe solo como `AppColors.toastIcon`, se agrega `AppColors.accent` con ese valor y el aviso lo usa) y 14 px de padding a la izquierda.

### 18.2 Datos (`lib/repositories/`)

- `description.dart`:
  - `Description {id, photoId?, text, writtenBy: AlbumOwner?, createdAt, updatedAt, canChange, canDelete}`. `writtenBy` null = cuenta eliminada. Se reusa `AlbumOwner` (nombre, apellido, @usuario), como `Photo.uploadedBy`.
  - `DescriptionPage {items, nextCursor}`.
- `Photo` suma `description: Description?`; `Album` suma `standaloneTextCount` (de `standalone_description_count`) y `withTextCount(int)`.
- `descriptions_repository.dart` (`DescriptionsRepository`, con el cliente generado):
  - `list(albumId, {cursor})` → `DescriptionPage`
  - `write(albumId, text)` → `Description` (POST)
  - `change(albumId, id, text)` → `Description` (PATCH, solo textos sueltos)
  - `setOnPhoto(albumId, photoId, text)` → `Description` (PUT: escribir, corregir o reemplazar el de una foto)
  - `delete(albumId, id)` (DELETE, sueltos y de foto)
  - Los errores salen como `ApiError`, como en los demás repositorios.

### 18.3 Largo (`view_models/albums/text_length.dart`, P7)

- `textLength(String)`: `text.trim().runes.length`, igual que la API (`len(text.strip())` en `entities/description.py`).
- `TextLengthFormatter(2000)`: un `TextInputFormatter` que no deja pasar de 2000 contado así (en vez del `maxLength` de Flutter, que cuenta grafemas). Si lo pegado no cabe, entra solo lo que cabe (como `LengthLimitingTextInputFormatter`), respetando lo de antes y después del cursor; el contador muestra que se llegó al tope.
- Funciones puras, con pruebas (emoji compuesto, espacios en los bordes, pegar de más, pegar en medio y sobre una selección).

### 18.4 ViewModels (`lib/view_models/albums/`)

- **`AlbumTextsViewModel`** (`album_texts_view_model.dart`, por `albumId`): la lista de textos sueltos con `reload`, `loadMore` (mismo patrón que `AlbumPhotosViewModel`) y `added(d)`, `replaced(d)`, `removed(id)` para que la lista cambie al momento, sin volver a pedirla.
- **`WriteTextViewModel`** (`write_text_view_model.dart`, autoDispose, por `WriteTextTarget`):
  - `WriteTextTarget` (`write_text_target.dart`): `NewStandaloneText(albumId)`, `EditStandaloneText(albumId, text)` o `TextOnPhoto(albumId, photo)`.
  - Estado: `FormStatus` + el texto escrito; `canSave` (largo de 1 a 2000 y, al corregir, distinto del original); `isDirty` para la pregunta al salir.
  - `save()`: según el objetivo, POST, PATCH o PUT. Bien: avisa al ViewModel de la lista (`added`/`replaced`) o cambia la foto en `albumPhotosProvider` (`replace`), ajusta el conteo del álbum (`changeTextCount`; la lista solo se toca si ya está abierta, `ref.exists`) y deja el aviso (`AlbumNoticePlace.album` o `photo`).
  - Errores (HU-45): 422 al campo; 403 aviso y `albumProvider.reload()`; 404 del texto aviso y recarga de la lista y del álbum (el conteo); 404 de la foto `photoGoneNotice` y recarga; otros, `AuthMessages.general`.
- **`DeleteTextViewModel`** (`delete_text_view_model.dart`): `delete(albumId, description)` → quita el texto de la lista o de la foto, baja el conteo si era suelto y avisa "Texto borrado". El 404 se trata como borrado (ya no está) y recarga.
- Reglas de botones (`photo_rules.dart`): `canWritePhotoText(album, photo, me)` = `canChangePhoto` (RN-91 usa a las mismas personas que RN-83) para cuando la foto aún no tiene texto. Con texto, mandan `canChange` y `canDelete` de la API.

### 18.5 Pantallas y widgets (`lib/views/albums/`)

- `album_view.dart`: el `action` de `AlbumHeader` pasa a ser `AlbumActions` (nuevo, `album_actions.dart`): "Subir fotos" y "Escribir" en una fila, de igual ancho. El lector no ve ninguno, como hoy.
- `album_texts_section.dart` (nuevo): título "TEXTOS SUELTOS · N" (`labelMedium`, como "FOTOS"), las tarjetas y `LoadMore`. No se ve si N es 0. Va antes de `AlbumPhotosSection` (P1). Desde D111 (M1c de memories) es la pestaña Textos, con "Todavía no hay textos sueltos." si N es 0.
- `text_card.dart` (nuevo): la tarjeta de 18.1. Hasta 6 líneas y "Ver todo" / "Ver menos" (P6). Si `canChange` o `canDelete`, toda la tarjeta es un botón (con el ícono `more_horiz`) que abre `text_options_sheet.dart` (P5, con `AppSheet` y `OptionRow`, como la hoja de un miembro).
- `delete_text_sheet.dart` (nuevo): "¿Borrar este texto?", como `delete_photo_sheet.dart`.
- `photo_text_quote.dart` (nuevo): el texto de la foto con el borde dorado y el autor ("Escrito por ti", "Escrito por Ana Ríos", "Escrito por una cuenta eliminada").
- `photo_details.dart`: debajo de la fecha y el autor de la foto, `PhotoTextQuote` si hay texto. Debajo de "Descargar", en su propia fila (`photo_text_actions.dart`): "Escribir un texto" (sin texto y `canWritePhotoText`), o "Corregir texto"/"Reemplazar texto" (`canChange`) y "Borrar texto" (`canDelete`). Después, como hoy, "Editar" y "Borrar" juntos y la portada.
- `photo_grid.dart`: `PhotoBadge` (antes `_PlaceBadge`) para los dos íconos, el de texto abajo a la izquierda; `photoTileSpokenLabel` suma ", con texto" al lector, también en la cuadrícula que se arrastra.
- `album_photos_section.dart`: la leyenda a la derecha de "FOTOS" (P3), con "texto" y "lugar" solo si alguna foto cargada lo tiene.
- `album_texts_section.dart` no pide la lista si el conteo es 0.
- Compartidos nuevos: `quoteStyle` y `quoted` (`theme/app_text_styles.dart`), `AppColors.accent`, `shortDate` (`album_dates_text.dart`), `textAuthor` (`text_author.dart`); `AppTextField` suma `inputFormatters`, `style`, `counterText` y `counterSemantics` (el contador se lee "Texto, 112 de 2000 caracteres").
- `write_text_view.dart` (nuevo, V4Descripcion): `AuthFormScaffold` con la X, el título y el subtítulo según el objetivo (P4), la miniatura de la foto si es para una foto, `AppTextField` multilínea (`quoteStyle(16)`, `minLines` para los 260 px, `showCounter`) y `BottomActions` con el botón. Al salir con cambios, `leave_text_sheet.dart` (como `leave_upload_sheet.dart`).
- Rutas (`app_router.dart`):
  - `/albums/:id/texts/new` (texto suelto)
  - `/albums/:id/texts/:textId/edit` (corregir): toma el texto de `AlbumTextsViewModel`; si no está (se recargó la página en la web), vuelve al álbum.
  - `/albums/:id/photos/:photoId/text` (texto de la foto): toma la foto de `albumPhotosProvider`; si no está, vuelve a la foto.

### 18.6 Textos de la interfaz (`design:ux-copy`)

| Dónde | Texto |
|---|---|
| Botón en el álbum | Escribir |
| Título, suelto / foto / corregir | Un texto para el álbum / Un texto para esta foto / Corregir el texto |
| Subtítulo | Cuenta algo que las fotos no muestran. Después podrás usarlo al generar un recuerdo. |
| Botón del pie | Guardar en el álbum / Guardar en la foto / Guardar cambios |
| Avisos (con punto, como los de las fotos) | Texto guardado en el álbum. · Texto guardado en la foto. · Texto corregido. · Texto borrado. |
| Salir sin guardar | ¿Dejar el texto sin guardar? · Lo que escribiste no se guarda. (`SheetPoints`) · Seguir escribiendo · Salir sin guardar |
| Borrar | ¿Borrar este texto? · Se borra para todos los miembros del álbum. · Los recuerdos que ya lo usan no cambian. · No se puede deshacer. · Borrar texto |
| Errores | Escribe un texto de hasta 2000 caracteres. · Ya no puedes escribir en este álbum. · Ese texto ya no está en el álbum. · No pudimos cargar los textos. |

### 18.7 Pruebas (`engineering:testing-strategy`)

- Repositorio: mapear `Description` (con y sin autor), `Photo.description`, `standaloneTextCount`; los cinco métodos con su ruta y cuerpo; 404 y 403 como `ApiError`.
- `textLength` y `TextLengthFormatter`.
- `AlbumTextsViewModel`: primera página, cargar más, error, `added`/`replaced`/`removed`.
- `WriteTextViewModel`: los tres objetivos llaman al método correcto; `canSave`; cada error de HU-45; el conteo y la foto cambian al guardar.
- `DeleteTextViewModel`: suelto y de foto; 404.
- Widgets, por rol (dueño, editor, lector; RNF-02 en la app solo oculta): "Escribir" no se ve para el lector; tarjeta tocable o no según `canChange`/`canDelete`; botones de "Foto" según quién subió la foto y quién escribió el texto; "Reemplazar texto" para el dueño; ícono en la miniatura; "Ver todo".
- `integration_test` (Chrome): escribir un texto suelto, verlo en el álbum, corregirlo, borrarlo; escribir el texto de una foto y verlo en "Foto".

### 18.8 Riesgos

- **Dos personas escriben a la vez el texto de una foto:** gana el último `PUT` (la API lo bloquea por álbum, sin error). La app muestra lo que devuelve la API.
- **El texto de la foto viaja con cada foto** (hasta 60 KB por página, riesgo aceptado en el backend §15.4).
- **Corregir después de recargar la página en la web:** el texto puede no estar en la primera página cargada; se vuelve al álbum en vez de pedir un texto suelto por id (no hay ese endpoint).
- **Atrás del navegador en la web:** no pasa por `PopScope`, así que no pregunta "¿Dejar el texto sin guardar?" (igual que en los demás formularios).
- El título de la pantalla sale de lo que había al abrirla (`state.original`), no de la foto: al guardar no cambia mientras se cierra.
- Android sigue sin probarse en el emulador; se prueba con dobles y en Chrome.

## 19. A5b · Ordenar los textos sueltos (HU-48, RN-94, D109)

**API.** `PUT /api/v1/albums/{id}/descriptions/order` con
`{"description_ids": [...]}` (`DescriptionsRepository.arrange`); errores
`text_order_outdated`, `text_order_changed` e `invalid_text_order` en
`ApiErrorCode`. La lista ya llega por posición: sin ordenar, del primero al
último que se escribió.

**ViewModels.**
- `AlbumTextsViewModel`: `added` pone el texto al final (si faltan páginas
  no lo agrega: llegará con "Cargar más"); `applyOrder(ids)`; 409
  `text_order_changed` en "Cargar más" vuelve a empezar sin error.
- `TextArrangementViewModel` (familia por álbum, autoDispose), igual que
  `PhotoArrangementViewModel` (§16): borrador `draftIds`, `move`,
  `discard` y `save({announce})`, que pide todas las páginas y manda la
  lista entera; 409 `text_order_outdated` deja el borrador con "Los textos
  del álbum cambiaron mientras ordenabas. Vuelve a intentarlo."; 403 avisa
  "Ya no puedes ordenar los textos de este álbum." y recarga; 404 recarga el
  álbum. `PhotoArrangementViewModel.save` también recibe `announce` y
  devuelve si guardó.

**Vista.**
- `AlbumTextsSection`: con `canArrange` y 2 textos o más, la ayuda
  "Arrastra un texto para cambiarlo de lugar (en el teléfono, mantenlo
  apretado primero)." (13 px, como la de las fotos) y un
  `SliverReorderableList`: como las fotos (`photo_draggables.dart`), con el
  dedo la tarjeta se mantiene apretada antes de arrastrar y con el mouse se
  arrastra al momento desde cualquier parte (un clic sin mover abre las
  opciones); la agarradera de 44 px a la derecha es la señal (cursor de
  mano en PC). Cambio de la prueba manual del 2026-12-29; Ctrl +
  ↑/↓ con la tarjeta enfocada; el lector de pantalla recibe las acciones de
  mover de la lista ("Mover hacia arriba/abajo", en español en la app). Un
  toque sigue abriendo las opciones. El lector y con un solo texto: la
  lista de siempre, sin agarradera.
- `ArrangeFooter` (Pt6): desde M1c (`specs/memories/design.md`, 2026-12-30)
  el álbum se divide en "Fotos · Textos" y los recuerdos tienen su página;
  el pie es uno para las dos pestañas y cambiar de pestaña no pregunta. Se
  ve si cambiaron las fotos o los textos;
  "Guardar orden" guarda las fotos (sin aviso si faltan los textos) y
  después los textos; un solo "Orden guardado." al final; muestra el error
  de la parte que falló. "Descartar" vuelve las dos. Salir del álbum con
  cambios pide confirmar ("Las fotos y los textos quedan en el orden de
  antes.").

**Pruebas.** Repositorio (PUT y errores); `AlbumTextsViewModel` (al final,
`applyOrder`, 409 en "Cargar más"); `TextArrangementViewModel` (mover,
descartar, guardar con páginas, 409, 403, sin red, sin cambios); widgets por
rol, teclado, lector de pantalla, 409, pie compartido y salir con cambios.

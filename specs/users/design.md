# Users en la app — diseño

Cómo se construye lo de `requirements.md`. Fase: UX/UI y Arquitectura. MVVM con
Riverpod (D13, D57) y la estructura del CLAUDE.md §5. Usa el tema de
`specs/auth/design.md` §3.

## 1. Pasos

| Paso | Rama | Qué entrega | Se prueba |
|---|---|---|---|
| U1 | `feat/profile-name` | Cliente regenerado, repositorio, nombre en Inicio y tarjeta de Perfil | Tests del repositorio, del ViewModel y widget tests; contra el backend local en Chrome y el emulador |
| U2 | `feat/profile-edit` | Cliente regenerado, "Editar perfil" y su fila en Perfil | Tests de repositorios, ViewModel y widget tests; contra el backend local en Chrome y el emulador |

Sin dependencias nuevas.

## 2. Datos

- **Repositorio** `lib/repositories/users_repository.dart`: `UsersRepository`
  con `Future<Profile> myProfile()`, que llama a `GET /api/v1/users/me` con el
  `UsersApi` generado. El token lo pone `SessionInterceptor`, que ya renueva
  solo y avisa si la sesión terminó (design de auth §5). Los errores pasan por
  `ApiError`, como en `AuthRepository`.
- **`Profile`** (en el mismo archivo, como `Registration` en auth): `firstName`,
  `paternalSurname`, `maternalSurname`, `username`, `email`. Las vistas y los
  ViewModels nunca ven `ProfileResponse` (CLAUDE.md §7).
  - `displayName`: nombre y apellido paterno ("Victor Vergara"), como el
    mockup.
  - `initials`: primera letra del nombre y del apellido paterno, en mayúsculas
    ("VV").

## 3. ViewModel

`lib/view_models/users/my_profile_view_model.dart`:

- `myProfileProvider`: `AsyncNotifierProvider<MyProfileViewModel, Profile?>`,
  compartido por Inicio y Perfil (una sola petición para las dos pantallas).
- **Mira `sessionProvider`**: si no hay sesión, vale `null` sin pedir nada; al
  pasar a "con sesión", pide el perfil de nuevo. Así, al cerrar sesión y
  entrar con otra cuenta, nunca quedan los datos de la anterior (RNF-02).
- Sin reintentos automáticos (`retry: null`, como en auth): el reintento es el
  botón de Perfil, que llama a `reload()` (`ref.invalidateSelf()`).
- No usa `autoDispose`: al ir de Inicio a Perfil no se vuelve a pedir.

## 4. Pantallas (mockup "Recuerdos 4.0 Movil")

**Inicio** (`lib/views/home_view.dart`): el saludo pasa a
`"$saludo, $nombre"` con el `firstName`. Mientras carga o si falla, solo
`"$saludo"`. Misma letra que hoy (14 px, 700, `textSecondary`).

**Perfil** (`lib/views/auth/profile_view.dart`, sin moverla: también tiene
"Cerrar sesión", que es de auth): entre el título y la tarjeta de "Cerrar
sesión" va la tarjeta nueva `ProfileHeader`
(`lib/views/users/profile_header.dart`):

| Elemento | Mockup |
|---|---|
| Tarjeta | `surface`, radio 16, sombra suave, padding 14, separación 14 |
| Avatar | círculo de 60 px, fondo `#A0785A` (segundo color de las fotos), iniciales en Nunito Sans 800, 20 px, `onPrimary` |
| Nombre | Fraunces 700, 19 px, `textPrimary` |
| Usuario y correo | `@usuario · correo`, Nunito Sans 700, 13 px, `textSecondary` |

- Textos largos: el nombre se corta con "…" en una línea; usuario y correo
  pueden ocupar dos líneas y luego se cortan con "…".
- **Cargando:** la misma tarjeta con el avatar y dos barras en `iconTile`, sin
  animación, y semántica "Cargando tus datos".
- **Error:** la tarjeta con "No pudimos cargar tus datos." y un botón de texto
  "Reintentar" (mínimo 44 px de alto).
- **Accesibilidad:** el avatar se excluye de la semántica; la tarjeta se lee
  como un solo bloque: "Victor Vergara, @victor.vergara, victor@correo.com".

## 5. Errores

| Caso | Qué pasa |
|---|---|
| 401 (sesión vencida o cerrada) | El interceptor intenta renovar; si no puede, vuelve a Iniciar sesión (sin mensaje) |
| Sin conexión o 5xx | Inicio: saludo sin nombre. Perfil: "No pudimos cargar tus datos." + "Reintentar" |

## 6. Pruebas (con `engineering:testing-strategy`)

- Repositorio con un doble de dio: traduce `ProfileResponse` a `Profile`
  (también `maternal_surname` nulo) y un error de red a `ApiError`.
- `Profile`: `displayName` e `initials`, incluidos nombres con tilde
  ("Ángela" → "Á").
- ViewModel con un repositorio falso: sin sesión no pide nada; **cerrar
  sesión y entrar con otra cuenta muestra la cuenta nueva** (RNF-02);
  `reload()` vuelve a pedir (también después de editar, HU-02).
- Widget tests: Inicio con nombre, cargando y con error; Perfil con la tarjeta,
  cargando, error y "Reintentar"; la semántica de la tarjeta.
- Manual: en Chrome y en el emulador con tus dos cuentas de prueba.

## 7. Riesgos

- **Datos de la cuenta anterior** al cambiar de cuenta: lo evita mirar
  `sessionProvider` (§3) y tiene su test.
- **Nombres largos** en la tarjeta: se cortan con "…" (§4).
- **Una petición más al entrar**: una sola por sesión, compartida por Inicio y
  Perfil.

## 8. U2 · Editar perfil (D83)

**Datos.**

- Cliente regenerado cuando el backend de U2 (PR #28) esté en `main`.
- `UsersRepository.updateMyProfile({firstName, paternalSurname,
  maternalSurname})` → `Profile` (`PATCH /users/me`). Manda solo lo que
  cambió; para quitar el apellido materno manda `null`.
  - El cliente generado (`dart-dio`) omite los campos `null` al serializar,
    así que no puede mandar ese `null`. El repositorio arma el cuerpo con el
    serializador generado de `UpdateProfileRequest`, agrega
    `"maternal_surname": null` cuando hay que quitarlo y lo envía con el mismo
    `dio` del cliente (mismo interceptor de sesión). La respuesta se lee con
    el serializador generado de `ProfileResponse`. El cliente sigue sin
    editarse a mano.
- `AuthRepository.changeUsername(username)` (`PATCH /auth/username`): el
  usuario es credencial y su endpoint es de auth (D81).

**ViewModel** `lib/view_models/users/edit_profile_view_model.dart`
(`autoDispose`):

- Arranca con el `Profile` de `myProfileProvider`.
- `save(...)`:
  1. Valida igual que el registro (`AuthValidators`).
  2. Si nada cambió, devuelve "listo" sin llamar.
  3. Si cambió, primero el usuario (lo que más puede fallar: 409), después los
     nombres.
  4. Al terminar, `myProfileProvider` se recarga y deja el aviso "Perfil
     actualizado" (`profileNoticeProvider`, igual que `loginNotice`).
- **Si el usuario se guarda y los nombres fallan:** recarga el perfil, muestra
  el error y sigue en la pantalla con lo que falta.
- **Errores:**
  - `username_taken` → en el campo: "Ese nombre de usuario ya está en uso.".
  - 422 → en el campo que diga la API.
  - 429 y sin conexión → mensaje general, como en auth.

**Pantalla** `lib/views/users/edit_profile_view.dart`, ruta
`/profile/edit` (hija de Perfil):

- Usa `AuthFormScaffold`, como "Cambiar contraseña". Barra superior "Editar
  perfil".
- Campos: "Nombre", "Apellido paterno", "Apellido materno · opcional" y
  "Nombre de usuario" con la ayuda "Puedes cambiarlo; debe ser único.".
- "Correo": se muestra sin poder editarse, con la ayuda "El correo no se
  puede cambiar por ahora.".
- Pie: botón "Guardar cambios". Mientras guarda, campos, atrás y botón
  quedan desactivados.

**Perfil:**

- La fila "Editar perfil" (ícono de lápiz) va primera en la tarjeta de
  "Cambiar contraseña".
- Al volver de guardar, el aviso inferior "Perfil actualizado"
  (`AppToast`).

**Pruebas:**

- Repositorios con un dio falso: solo manda lo que cambió y `null` en el
  materno.
- ViewModel:
  - sin cambios no llama;
  - el orden usuario → nombres;
  - 409 en el campo;
  - falla a medias;
  - recarga `myProfileProvider`;
  - **cambiar de cuenta muestra los datos de la nueva** (RNF-02).
- Widget tests: la fila de Perfil, el formulario lleno, los errores en los
  campos, el correo sin editar, el aviso al volver y nada de fecha de
  nacimiento.
- Manual en Chrome y en el emulador. El recorrido de `integration_test` suma
  "editar perfil" después del login.

## 9. U3 · Desactivar mi cuenta (RF-25, RN-68, D87)

Medido del mockup ("Perfil" y "Desactivar cuenta", Recuerdos 4.0 Movil) el 2026-12-07, para no volver a abrirlo.

**Datos.**

- Cliente regenerado con `POST /api/v1/auth/account/deactivate` (backend PR #32).
- `AuthRepository.deactivateAccount(currentPassword)`: llama al endpoint y borra los tokens locales, como el logout (en web la API borra la cookie).
- `SessionNotifier.deactivateAccount(currentPassword)`: llama al repositorio y pasa a "sin sesión"; el router lleva a Iniciar sesión.

**ViewModel** `lib/view_models/users/deactivate_account_view_model.dart` (`autoDispose`, `FormStatus<DeactivateAccountField>`, `callApi`, `SetIfMounted`):

- Vacía → "Escribe tu contraseña actual." en el campo, sin llamar a la API.
- `current_password_incorrect` → "La contraseña actual no es correcta." en el campo.
- 429 y sin conexión → mensaje general (`AuthMessages.general`).
- Bien → deja en `loginNotice` "Tu cuenta está desactivada. Para volver, inicia sesión." y la sesión se cierra.

**Perfil:**

- La cabecera usa estilos del tema: el nombre con `titleMedium` (19 px, 700) y "@usuario · correo" con `bodySmall` (13 px, 700, `textSecondary`), un estilo nuevo para la línea secundaria de las tarjetas. Antes tenían los tamaños escritos a mano.
- La segunda tarjeta queda como en el mockup: "Cerrar sesión" y "Desactivar cuenta" (ícono de luna, subtítulo "Vuelve cuando quieras"). "Eliminar cuenta" llega con U4.
- `_ProfileRow` suma un `subtitle` opcional: 12 px, peso 700, color `textSecondary`. El título de todas las filas sigue igual (15 px, 800).

**Hoja "¿Desactivar tu cuenta?"** `lib/views/users/deactivate_account_sheet.dart`:

- Título en Fraunces con `titleLarge`, el mismo de la hoja de la fecha ("¿Cuándo naciste?"): las dos hojas iguales.
- Tres puntos con `bodyMedium` (15 px, interlineado 1.45, separados 6 px):
  - "No podrás usar la app hasta que vuelvas a iniciar sesión.";
  - "Tus fotos, textos y recuerdos **siguen visibles** para los miembros de tus álbumes.";
  - "Para reactivarla, solo inicia sesión.".
- Campo "Contraseña actual" (`AppPasswordField`). Este campo no está en el mockup: lo agrega D87.
- Botón principal "Desactivar cuenta" con el ícono de luna y botón con borde "Cancelar". Los dos con la misma letra, el mismo alto y en minúsculas como el resto de la app.
- Mientras desactiva: el campo, "Cancelar", atrás y tocar fuera no hacen nada (ver Coherencia).

**Coherencia (pedido de Victor, 2026-12-07):**

- **Hojas inferiores:** una sola forma, `showAppSheet` en `widgets/app_sheet.dart`, con la medida del mockup: fondo `background` (#F4ECDF) y esquinas de 26 px en el tema; la barrita de 42 × 5 px en `#CBBBA4` (`AppColors.sheetHandle`) la dibuja `showAppSheet` (`SheetHandle`), con relleno 12/20/26 y 14 px hasta el contenido. La dibuja la app y no Flutter porque Flutter la esconde en las hojas que no se arrastran, y así las hojas no saldrían iguales. La hoja de la fecha de nacimiento pasa a usarla: antes tenía fondo `surface` y esquinas de 28 px, distinta del mockup.
- La hoja de desactivar no se cierra arrastrándola nunca (`canDragToClose: false`); mientras desactiva, `PopScope` bloquea atrás y tocar fuera, y "Cancelar" queda desactivado.
- **Campos que no se editan:** el correo de Editar perfil usaba el campo desactivado de Flutter, con borde cuadrado y una línea abajo, distinto de los demás. Ahora `AppTextField(readOnly: true)` tiene el mismo borde redondo, fondo `background`, texto `textSecondary` y un candado, y no recibe el foco. El tema define `disabledBorder` igual al normal, para que un campo desactivado mientras se envía no cambie de forma (pedido de Victor, 2026-12-07).
- **Botones con ícono:** `PrimaryButton` y `SecondaryButton` suman un `icon` opcional (18 px, separado 8 px del texto), así no se arma un botón a mano.

**Pruebas:**

- Repositorio: llama al endpoint y borra los tokens; con contraseña incorrecta no los borra.
- ViewModel: vacía, incorrecta, 429, sin conexión, bien (aviso y sin sesión) y doble toque.
- Widget tests:
  - la fila con su subtítulo;
  - la hoja con sus textos y botones;
  - el error en el campo;
  - al desactivar, ir a Iniciar sesión con el aviso;
  - mientras desactiva, "Cancelar" y atrás quietos.
- `integration_test`: desactivar, ver el aviso y volver a entrar con la misma cuenta, en Chrome y en el emulador.

## 10. U4 · Eliminar mi cuenta (RF-26, RN-14, RN-15, D88) y dos ajustes

**Datos.**

- Cliente regenerado con `POST /api/v1/auth/account/delete` (backend PR #35). El cuerpo de desactivar y eliminar ahora se llama `CurrentPasswordRequest` (antes `DeactivateAccountRequest`).
- `AuthRepository.deleteAccount(currentPassword)` y `SessionNotifier.deleteAccount`, iguales a los de desactivar.

**ViewModel** `delete_account_view_model.dart`. Desactivar y eliminar comparten la lógica en `CloseAccountViewModel` (`close_account_view_model.dart`). Cada uno solo dice su aviso y a qué llamada de la sesión va.

**Hoja compartida:** desactivar y eliminar tienen la misma forma (título, puntos, "Contraseña actual", botón principal y "Cancelar"). Esa forma vive en un solo widget, `CloseAccountSheet` (`views/users/close_account_sheet.dart`). Cada hoja le pasa sus textos, su ícono y si el botón es de peligro.

**Perfil:** la fila "Eliminar cuenta" va en rojo (`AppColors.danger`), con el ícono de tacho y el subtítulo "Tienes 30 días para arrepentirte", que sigue en `textSecondary`, como en el mockup. `_ProfileRow` suma `isDanger`.

**Hoja "¿Eliminar tu cuenta?":**

- Puntos:
  - "Tienes **30 días** para arrepentirte: si inicias sesión antes, se cancela.";
  - "Después se borran tu cuenta y los álbumes de los que eres dueño, con todo su contenido.";
  - "Lo que creaste en álbumes de otras personas se queda, como \"usuario eliminado\".".
- Botón "Eliminar cuenta" con el ícono de tacho y fondo `danger`. `PrimaryButton` suma `isDanger`, como el `.danger` del mockup.
- Aviso al terminar: "Tu cuenta se eliminará en 30 días. Para cancelarlo, inicia sesión antes.".

**Reenviar la verificación (HU-05):**

- En Iniciar sesión, debajo de "¿Olvidaste tu contraseña?", el enlace "¿No te llegó el correo de verificación?", con el mismo estilo de `TextButton`.
- Lleva a `/check-email` sin correo.
- Sin correo, el texto de "Revisa tu correo" dice: "Si el enlace de verificación venció o no te llegó, escribe tu correo y te enviamos otro. Vence en 24 horas.".

**Política más ancha (HU-06):** el contenido y la barra de `/privacy` usan `AppLayout.wideWidth` (720 px). En el teléfono no cambia nada, porque es más angosto.

**Pruebas:**

- Repositorio y notifier de eliminar.
- ViewModel: vacía, incorrecta, bien (aviso y sin sesión), doble toque.
- Widget tests:
  - la fila en rojo con su subtítulo;
  - la hoja con sus textos y el botón de peligro;
  - el aviso en el login;
  - atrás quieto mientras elimina;
  - el enlace del login lleva a "Revisa tu correo" con el campo;
  - la política más ancha en PC.
- `integration_test`: al final, eliminar la cuenta, ver el aviso y entrar otra vez, lo que cancela la eliminación.

## 11. U5 · Administración del superusuario (RF-15, RN-02, RN-16, RN-17, D91)

El mockup solo trae la fila "Administración" de Perfil. La pantalla de cuentas
y su hoja se arman con las piezas que ya existen (tarjetas, `AppTextField`,
`showAppSheet`, `PrimaryButton.isDanger`, `RetryMessage`, `showAppToast`), para
que se vea igual que el resto.

**Datos.**

- Cliente regenerado con `/api/v1/admin/accounts` e `is_superuser` en
  `ProfileResponse` (backend PR #38).
- `Profile` suma `isSuperuser`.
- `AdminRepository` (`lib/repositories/admin_repository.dart`):
  - `Future<AccountPage> listAccounts({String? search, AccountState? state, bool? superuser, String? cursor})`, de a 20 (los filtros, backend PR #39);
  - `Future<void> suspend(String id)` y `Future<void> liftSuspension(String id)`.
  - `Account` (id, nombre para mostrar, usuario, correo, `AccountState`,
    `isSuperuser`) y `AccountPage` (items, `nextCursor`) viven en el mismo
    archivo; las vistas nunca ven los tipos generados.

**ViewModels** (`lib/view_models/users/`):

- `accounts_view_model.dart`: `AsyncNotifier` con la lista, la búsqueda y la
  página siguiente.
  - `search(text)`: espera 400 ms sin cambios y pide desde el principio. Se
    descarta la respuesta de una búsqueda vieja.
  - `loadMore()`: pide con `nextCursor` y agrega; ignora un segundo toque.
  - `reload()`: vuelve a pedir con la misma búsqueda.
  - `filter(AccountsFilter)`: guarda el filtro en `accountsFilterProvider` y
    pide desde el principio, sin esperar. `AccountsFilter` es un enum con su
    texto y lo que manda a la API (`state` o `superuser`).
  - `autoDispose`: al salir de la pantalla se olvida; mira `sessionProvider`
    como `myProfileProvider`, para no mostrar datos de otra sesión.
- `account_action_view_model.dart`: la hoja (suspender o levantar), con el
  mismo `FormStatus` de desactivar. Al terminar avisa con el texto del toast y
  llama a `reload()` de la lista.

**Perfil:** la fila "Administración" va en la primera tarjeta, después de
"Cambiar contraseña": ícono de escudo (`Icons.shield_outlined`) y subtítulo
"Solo lo ve el superusuario". Solo aparece si `myProfileProvider` trae
`isSuperuser: true`.

**Pantalla "Administración"** (`lib/views/users/admin_accounts_view.dart`,
ruta `/profile/admin`, hija de Perfil como Editar perfil):

- Barra de arriba con "Atrás" y el título "Administración", como Editar perfil.
  Ancho máximo de 720 px en PC.
- Campo "Buscar por usuario o correo" con ícono de lupa.
- Debajo, la fila de filtros (`accounts_filter_bar.dart`, U5c): `ChoiceChip`
  en forma de píldora, uno a la vez. Desde 600 px de ancho pasan a otra línea
  si no caben (`Wrap`); en el teléfono la fila se desliza de lado, también
  arrastrando con el mouse. El marcado va en `primary` con texto `onPrimary`;
  los demás en `surface` con borde `border`. Texto `labelSmall` (12 px, 700),
  igual que las etiquetas de la tarjeta. Área de toque de 48 px.
- Una tarjeta por cuenta (`surface`, radio 16, alto mínimo 58 px):
  - nombre en Nunito Sans 800, 15 px;
  - `@usuario · correo` en 12 px, 700, `textSecondary`, cortado con "…";
  - a la derecha, el estado en una etiqueta: "Suspendida" en `danger`, "Se
    eliminará" en `textSecondary` y las demás en `primary`; "Superusuario" con
    el escudo.
- "Cargar más" (`TextButton`, 44 px) al final si hay `nextCursor`.
- Cargando: un indicador centrado. Error: `RetryMessage` con "No pudimos cargar
  las cuentas.". Vacía: "No hay cuentas con ese usuario o correo.", "No hay
  cuentas en este filtro.", las dos juntas, o "Todavía no hay cuentas.".
- Si `myProfileProvider` dice que no soy superusuario, la ruta muestra el mismo
  contenido de `NotFoundView`. Quien decide sigue siendo la API (404 en todo,
  D91).

**Hoja de la cuenta** (`account_action_sheet.dart`, con `showAppSheet`):

| Cuenta | Título | Puntos | Botón |
|---|---|---|---|
| Activa o desactivada | "¿Suspender a @usuario?" | "No podrá iniciar sesión mientras dure." · "Se cierran todas sus sesiones." · "Le avisamos por correo." | "Suspender cuenta", rojo |
| Sin verificar (D92) | "¿Suspender a @usuario?" | Los dos primeros · "No le enviamos correo: el suyo no está verificado." | "Suspender cuenta", rojo |
| Suspendida | "¿Levantar la suspensión de @usuario?" | "Podrá volver a iniciar sesión con su contraseña." · "No le enviamos correo." | "Levantar suspensión" |
| Superusuario | "@usuario es superusuario" | "No se puede suspender a un superusuario." | "Cerrar" |
| Se eliminará | "La cuenta de @usuario se eliminará" | "Se eliminará sola: no se puede suspender." | "Cerrar" |

- Debajo del título, el nombre y el correo de la cuenta.
- **Confirmar la suspensión (U5c):** antes del botón, `AppTextField` "Confirmar"
  con la ayuda "Escribe @usuario para confirmar" (la etiqueta va en mayúsculas;
  la ayuda muestra el usuario tal cual). Teclado de correo, sin autocorrección.
  "Suspender cuenta" queda deshabilitado hasta que lo escrito sea el usuario
  (`confirmsUsername`, en `account_action_view_model.dart`: quita espacios a
  los lados y un "@" al inicio, y no distingue mayúsculas). "Listo" en el teclado también
  suspende si coincide. No se pide la contraseña: ya entró como superusuario y
  la acción se puede deshacer.
- Mientras guarda, el botón muestra que carga y la hoja no se cierra (atrás,
  "Cancelar" y tocar fuera no hacen nada), como en desactivar.
- Toasts: "Cuenta suspendida" y "Suspensión levantada". La hoja se cierra
  devolviendo el texto y lo muestra la pantalla de abajo.
- **Perfil ahora se desplaza:** con la fila nueva las tarjetas no caben en un
  teléfono bajo o con la letra grande.

**Errores** (por su `code`, en `auth_messages.dart` o junto al ViewModel):

| Código | Mensaje |
|---|---|
| `not_found` | "Esa cuenta ya no existe." (y la lista se recarga) |
| `cannot_suspend_superuser` | "No se puede suspender a un superusuario." |
| `account_pending_deletion` | "Esa cuenta se eliminará: no se puede suspender." |
| 429, sin conexión, 5xx | Los mensajes de siempre |

**Pruebas:**

- `AdminRepository` con un dio falso: traduce la página, el cursor y los dos
  POST; un error a `ApiError`.
- `Profile.isSuperuser` desde `ProfileResponse`.
- `AccountsViewModel`: primera página, búsqueda con espera (una sola petición
  al escribir rápido), descarta la respuesta vieja, `loadMore` agrega sin
  repetir, doble toque, error y `reload`.
- `AccountActionViewModel`: suspender y levantar (toast y recarga), cada
  error, doble toque.
- Widget tests:
  - la fila de Perfil se ve solo con `isSuperuser`;
  - la lista con estados y etiquetas, vacía, error con "Reintentar" y "Cargar
    más";
  - las cuatro hojas y atrás quieto mientras guarda;
  - `/profile/admin` sin ser superusuario muestra "No encontramos esta página.".
- Sin `integration_test` nuevo: necesita la contraseña de un superusuario y
  Claude no la escribe. La prueba manual la hace quien tiene un
  `superusers.json` (Chrome en el puerto 3000 y emulador).

**Riesgos:**

- **Ver la fila sin ser superusuario:** solo es una fila; la API responde 404 a
  todo (D91).
- **La lista queda vieja** si otro superusuario cambia algo: se recarga al
  entrar, al buscar y después de cada acción. No hay actualización en vivo.
- **Búsquedas que llegan desordenadas:** se descarta la respuesta vieja, también
  la de "Cargar más" pedida antes de buscar o recargar (tienen su test).
- **Perder el rol con la sesión abierta:** la API responde 404 y la pantalla
  muestra "No encontramos esta página." en vez de "Reintentar".
- **Un estado de cuenta que la app no conoce** hace fallar la página entera
  ("No pudimos cargar las cuentas."): pasaría solo si el backend agrega uno
  nuevo antes de actualizar la app.


# Álbumes en la app — tareas

Una tarea por commit; cada una con su test y `/check` en verde. Spec aprobada
el 2026-12-10.

## A1 · Mis álbumes (`feat/albums-crud`, RF-06)

- [x] Cliente regenerado con `/api/v1/albums` (backend PR #40) · `flutter analyze` pasa
- [x] `AlbumsRepository` y modelos (`Album`, `AlbumCategory`, `AlbumDates`, `AlbumPage`, `AlbumDraft`, `AlbumChanges`) · tests con un dio falso (incluye los `null` del PATCH y el 404 al borrar); `patchWithNulls` compartido con users
- [x] Fechas del álbum en texto (corta y larga) · tests
- [x] `myAlbumsProvider` (sesión, `loadMore`, `reload`, `owned`/`shared`) · tests (incluye el cambio de cuenta)
- [x] `albumProvider(id)` y `albumNoticeProvider` · tests
- [x] `AlbumFormViewModel` (crear y editar) · tests
- [x] `DeleteAlbumViewModel` · tests
- [x] Hoja de fecha genérica (`showDateWheelSheet`) usada por la fecha de nacimiento · widget tests existentes en verde
- [x] `AlbumCard` y lista en Inicio (vacía, cargando, error, "Cargar más", compartidos); botón "Álbum" activo · widget tests
- [x] Pantalla "Nuevo álbum" / "Editar álbum" y sus rutas · widget tests
- [x] Pantalla del álbum y su ruta (dueño, lector, 404) · widget tests
- [x] Hojas "Opciones del álbum" y "Borrar álbum" · widget tests
- [x] `integration_test`: crear, editar y borrar; README y guía del frontend en Drive
- [x] Prueba manual en Chrome (puerto 3000) y en el emulador, con las dos cuentas de prueba

## A2 · Etiquetas (`feat/albums-tags`, RF-29)

Spec aprobada por Victor el 2026-12-11. Backend: PR #41.

- [x] Cliente regenerado con `tags` (backend PR #41) · `flutter analyze` pasa
- [x] `AlbumTag`, `Album.tags` y `canTag`; `addTag` y `removeTag` en `AlbumsRepository` · tests con un dio falso
- [x] `normalizeTag` e `isValidTag` · tests
- [x] `AlbumViewModel.setTags` y `AlbumTagsViewModel` · tests (incluye 404, 403, 422 y red)
- [x] Etiquetas y "+ Etiqueta" en la pantalla del álbum · widget tests (dueño, lector)
- [x] Hoja "Etiquetas" (agregar, quitar, errores) · widget tests
- [x] `integration_test`: poner y quitar una etiqueta; README y guía del frontend en Drive; Lista de requisitos
- [x] Prueba manual en Chrome (puerto 3000) y en el emulador, con dos cuentas

## A2b · Tope de 10 etiquetas (`feat/albums-tag-limit`, RN-75)

Spec aprobada por Victor (2026-12-11). Backend: PR #42, fusionado.

- [x] Cliente regenerado y `ApiErrorCode.tooManyTags` · `flutter analyze` pasa
- [x] `maxTagsPerAlbum` e `isTagLimitReached` · tests
- [x] `AlbumTagsViewModel`: tope antes de llamar y 422 `too_many_tags` · tests
- [x] Hoja: campo y "Agregar" desactivados con 10, ayuda nueva · widget tests
- [x] README, guía del frontend en Drive y Lista de requisitos
- [ ] Prueba manual en Chrome y en el emulador

## A3 · Invitaciones (`feat/albums-invitations`, RF-07, RF-21)

Spec aprobada por Victor el 2026-12-11. Backend: PR #43, fusionado.

- [x] Cliente regenerado y los seis `ApiErrorCode` · `flutter analyze` pasa
- [x] `Invitation`, `InvitationPreview` e `InvitationsRepository` · tests con un dio falso
- [x] `expiresInText` · tests
- [x] `AlbumInvitationsViewModel` e `InviteViewModel` · tests
- [x] `InvitationViewModel` · tests de cada estado
- [x] Ruta `/invitations` y vuelta tras iniciar sesión en `redirectFor` · tests
- [x] `AppSegmented.subtitleOf`; fila "Miembros" en Opciones; pantalla Miembros · widget tests
- [x] Pantalla Invitar al álbum · widget tests
- [x] Pantalla Aceptar invitación (con y sin sesión, errores) y línea de P2 en "Revisa tu correo" · widget tests
- [x] `integration_test` (invitar, abrir el enlace con la cuenta equivocada y anular; aceptar con la segunda cuenta queda en la prueba manual); README, guía del frontend en Drive y Lista de requisitos
- [ ] Prueba manual en Chrome (puerto 3000) y en el emulador, con una foto del celular de más de 3840 px para `shrinkPhoto`

## A3b · Miembros (`feat/albums-members-manage`, RF-07, RF-27, RF-32)

Spec aprobada por Victor el 2026-12-15 (P1 a P4 en su mejor versión). Backend: PR #44, fusionado.

- [x] Cliente regenerado, los tres `ApiErrorCode`, `AlbumMember`, `Album.owner` y `MembersRepository` · tests con un dio falso
- [x] `AlbumMembersViewModel`, `LeaveAlbumViewModel` e `isAlbumFull` · tests
- [x] Ícono de miembros en la barra del álbum y subtítulo nuevo en "⋯" · widget tests
- [x] Miembros con la lista (`MemberRow`), tope de 10 y "Salir del álbum" · widget tests
- [x] Hoja del miembro, confirmar sacar y confirmar salir · widget tests
- [x] "De … · Editor" en "COMPARTIDOS CONMIGO" · widget test
- [x] `integration_test` (Miembros por el ícono); README, guía del frontend en Drive y Lista de requisitos
- [ ] Prueba manual en Chrome (puerto 3000) y en el emulador, con una foto del celular de más de 3840 px para `shrinkPhoto`

## A4a · Fotos y portada (`feat/albums-photos`, RF-11, RF-06)

Spec aprobada por Victor el 2026-12-15 (P1 a P6). Backend: PR #45, fusionado.

- [x] Cliente regenerado, cuatro `ApiErrorCode` (el 503 ya es `network`) e `image_picker` fijado (P1) · `flutter analyze` pasa
- [x] `Photo`, `PhotoPage`, `PhotoDate`, `PickedPhoto`, `Album.cover` y `PhotosRepository` · tests con un dio falso
- [x] `ApiImage` y `PhotoPicker` (P2) · tests
- [x] `photoDateText` y `canDeletePhoto` · tests
- [x] `AlbumPhotosViewModel` · tests (incluye el cambio de cuenta)
- [x] `UploadPhotosViewModel` · tests (fecha inicial P3, motivos, 403, reintentar)
- [x] `DeletePhotoViewModel` y `AlbumCoverViewModel`; vaciar `imageCache` al cambiar de sesión · tests
- [x] Álbum dividido (`album_header.dart`, `album_photos_section.dart`), `PhotoGrid`, "Subir fotos" y tarjeta del lector · widget tests
- [x] Pantalla "Subir fotos" y su ruta · widget tests
- [x] Pantalla "Foto" y su ruta; hoja "Borrar foto" · widget tests
- [x] Fila "Portada" en "⋯", hoja "Portada" y "Elegir portada" · widget tests
- [x] Portada en `AlbumCard` (Inicio) · widget tests
- [x] `integration_test` (subir, portada, Inicio, borrar); README, guía del frontend en Drive y Lista de requisitos
- [ ] Prueba manual en Chrome (puerto 3000) y en el emulador, con una foto del celular de más de 3840 px para `shrinkPhoto`, con dos cuentas

## A4b · Lugar de las fotos y cambiar la fecha (`feat/albums-location`, RF-18, RF-11)

Spec aprobada por Victor el 2026-12-17 (P1 a P6). Backend: PR #46, fusionado.

- [x] Cliente regenerado, tres `ApiErrorCode`, `flutter_map` 8.4.0 y `latlong2` 0.10.1 fijados (P1), `AppColors.mapBackground` · `flutter analyze` pasa
- [x] `PhotoLocation`, `Photo.location`, `Place.toLocation` (P2) · tests
- [x] `PhotosRepository.upload` con lugar y `update` (`PATCH`); `PlacesRepository` · tests con un dio falso
- [x] `canChangePhoto` y `AlbumPhotosViewModel.replace` · tests
- [x] `PlacePickerViewModel` · tests
- [x] Lugar en `UploadPhotosViewModel` y `EditPhotoViewModel` · tests
- [x] `PhotoMap`, `mapTilesProvider`, `PhotoPlaceCard` e insignia de la cuadrícula · widget tests
- [x] Pantalla "Lugar de la foto" (P4) · widget tests
- [x] Lugar en "Subir fotos" (`PhotoPlaceField`) · widget tests
- [x] Mapa y "Editar" en "Foto"; hoja "Editar foto" (P3) · widget tests
- [x] `integration_test` (subir con lugar, ver, editar, quitar); README, guía del frontend en Drive y Lista de requisitos
- [ ] Prueba manual en Chrome (puerto 3000) y en el emulador, con una foto del celular de más de 3840 px para `shrinkPhoto`, con dos cuentas

## A4d · Fecha flexible de las fotos (`feat/albums-flexible-date`, RF-11, RF-33)

Spec aprobada por Victor el 2026-12-17 (P1 a P5). Backend: PR #47, fusionado.

- [x] Cliente regenerado (`date_precision`); `PhotoDate` con mes opcional; `PhotosRepository` · tests con un dio falso
- [x] `photoTakenDate` (P1) · tests con JPEG armados en la prueba
- [x] `PhotoPicker` lee la fecha; `shrinkPhoto` en web y `web` 1.1.2 directa (P2) · `flutter analyze` y `flutter build web` (la prueba manual va en la última tarea)
- [x] `photoDateText` y `photoSpokenLabel` con los tres niveles · tests
- [x] "Sin mes" en `PhotoDateSheet` (P4) · widget tests
- [x] `UploadPhotosViewModel`: fecha leída, `fromPhoto`, `sameDate` y `samePlace` (P5) · tests
- [x] "Subir fotos": "Desde la foto" (P3) y las dos casillas · widget tests
- [ ] `integration_test` (subir con solo el año); README, guía del frontend en Drive y Lista de requisitos · README y guía hechos; el recorrido está escrito pero falta correrlo (el emulador no arrancó)
- [ ] Prueba manual en Chrome (puerto 3000) y en el emulador, con una foto del celular de más de 3840 px para `shrinkPhoto`

## A4e · Orden de las fotos (`feat/albums-photo-order`, RF-34)

Spec aprobada el 2026-12-20; backend A4e fusionado (PR #49).

- [x] Regenerar el cliente; `photoOrder` en `Album` y `AlbumChanges`; `PhotosRepository.arrange` · tests de repositorios
- [x] `canArrange` y `AlbumPhotosViewModel` con 409 `photo_order_changed` · tests
- [x] `PhotoOrderViewModel` y la hoja "Ordenar fotos" junto a "FOTOS" (P1) · tests de ViewModel y widget por rol
- [x] `ArrangePhotosViewModel` (cargar todo, mover, guardar, errores) · tests
- [x] `ReorderablePhotoGrid` y la pantalla "Ordenar fotos" (P2 a P4) · widget tests de arrastrar y del lector
- [x] `integration_test`; README, guía del frontend en Drive y Lista de requisitos
- [x] Prueba manual: ya no aplica, la reemplazó la A4e revisada (D104)

### A4e revisada · Un solo orden, arrastrando en el álbum (D104)

Backend A4e revisado: PR #50.

- [x] Regenerar el cliente (sin `photo_order`); quitar `PhotoOrder` de `Album`, `AlbumChanges` y los repositorios · tests de repositorios
- [x] Quitar la hoja de modos, el botón junto a "FOTOS", la pantalla y la ruta "Ordenar fotos"
- [x] `AlbumPhotosViewModel` en el orden de llegada (subidas al final, editar no mueve) · tests
- [x] `PhotoArrangementViewModel` (borrador, mover, descartar, guardar todo, errores) · tests
- [x] Cuadrícula arrastrable en el álbum (toque abre la foto), pie "Guardar orden"/"Descartar" y confirmar al salir · widget tests
- [x] `integration_test` con teclado; README · el recorrido pasó en Chrome el 2026-12-21
- [x] Prueba manual en Chrome (puerto 3000): Victor, 2026-12-21
- [ ] Prueba manual en el emulador (no arranca todavía)


## A4c · Descargar fotos (`feat/albums-download`, RF-28, D105)

Spec aprobada por Victor el 2026-12-27 (P1 a P6). Sin cambios en la API.

- [x] `getApiBytes` compartido y `PhotosRepository.download` · tests de repositorio
- [x] `photoDownloadName` · tests
- [x] `PhotoSaver` (web con `package:web`, Android con `gal` 3.0.1) y `photoSaverProvider`
- [x] `DownloadPhotoViewModel` (bien, 404, red, permiso) · tests
- [x] "Descargar" en `PhotoDetails` para todos los roles · widget tests
- [x] `integration_test` en Chrome; README, guía del frontend y Lista de requisitos
- [ ] Prueba manual en Chrome (puerto 3000)
- [ ] Prueba manual en el emulador o un teléfono

## A5 · Textos del álbum (`feat/albums-texts`, RF-10, D106)

Spec aprobada por Victor el 2026-12-27 (P1 a P7, D107). Backend A5 fusionado (PR #53).

- [x] Regenerar el cliente; `Description`, `Photo.description`, `Album.standaloneTextCount` y `DescriptionsRepository` · tests de repositorio
- [x] `textLength` y `TextLengthFormatter` (P7) · tests
- [x] `AlbumTextsViewModel` · tests
- [x] `WriteTextViewModel` (tres objetivos, errores, conteo) y `DeleteTextViewModel` · tests
- [x] `write_text_view.dart`, rutas y la hoja de salir sin guardar · widget tests
- [x] "Escribir" junto a "Subir fotos", `AlbumTextsSection`, `TextCard`, hoja de opciones y borrar · widget tests por rol
- [x] Ícono de texto en la miniatura, leyenda, `PhotoTextQuote` y botones en "Foto" · widget tests por rol
- [x] `integration_test` en Chrome (pasó el 2026-12-27); README, guía del frontend y Lista de requisitos
- [ ] Prueba manual en Chrome (puerto 3000)
- [ ] Prueba manual en el emulador o un teléfono

## A5b · Ordenar los textos sueltos (`feat/albums-text-order`, RF-35, D109)

Después del PR del backend A5b. Cambia la `0001` del backend: recrear la
base local.

- [x] Spec aprobada (HU-48, Pt5 y Pt6)
- [x] Regenerar el cliente; `DescriptionsRepository.arrange`; la lista ya no va del más reciente al más antiguo · tests de repositorios
- [x] `AlbumTextsViewModel`: textos nuevos al final y 409 `text_order_changed` en "Cargar más" · tests
- [x] `TextArrangementViewModel` (borrador, mover, descartar, guardar, errores) · tests
- [x] Sección "TEXTOS SUELTOS" arrastrable y el pie compartido con las fotos (Pt6) · widget tests por rol, teclado y lector
- [x] `integration_test`; README, guía del frontend en Drive y Lista de requisitos · el recorrido no arrastra textos (lo cubren los widget tests) y pasa en el emulador (2026-12-30)
- [ ] Prueba manual en Chrome y en el emulador · Chrome hecho por Victor (2026-12-30); falta el emulador

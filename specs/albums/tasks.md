# Álbumes en la app — tareas

Una tarea por commit; cada una con su test y `/check` en verde. Spec aprobada
el 2026-12-10.

## A1 · Mis álbumes (`feat/albums-crud`, RF-06)

- [x] Cliente regenerado con `/api/v1/albums` (backend PR #40) · `flutter analyze` pasa
- [x] `AlbumsRepository` y modelos (`Album`, `AlbumCategory`, `AlbumDates`, `AlbumPage`, `AlbumDraft`, `AlbumChanges`) · tests con un dio falso (incluye los `null` del PATCH y el 404 al borrar); `patchWithNulls` compartido con users
- [x] Fechas del álbum en texto (corta y larga) · tests
- [ ] `myAlbumsProvider` (sesión, `loadMore`, `reload`, `owned`/`shared`) · tests (incluye el cambio de cuenta)
- [ ] `albumProvider(id)` y `albumNoticeProvider` · tests
- [ ] `AlbumFormViewModel` (crear y editar) · tests
- [ ] `DeleteAlbumViewModel` · tests
- [ ] Hoja de fecha genérica (`showDateWheelSheet`) usada por la fecha de nacimiento · widget tests existentes en verde
- [ ] `AlbumCard` y lista en Inicio (vacía, cargando, error, "Cargar más", compartidos); botón "Álbum" activo · widget tests
- [ ] Pantalla "Nuevo álbum" / "Editar álbum" y sus rutas · widget tests
- [ ] Pantalla del álbum y su ruta (dueño, lector, 404) · widget tests
- [ ] Hojas "Opciones del álbum" y "Borrar álbum" · widget tests
- [ ] `integration_test`: crear, editar y borrar; README y guía del frontend en Drive
- [ ] Prueba manual en Chrome (puerto 3000) y en el emulador, con las dos cuentas de prueba

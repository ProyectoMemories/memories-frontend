# Recuerdos en la app — tareas

Una tarea por commit; cada una con su test y `/check` en verde.

## M1 · Generar y ver recuerdos (`feat/memories-generate`, RF-08, RF-12, RF-22)

Spec aprobada por Victor el 2026-12-28 (P1 a P9). Backend: PR #54, fusionado.

- [x] Cliente regenerado con `/memories` y `memory_count`; `ApiErrorCode.invalidMemory` y `tooManyMemories` · `flutter analyze` pasa
- [x] `Memory`, `MemoryItem`, `MemoryPage`, `Album.memoryCount` y `MemoriesRepository` · tests con un dio falso
- [x] `AppRoutes` (`album(memories:)`, `newMemory`, `memory`) y colores del visor en `AppColors` · test de las rutas (cada `GoRoute` entra con su pantalla)
- [x] `AlbumMemoriesViewModel` (lista, `loadMore`, preguntar por los que se generan) · tests con `fake_async`, incluye el cambio de cuenta
- [x] Selector "Contenido · Recuerdos", pestaña Recuerdos, `MemoryCard` y pie "Generar recuerdo" · widget tests (dueño, editor, lector, vacío, generándose, falló)
- [x] `MemoryDraftViewModel` (elegir, tope, tipo, páginas, ordenar, texto, generar y errores) · tests
- [x] Paso 1: fotos y textos sueltos, aviso de textos y hoja "¿Salir sin generar?" · widget tests
- [x] Paso 2: título, lista que se ordena (con las acciones de mover del lector) y pie de libro o collage · widget tests
- [x] `MemoryViewModel` (cargar y preguntar cada 2 s) · tests con `fake_async`
- [x] "Armando tu recuerdo" y pantalla de falló · widget tests
- [x] Visor: libro (páginas, flechas, deslizar) y collage · widget tests
- [x] `DownloadMemoryViewModel`, `memoryDownloadName` y hoja de descarga del libro · tests
- [x] `DeleteMemoryViewModel` y hoja "¿Eliminar …?" · tests
- [x] `integration_test`: generar un collage, esperar, abrirlo y eliminarlo; README, guía del frontend en Drive y Lista de requisitos
- [x] Prueba manual en Chrome (puerto 3000) y en el emulador, con un libro de varias páginas y un texto largo · Victor en Chrome (2026-12-29 y 30); en el emulador, el `integration_test`

## M1b · El libro junta las fotos con sus textos (D109)

En la misma rama `feat/memories-generate`, después del PR del backend M1b.

- [x] `minPages` cuenta las fotos (o los textos si no hay fotos) y la ayuda del paso 2 · tests del ViewModel y del paso 2
- [x] Paso 2 en dos listas (fotos y textos sueltos) y "va con la foto N" (D110) · tests del ViewModel y del paso 2
- [x] Prueba manual con un libro de 2 fotos y 4 textos · Victor en Chrome (2026-12-30)

## M1c · Recuerdos en su propia página; álbum en "Fotos · Textos"

- [x] Selector "Fotos · Textos", vacío de Textos y pie compartido · widget tests
- [x] Ruta `/albums/:id/memories`, tarjeta "Recuerdos · N" y página con "Generar recuerdo" · widget tests y del router
- [x] `integration_test` ajustado (pestaña Textos y página de recuerdos) · en verde en el emulador (2026-12-30); en Chrome no, porque falta `chromedriver` en el equipo
- [ ] Prueba manual en Chrome y en el emulador · Chrome hecho por Victor (2026-12-30); falta el emulador

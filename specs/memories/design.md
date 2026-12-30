# Recuerdos en la app — diseño

Spec: `requirements.md` (M1), aprobada el 2026-12-28 con P1 a P9.

## 1. Alcance de M1

Pantallas nuevas: la pestaña Recuerdos dentro del álbum, "Generar recuerdo"
(paso 1 y paso 2), "Armando tu recuerdo", el visor del recuerdo (libro y
collage), la hoja de descarga de un libro y la hoja "¿Eliminar …?". Una pantalla
que cambia: el álbum, que gana el selector "Contenido · Recuerdos" (P1).

## 2. Contrato de la API (backend PR #54)

Todo cuelga de `/api/v1/albums/{album_id}/memories`.

| Método y ruta | Uso en la app | Respuesta |
|---|---|---|
| `POST /` | Paso 2, "Generar recuerdo" | 202 `MemoryResponse` en `generating` |
| `GET /?cursor=` | Pestaña Recuerdos | `{items, next_cursor}`, 30 por página, del más nuevo al más antiguo |
| `GET /{memory_id}` | "Armando…" y tarjetas que se están generando (cada 2 s y cada 3 s) | `MemoryResponse` |
| `GET /{memory_id}/pages/{position}/file` | Visor y descarga | JPEG de 1440 × 1800 |
| `GET /{memory_id}/pages/{position}/thumbnail` | Tarjeta (posición 1) | JPEG de 480 × 600 |
| `DELETE /{memory_id}` | "Eliminar recuerdo" | 204 |

- Cuerpo del `POST`: `{title, items: [{photo_id, with_description} |
  {description_id}]}` en el orden elegido.
- `MemoryResponse`: `id`, `title`, `output_type` (`collage` | `book`),
  `status` (`generating` | `ready` | `failed`), `generated_at`, `created_by`
  (`{first_name, paternal_surname, username}` o null), `page_count` (0 si no
  está listo), `photo_count`, `text_count` y `can_delete`.
- `AlbumResponse.memory_count`: no cuenta los que se ven como "falló".
- Las imágenes llevan `Cache-Control: private, max-age=3600` y ETag. Se
  piden con el `ApiImage` de las fotos (con el token) y se descartan al cerrar
  sesión, igual que `photo_images.dart` (HU-08).
- Errores nuevos para `ApiErrorCode`: `invalid_memory` (422) y
  `too_many_memories` (422). Ya existen `album_permission_denied` (403),
  `not_found` (404), `invalid_cursor` (400) y el 503 que llega como
  `network`.

## 3. Medidas del mockup (leído el 2026-12-28)

Comunes: fondo `#F4ECDF`; superficie `#FFFBF4`; color principal `#7A2E2A`;
texto atenuado `#6B5B4E`; etiquetas en 12 px, 800, `letter-spacing .05em`.
Todas existen ya en `AppColors` y en el tema; no se escribe ningún color a
mano.

**Barra de "Generar recuerdo"** (paso 1 y 2): botón de 46 px (cerrar en el
paso 1, volver en el paso 2), título "Generar recuerdo" en 15 px, 800,
centrado. Debajo, dos barras de 6 px de alto con 6 px entre ellas (activa
`#7A2E2A`, la otra `#E3D3BC`) y "PASO 1 DE 2" como etiqueta, con 8 px de
separación. Es la misma barra de pasos de subir fotos si ya existe; si no,
se crea `StepProgress` en `widgets/`.

**Paso 1 (V4Generar1, V4Generar1Textos):**
- H1 en Fraunces 700, 25 px; subtítulo en 14 px, 600, atenuado; 4 px entre
  ellos.
- Selector `AppSegmented` "Fotos · 38 / Textos sueltos · 3".
- Cuadrícula de 3 columnas, 5 px entre fotos, 96 px de alto y radio 6.
  - Elegida: borde de 3 px `#7A2E2A` y una insignia de 26 px con el número
    (fondo `#7A2E2A`, borde blanco de 2 px) arriba a la derecha.
  - Sin elegir: un círculo vacío de 24 px con borde blanco.
  - Con texto: el ícono de texto de 24 px abajo a la izquierda (el mismo de
    la cuadrícula del álbum).
- Texto suelto: tarjeta (radio 16) con padding 12 y 12 px de separación;
  casilla de 24 px y radio 7 (elegida en `#7A2E2A` con ✓, si no borde 2 px
  `#B9A88F`); cita en `quoteStyle(15)` (Nunito Sans; ver §18.1 de albums); autor en
  12 px, 700, atenuado. Elegida: borde de 2 px `#7A2E2A`. Es la `TextCard`
  de A5 con la casilla delante.
- Tarjeta de aviso de textos sueltos con flecha (P3 de requisitos).
- Pie fijo (`BottomActions`): contador centrado en 13 px, 800, atenuado y el
  botón principal "Siguiente" (54 px, radio 16).

**Paso 2 (V4Generar2):**
- H1 "Ordénalo y ponle título"; campo "TÍTULO" del tema (52 px, radio 14).
- Ayuda "Arrastra para cambiar el orden (en el teléfono, mantén apretado primero)." en 13 px, como la del álbum (antes, la etiqueta en mayúsculas del mockup; cambiada por uniformidad).
- **Dos listas (M1b, D110):** "FOTOS · N" y "TEXTOS SUELTOS · N", cada una
  con su orden; una fila no pasa a la otra lista. Si hay fotos y textos,
  bajo "TEXTOS SUELTOS" va la ayuda "Se reparten parejo entre las fotos, en
  este orden." y cada texto dice "Texto suelto · va con la foto N" (RN-95).
- Filas en tarjeta, 7 px entre ellas, padding 6/6/6/8: número (12 px, 800,
  16 de ancho), miniatura de 52 px con radio 6 (o el ícono de texto sobre
  `iconTile`), título de la fila en 13 px, 800, la cita en `quoteStyle`
  13 px, "Quitar texto" como enlace de 13 px, 800 y 44 px de alto, y el
  ícono de arrastrar de 44 px.
- Pie: línea con ícono de libro "Tiene textos: se generará como **libro**…"
  (13 px, 700), "Un recuerdo no se puede editar después." (12 px, 700) y
  el botón "Generar recuerdo".

**Armando tu recuerdo (V4Generando):** centrado: dos polaroids inclinadas
(-8° y 6°) de 160 px, H1 Fraunces 26 px "Armando tu recuerdo", párrafo de
15 px con interlineado 1.5 y ancho máximo 290, barra de 240 × 8 px (radio 4,
fondo `#E3D3BC`). Abajo, "Volver al álbum" como botón secundario (P5).

**Pestaña Recuerdos (V4AlbumRecuerdos):** etiqueta "RECUERDOS · N" (el mockup dice "4 RECUERDOS · del más
nuevo al más antiguo"; se iguala a "TEXTOS SUELTOS · N"); cuadrícula de 2 columnas con 18 px vertical y 14 px
horizontal; polaroid con padding 8, rotación alterna de ±1,5° y ±1°, imagen
de 110 px de alto; título en Fraunces 700, 14 px; "Libro · 4 páginas" en
12 px, 700; "Tú · 22 oct 2026" en 11 px, 700. Generándose: capa
`rgba(43,33,27,.55)` con "Generándose…" en 12 px, 800, blanco. Es la
`AlbumCard` de Inicio con otra línea de datos: se extrae `PolaroidCard` si
las dos comparten más de la mitad del widget.
- Mejora: la miniatura tiene la proporción real de la página (4:5) en lugar
  de 110 px fijos, para no recortar el collage.

**Visor (V4RecuerdoLibro, V4RecuerdoCollage):** fondo `#2A1F1A`, texto
`#F4ECDF`. Arriba (solo libro) una barra por página de 4 px, 4 px entre
ellas (vistas `#F4ECDF`, por ver `#5A4A3E`). Barra con volver (46 px), el
título en Fraunces 700, 16 px y "Generado el 22 oct 2026 por ti" en 12 px,
700, `#CBBBA4`. La página ocupa el centro con padding 22 (collage: 20, con
sombra `0 6px 20px rgba(0,0,0,.35)`). Abajo (libro): flechas de 46 px y en
medio la píldora de 44 px `#3A2C24` con "Página 3 de 4" (P6). Acciones en
botones de 58 px de alto, radio 14, fondo `#3A2C24`, ícono de 22 px y
etiqueta en 12 px, 800: "Descargar" y "Eliminar" (este en `#F2B8B0`). Con
una sola acción, el botón ocupa medio ancho centrado para no estirarse.
- Los tres colores oscuros (`#2A1F1A`, `#3A2C24`, `#CBBBA4`, `#F2B8B0`) se
  agregan a `AppColors` como `viewerBackground`, `viewerSurface`,
  `viewerMuted` y `viewerDanger`.

**Descargar (P7):** un collage baja directo. Un libro abre la hoja de la
app con dos filas: "Esta página" ("Página 2 de 4") y "Todas las páginas
(4)" ("Se guardan una por una"). Mientras baja, el botón muestra un
indicador y no se puede tocar. El archivo se llama como el título, sin
los símbolos que no sirven en un archivo (`\ / : * ? " < > |`) y, en un
libro, con la página en dos cifras: `Viaje-02.jpg`; un collage va sin
número (`Cusco.jpg`) y un título que queda vacío pasa a "recuerdo". Si a
la mitad falla una página, se para y se avisa; las anteriores ya quedaron
guardadas. Si otro lo borró (404), se avisa "Este recuerdo ya no está
disponible." y el visor lo vuelve a pedir.

**Eliminar (V4EliminarRecuerdo):** la hoja inferior de la app (la de borrar
foto o texto): H1 Fraunces 24 px, lista de 15 px con interlineado 1.45,
botón de peligro y "Cancelar" secundario.

**PC (P9):** las mismas pantallas a 720 px (`MaxWidthBox`), con la barra de
desplazamiento al borde (`CenteredScrollArea`). Paso 1 en 5 columnas (la cuadrícula del álbum; ajuste al implementar),
Recuerdos en 3. Visor: la página se ajusta al alto disponible; las flechas
quedan a los lados de la página.

## 4. Navegación

| Ruta | Pantalla |
|---|---|
| `/albums/:id?tab=recuerdos` | Álbum abierto en la pestaña Recuerdos (P1); al cambiar de pestaña la ruta no cambia |
| `/albums/:id/memories/new` | Generar recuerdo, pasos 1 y 2 (el paso es estado del ViewModel: volver no pierde la selección) |
| `/albums/:id/memories/:memoryId` | Visor; si el recuerdo se está generando muestra "Armando…" y si falló, la pantalla de falló |

- Al generar: `pushReplacement` de `new` a `:memoryId`, para que atrás no
  vuelva al formulario ya enviado.
- "Volver al álbum": `go(AppRoutes.album(id, tab: memories))`.
- Atrás del sistema en el paso 2 vuelve al paso 1 (`PopScope`); en el paso 1
  con algo elegido pregunta (P8).
- `AppRoutes`: `albumMemories(id)`, `newMemory(id)`, `memory(id, memoryId)`.
  `redirectFor` no cambia: son rutas con sesión, como las de fotos.

## 5. Repositorio y modelos (`lib/repositories/`)

- `memory.dart`: `Memory` (`id`, `title`, `type` `MemoryType.collage|book`,
  `status` `MemoryStatus.generating|ready|failed`, `generatedAt`, `createdBy`
  como `AlbumOwner?`, `pageCount`, `photoCount`, `textCount`, `canDelete`),
  `MemoryPage` (`items`, `nextCursor`) y `MemoryItem` (sealed:
  `PhotoItem(photoId, withText)` y `TextItem(descriptionId)`).
- `memories_repository.dart`: `MemoriesRepository` con `list`, `get`,
  `generate(albumId, title, items)`, `delete`, `downloadPage(albumId,
  memoryId, position)` (devuelve `ApiFile`, como `PhotosRepository.download`)
  y las rutas de las imágenes `pagePath` y `thumbnailPath`.
- `Album.memoryCount`.

## 6. ViewModels (`lib/view_models/memories/`)

| ViewModel | Estado | Qué hace |
|---|---|---|
| `AlbumMemoriesViewModel` (familia por álbum) | `AsyncValue<MemoryList>` | Lista con `loadMore` y `reload`; `replace(memory)` y `remove(id)`. Mientras haya alguno `generating`, un `Timer` de 3 s pide cada uno con `get` y lo reemplaza (P4); se cancela en `onDispose` y cuando ya no queda ninguno. |
| `MemoryDraftViewModel` (familia por álbum, autoDispose) | `MemoryDraft` (inmutable: paso, elementos elegidos en orden, título, estado de envío y error) | `togglePhoto`, `toggleText`, `next`, `back`, `movePhoto(from, to)` y `moveText(from, to)` (cada grupo entre los suyos, D110), `setWithText(index, bool)`, `setTitle`, `generate()`. Calcula `photoCount`, `isFull` (10, RN-31), `type` (collage si no hay ningún texto) y `minPages` (en libro, uno por foto o, sin fotos, uno por texto, RN-95; 1 en collage), `photos` y `texts` (cada grupo en su orden), `textsJoinPhotos` (fotos y textos sueltos: el paso 2 muestra la ayuda) y `photoNumberOfText(i)` (con qué foto sale cada texto, la misma cuenta que la API). `generate()` devuelve el `Memory` creado o deja el error. |
| `MemoryViewModel` (familia por `(albumId, memoryId)`) | `AsyncValue<Memory?>` (null = no disponible, D60) | Carga el recuerdo; si está `generating`, pregunta cada 2 s (HU-04) y se detiene al quedar listo o fallar, o al cerrar la pantalla (autoDispose). Al cambiar, avisa a la lista (`replace`). |
| `DownloadMemoryViewModel` | `bool` (bajando) | `downloadPage(position)` y `downloadAll()`: usa `PhotoSaver` y los mensajes de A4c; el nombre sale de `memoryDownloadName(title, position, total)`. |
| `DeleteMemoryViewModel` | `FormStatus` | `DELETE`; con 204 o 404 quita el recuerdo de la lista, recarga el álbum (`memory_count`) y muestra "Recuerdo eliminado." con `albumNoticeProvider`. |

Fotos y textos del paso 1 salen de los providers que ya existen
(`albumPhotosProvider`, `albumTextsProvider`), con su "Cargar más".

Mensajes de error al generar (`design:ux-copy`):

| Código | Mensaje | Además |
|---|---|---|
| `too_many_memories` | "Llegaste al máximo de recuerdos de tu cuenta. Elimina uno para generar otro." | — |
| `invalid_memory` | "Algo de lo que elegiste cambió en el álbum. Revisa la selección y vuelve a intentarlo." | Recarga fotos y textos y quita del borrador lo que ya no está |
| `album_permission_denied` | "Ya no puedes generar recuerdos en este álbum." | Recarga el álbum |
| `not_found` | "Este álbum ya no está disponible." | Vuelve a Inicio |
| `network` | El general de red | — |

## 7. Vistas (`lib/views/memories/`)

- `album_memories_section.dart`: el contenido de la pestaña (cuadrícula,
  vacío, carga, error, "Cargar más"). `album_view.dart` elige entre las
  secciones de hoy y esta según el `tab`, y el pie entre `ArrangeFooter` y
  `GenerateMemoryFooter`.
- `memory_card.dart`: la polaroid de la lista.
- `generate_memory_view.dart`: barra, pasos y pie; `choose_items_step.dart`
  (fotos y textos) y `order_items_step.dart` (título y lista que se ordena con
  `SliverReorderableList`, que ya da al lector las acciones de mover).
- `memory_view.dart`: elige entre `generating_memory_view.dart`,
  `failed_memory_view.dart` y `memory_reader.dart` (libro con `PageView` o
  collage).
- `download_memory_sheet.dart`, `delete_memory_sheet.dart` y
  `leave_memory_sheet.dart` (P8).
- Las imágenes: `memory_images.dart` arma los `ApiImage` de página y
  miniatura, como `photo_images.dart`.

## 8. Estados

| Pantalla | Cargando | Error | Vacío |
|---|---|---|---|
| Recuerdos | Indicador | `RetryMessage` en línea | "Todavía no hay recuerdos en este álbum." |
| Paso 1 | El de fotos y textos | `RetryMessage` en cada pestaña | "Este álbum todavía no tiene fotos ni textos." |
| Paso 2 | Botón ocupado al generar | `FormMessage` sobre el pie | — |
| Visor | Indicador sobre fondo oscuro | `RetryMessage` | "Este recuerdo ya no está disponible." (D60) |
| Página | Indicador en la página | "No pudimos cargar esta página." con "Reintentar" | — |

## 9. Pruebas

- Repositorio con un dio falso: cuerpo del `POST` (los dos tipos de
  elemento, el orden), lista con cursor, 404 y los dos códigos nuevos.
- `MemoryDraftViewModel`: numeración al quitar, tope de 10, tipo y páginas
  mínimas, quitar y poner texto, mover, errores de §6.
- `MemoryViewModel` y `AlbumMemoriesViewModel` con `fake_async`: preguntan
  cada 2 s y 3 s, paran al quedar listo, al fallar y al cerrar.
- Descarga: nombres de archivo, una página y todas, errores de A4c.
- Widgets: pestaña (dueño, lector sin botón, vacío, generándose, falló),
  paso 1 (numerar, tope), paso 2 (pie de libro y collage, título vacío),
  visor (libro con flechas, collage, sin "Eliminar" si `canDelete` es false),
  hojas de eliminar y salir.
- `integration_test`: generar un collage con dos fotos, esperar a que esté
  listo, abrirlo y eliminarlo, contra el Docker local.
- RNF-02: al cambiar de cuenta se vacían las listas y las imágenes (como en
  fotos).

## 10. Riesgos

- **Preguntar de más.** Los temporizadores se cancelan al cerrar; el de la
  lista solo corre si hay alguno generándose. El backend da por fallido a los
  10 minutos, así que ninguno corre para siempre.
- **Muchas descargas en web.** Chrome pide permiso para varias descargas la
  primera vez (P7); se documenta en la guía.
- **Memoria en el visor.** Las páginas son de 1440 × 1800: el `PageView` solo
  decodifica la página visible y sus vecinas, y se usa `cacheWidth` al ancho
  de pantalla.
- **Selección vieja.** Si alguien borra una foto mientras elijo, el `POST`
  responde `invalid_memory`; se resuelve como en §6, sin perder el resto.
- **Arrastrar en web.** `ReorderableListView` usa el asa en PC y mantener
  presionado en el celular; se prueba en los dos.

---

# M1c · Recuerdos en su propia página; el álbum en "Fotos · Textos"

Prueba manual del 2026-12-30: los textos y las fotos se veían apretados en
la misma pestaña. Victor eligió el 2026-12-30 (reemplaza P1 y P2 de M1 y la
nota de Pt6 de A5b en `specs/albums/design.md` §19):

- **Álbum:** el selector pasa a **"Fotos · Textos"** (empieza en Fotos).
  Fotos: "FOTOS" y la cuadrícula de hoy. Textos: "TEXTOS SUELTOS · N" y sus
  tarjetas; sin textos, "Todavía no hay textos sueltos." (y, si puedo
  escribir, "Escribe el primero con «Escribir».", como en Fotos). La pestaña no
  va en la ruta.
- **Pie de ordenar:** uno solo para las dos pestañas, como hoy: se puede
  mover fotos, pasar a Textos, mover textos y guardar todo junto. Cambiar
  de pestaña no pregunta nada.
- **Recuerdos, en su página** `/albums/:id/memories`: se entra por una
  tarjeta "Recuerdos · N" con "Ver y generar recuerdos" (o "Ver los
  recuerdos" para el lector) entre el encabezado y el selector. La página
  tiene la barra con "Recuerdos", el nombre del álbum, "RECUERDOS · N", la
  cuadrícula de hoy y "Generar recuerdo" fijo abajo (dueño y editor).
- **Rutas:** `/albums/:id/memories` con `new` y `:memoryId` debajo, así
  atrás desde un recuerdo vuelve a la página de recuerdos y de ahí al
  álbum. "Volver al álbum" desde el visor o al cerrar "Generar recuerdo"
  sin pila va a `/albums/:id/memories`. Se quita `?tab=recuerdos`.
- **"Volver al álbum"** del visor, de "Armando tu recuerdo" y de la pantalla
  de falló pasa a **"Volver a los recuerdos"**, porque lleva a esa página.
- **Avisos:** "Recuerdo eliminado." sale en la página de recuerdos
  (`AlbumNoticePlace.memories`).
- "Calendario" (M3) se decidirá con M3; no queda un hueco en el selector.

Decisión a registrar en el 01 al abrir el PR (D111).

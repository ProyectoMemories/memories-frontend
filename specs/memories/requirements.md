# Recuerdos en la app — requisitos

Estado: M1 **aprobada** por Victor el 2026-12-28, con P1 a P9 tal como están abajo.

- Fuente: Lista de requisitos (RF-08, RF-12, RF-22; RNF-02), 01-decisiones
  (D19, D33, D34, D37, D60, D78, D79, D105, D108), 05-reglas-de-negocio
  (RN-05, RN-15, RN-31, RN-33, RN-36, RN-54 a RN-60, RN-92).
- Backend: `memories-backend/specs/memories` M1 (PR #54, fusionado). Seis
  endpoints en `/api/v1/albums/{album_id}/memories` y `memory_count` en el
  álbum. El contrato está en design.md §2.
- Mockup: "Memories — Mockup v3", página "Recuerdos 4.0 Movil" (D50).
  Pantallas: V4AlbumRecuerdos, V4Generar1, V4Generar1Textos, V4Generar2,
  V4Generando, V4RecuerdoLibro, V4RecuerdoCollage y V4EliminarRecuerdo.
  Las medidas están en design.md §3.
- Entregas: las mismas del backend. Esta spec es **M1 · Generar y ver
  recuerdos**. M2 (compartir, RF-09) y M3 (calendario y búsqueda, RF-13 y
  RF-19) se agregan cuando llegue su backend.

Lo que el mockup muestra y **no** llega en M1: "Compartir" en el recuerdo y
la línea "Quienes lo recibieron compartido dejarán de verlo" al eliminar
(M2), la pestaña "Calendario" (M3) y "A mi ritmo" (P6).

## HU-01 · Los recuerdos del álbum (RF-08, RN-60)

Como miembro de un álbum (dueño, editor o lector), quiero ver sus recuerdos.

- **Dado** un álbum, **cuando** lo abro, **entonces** bajo el encabezado veo
  la tarjeta "Recuerdos · N" ("Ver y generar recuerdos", o "Ver los
  recuerdos" para el lector) y, debajo, el selector "Fotos · Textos", que
  empieza en Fotos (D111, reemplaza P1).
- **Dado** la tarjeta, **cuando** la toco, **entonces** se abre la página
  "Recuerdos" (`/albums/:id/memories`) con el nombre del álbum y
  "RECUERDOS · N" (como "TEXTOS SUELTOS · N"; del más nuevo al más antiguo) y una tarjeta polaroid por
  recuerdo, de 2 columnas (3 en PC), con:
  - la miniatura de su primera página;
  - el título;
  - "Libro · N páginas" o "Collage · N fotos";
  - quién lo generó y cuándo ("Tú · 22 oct 2026", "Ana Ríos · 20 oct 2026",
    "Una cuenta eliminada · …", RN-15).
- **Dado** más de 30, **cuando** llego al final, **entonces** "Cargar más"
  trae los siguientes.
- **Dado** un recuerdo que se está generando, **entonces** su tarjeta dice
  "Generándose…" sobre la miniatura vacía y se actualiza sola al quedar
  listo (P4). **Dado** uno que falló, dice "No se pudo generar" (P4).
- **Dado** que no hay recuerdos, **entonces** veo "Todavía no hay recuerdos
  en este álbum." y, si puedo generar, "Elige fotos y textos y guarda el
  momento." (P2).
- **Dado** que carga o falla, **entonces** veo el indicador o "No pudimos
  cargar los recuerdos." con "Reintentar"; el encabezado sigue visible.
- **Dado** que soy dueño o editor, **entonces** abajo está fijo el botón
  "Generar recuerdo" (P2). **Dado** que soy lector, no está (RN-05).

## HU-02 · Elegir fotos y textos (RF-08, RN-31, RN-56)

Como dueño o editor, quiero elegir qué entra en el recuerdo.

- **Dado** "Generar recuerdo", **cuando** lo toco, **entonces** se abre
  "Generar recuerdo", paso 1 de 2: "Elige qué cuenta el momento",
  "Del álbum <nombre>. Hasta 10 fotos." y el selector
  "Fotos · N / Textos sueltos · N".
- **Dado** "Fotos", **entonces** veo la cuadrícula de las fotos del álbum
  (3 columnas, como la del álbum). Al tocar una, se marca con un número: el
  orden en que la elegí entre las fotos (D110: el mismo número que en el
  paso 2). Al tocarla otra vez, se desmarca y los números se
  corren. Las que tienen texto llevan su ícono.
- **Dado** 10 fotos elegidas, **cuando** toco otra, **entonces** no se marca
  y aparece "Puedes elegir hasta 10 fotos." (RN-31).
- **Dado** "Textos sueltos", **entonces** veo cada texto suelto con su autor
  y una casilla para elegirlo. No tienen tope propio.
- **Dado** que el álbum tiene textos sueltos y estoy en "Fotos",
  **entonces** una tarjeta avisa "Tienes N textos sueltos." y lleva a esa
  pestaña. Si elegí fotos con texto, agrega "Las fotos 1 y 3 ya traen su
  descripción." (P3).
- **Dado** el pie, **entonces** dice "3 de 10 fotos · 1 texto suelto" y
  "Siguiente" se activa con al menos un elemento.
- **Dado** que el álbum no tiene fotos ni textos sueltos, **entonces** veo
  "Este álbum todavía no tiene fotos ni textos." y no hay "Siguiente".
- **Dado** que elegí algo, **cuando** cierro, **entonces** pregunto
  "¿Salir sin generar?" antes de perder la selección (P8).

## HU-03 · Ordenar y ponerle título (RF-08, RF-12, RN-36, RN-57)

- **Dado** "Siguiente", **entonces** paso al paso 2 de 2: "Ordénalo y ponle
  título", el campo "TÍTULO" y la lista de lo elegido, en el orden en que lo
  elegí (P3).
- Cada fila muestra su número, la miniatura (o el ícono de texto) y:
  - "Foto con texto", el texto y "Quitar texto";
  - "Foto" y "Sin texto" (con "Poner texto" si la foto tiene uno, P3);
  - "Texto suelto" y el texto.
- **Dado** el ícono de arrastrar, **cuando** mantengo presionado y arrastro,
  **entonces** la fila cambia de lugar y los números se corren. Con lector
  de pantalla, cada fila tiene las acciones de mover de la lista ("Mover hacia
  arriba", "hacia abajo", "al principio" y "al final"), en español.
- **Dado** el pie, **entonces** dice qué saldrá (RF-12, D34):
  - con algún texto, "Tiene textos: se generará como **libro**, de al menos
    N páginas" (un texto muy largo puede ocupar más, P3 del backend);
  - solo fotos sin texto, "Solo fotos: se generará como **collage**";
  - y debajo, "Un recuerdo no se puede editar después." (RN-58).
- **Dado** un título vacío, **entonces** "Generar recuerdo" está
  desactivado; el campo no acepta más de 100 caracteres (RN-36).
- **Dado** la flecha de volver, **entonces** regreso al paso 1 con la
  selección y el orden intactos.

## HU-04 · Esperar a que se arme (P4 del backend, D108)

- **Dado** "Generar recuerdo", **cuando** la API responde, **entonces** paso
  a "Armando tu recuerdo": "Estamos uniendo las fotos y los textos en un
  libro (o collage). Puedes salir: lo encontrarás en los recuerdos del
  álbum." y una barra que se mueve sin porcentaje (P5).
- La app pregunta cada 2 segundos. **Dado** que queda listo, **entonces**
  se abre el recuerdo sola, en lugar de esta pantalla (P5).
- **Dado** "Volver a los recuerdos", **entonces** vuelvo a la página de
  recuerdos y dejo de preguntar (D111).
- **Dado** que falló, **entonces** veo "No pudimos armar este recuerdo.",
  "Puede que una foto ya no esté en el álbum." y "Eliminar recuerdo" y
  "Volver a los recuerdos".
- **Dado** un error al generar, **entonces** sigo en el paso 2 con un
  mensaje (design.md §6): el tope de recuerdos (RN-59), algo que ya no está
  en el álbum, perder el permiso o la red.

## HU-05 · Ver un recuerdo (RF-08)

- **Dado** una tarjeta lista, **cuando** la toco, **entonces** se abre el
  recuerdo sobre fondo oscuro, con el título y "Generado el 22 oct 2026 por
  ti" (o "por Ana Ríos", "por una cuenta eliminada").
- **Dado** un **libro**, **entonces** veo una página a la vez, deslizo o uso
  las flechas para pasar, arriba una barra por página y abajo "Página 3 de
  4" (P6).
- **Dado** un **collage**, **entonces** veo la imagen entera.
- **Dado** una tarjeta que se está generando, **entonces** se abre "Armando
  tu recuerdo"; **dada** una que falló, la pantalla de "falló" (HU-04).
- **Dado** un recuerdo que ya no existe (otro lo borró), **entonces** veo
  "Este recuerdo ya no está disponible." y "Volver a los recuerdos" (D60).
- Abajo: "Descargar" y, si puedo borrarlo (`can_delete`), "Eliminar".

## HU-06 · Descargar un recuerdo (RF-22, D105, P8 del backend)

- **Dado** un collage, **cuando** toco "Descargar", **entonces** se guarda
  la imagen: en Android, en la galería (álbum "Memories"); en web, como una
  descarga. Aviso: "Recuerdo guardado en tu teléfono." / "Recuerdo
  descargado.".
- **Dado** un libro, **cuando** toco "Descargar", **entonces** elijo
  "Esta página" o "Todas las páginas (N)" (P7). Las páginas se guardan una
  por una, con el título y el número en el nombre.
- Mientras baja, el botón no se puede tocar otra vez. Los errores son los
  de A4c (permiso, espacio, red).

## HU-07 · Eliminar un recuerdo (RF-08, RN-33, RN-58)

- **Dado** que lo creé (y sigo en el álbum) o que soy el dueño, **cuando**
  toco "Eliminar", **entonces** veo la hoja "¿Eliminar "<título>"?" con
  "Las fotos y los textos siguen en el álbum." y "No se puede deshacer.",
  y los botones "Eliminar recuerdo" y "Cancelar".
- **Dado** que confirmo, **entonces** vuelvo a la página de recuerdos, el
  recuerdo ya no está, el contador se vuelve a pedir y veo "Recuerdo
  eliminado.".
- **Dado** que no puedo borrarlo, **entonces** no veo "Eliminar" (RN-33).
  **Dado** que perdí el permiso mientras tanto (403), **entonces** veo
  "Ya no puedes eliminar este recuerdo." y se recarga.
- **Dado** que ya lo había borrado otro (404), **entonces** lo doy por
  borrado.

## HU-08 · Privacidad (RNF-02, D60)

- **Dado** que cierro sesión y entro con otra cuenta, **entonces** no veo
  recuerdos, miniaturas ni páginas de la cuenta anterior: las listas y las
  imágenes en caché se descartan, como las fotos.

---

## Decisiones de M1 (aprobadas el 2026-12-28)

| # | Pregunta | Propuesta |
|---|---|---|
| P1 | ¿Cómo se separan el contenido y los recuerdos? | **Reemplazada por D111 (M1c, 2026-12-30):** el álbum tiene "Fotos · Textos" y los recuerdos su propia página, a la que se entra por la tarjeta "Recuerdos · N". Antes: el selector **"Contenido · Recuerdos"** del mockup bajo el encabezado. "Calendario" no se muestra hasta M3 (no se deja una pestaña vacía). La pestaña con la que se abre va en la ruta (`?tab=recuerdos`), para que "Volver al álbum" caiga en Recuerdos; cambiar de pestaña no cambia la ruta (no agrega pasos al botón atrás). Ajustado al implementar. |
| P2 | ¿Dónde está "Generar recuerdo"? | **Ajustada por D111:** fijo abajo en la página de recuerdos. Antes: **fijo abajo en la pestaña Recuerdos**, como el mockup, solo para dueño y editor. En "Contenido" sigue el pie de ordenar fotos de hoy. El lector no lo ve y no ve un botón desactivado (RN-05). |
| P3 | ¿Qué orden y qué texto traen las cosas al paso 2? | **El orden en que las elegí** en las dos pestañas, que es lo que ya muestran los números. Una foto con texto entra **con su texto**; "Quitar texto" lo saca y **"Poner texto"** lo devuelve (mejora: el mockup no tiene cómo volver). |
| P4 | ¿Cómo se entera la lista de que uno quedó listo? | Mientras la lista de recuerdos tenga alguno "generándose", la app pide **ese recuerdo cada 3 s** y cambia su tarjeta; no recarga la lista entera (no pierde lo cargado con "Cargar más"). "Falló" se ve como tarjeta atenuada que abre la pantalla de falló, desde donde se elimina. |
| P5 | ¿Qué muestra "Armando tu recuerdo"? | La API no dice por qué página va, así que **la barra se mueve sin número** (el mockup dice "Página 2 de 4"). Al quedar listo **abre el recuerdo sola**; por eso no hace falta "Ver cuando esté listo". Queda "Volver al álbum" (desde D111, "Volver a los recuerdos"). Se deja de preguntar al salir de la pantalla. |
| P6 | ¿"A mi ritmo" (pasar páginas solas)? | **No en M1**: solo "Página 3 de 4" con flechas y deslizar. Pasar solas es una función nueva que no está en RF-08; si se quiere, va a la Lista como "No MVP". |
| P7 | ¿Cómo se descarga un libro? | Una hoja con **"Esta página"** y **"Todas las páginas (N)"**. Todas se bajan una por una con nombres `<título>-01.jpg`, `-02.jpg`…; en web Chrome puede preguntar una vez si permite varias descargas. Un solo archivo (PDF) queda fuera del MVP (D34, P8 del backend). |
| P8 | ¿Se pregunta antes de salir con algo elegido? | **Sí**, la hoja "¿Salir sin generar?" ("Lo que elegiste no se guarda.", "Salir" y "Seguir eligiendo"), como al salir de subir fotos. Sin nada elegido, sale directo. |
| P9 | ¿Qué se ve en PC? | Las mismas pantallas, centradas a 720 px como el resto de la app. La cuadrícula del paso 1 es la del álbum: 5 columnas (ajustado al implementar: era 4) y las tarjetas de Recuerdos a 3. En el visor, la página se ajusta al alto de la ventana (es 4:5) con las flechas a los lados. |

---

# M1b · El libro junta las fotos con sus textos (D109)

Backend: M1b de `memories-backend/specs/memories` (HU-08, Pb1 a Pb6, RN-95).
En la app no cambia ningún endpoint; solo:

- **Paso 2:** "de al menos N páginas" cuenta las fotos (o los textos, si no
  hay fotos).
- **Paso 2, dos listas (D110):** las fotos y los textos sueltos se ordenan
  cada uno en su lista ("FOTOS · N" y "TEXTOS SUELTOS · N"), porque los
  textos se reparten parejo entre las fotos y su lugar entre ellas ya no
  importa. Bajo "TEXTOS SUELTOS", la ayuda "Se reparten parejo entre las
  fotos, en este orden." y en cada texto "va con la foto N".
- **Visor:** sin cambios (sigue mostrando una imagen por página).
- Estado: **aprobada** por Victor el 2026-12-29 (D109; las dos listas, D110, el mismo día).

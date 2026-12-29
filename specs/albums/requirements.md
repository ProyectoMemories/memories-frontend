# Álbumes en la app — requisitos

Estado: A1 **aprobada** por Victor el 2026-12-10, con las cuatro propuestas (Inicio vacío, "Sin fecha", límites de la fecha y colores de las categorías). A2 (etiquetas) **aprobada** por Victor el 2026-12-11. A2b (tope de 10) **aprobada** por Victor el 2026-12-11.

- Fuente: Lista de requisitos (RF-06; RNF-02), 01-decisiones (D60, D78, D93).
- Mockup: "Memories — Mockup v3", página "Recuerdos 4.0 Movil" (D50).
  Pantallas: "Inicio" (V4Inicio), "Nuevo álbum" (V4CrearAlbum), "Álbum:
  contenido" (V4Album), "Opciones del álbum" (V4OpcionesAlbum), "Editar
  álbum" (V4EditarAlbum), "Borrar álbum" (V4BorrarAlbum) y "Álbum borrado"
  (V4AlbumBorrado). En PC: "Web: inicio" (W4Inicio).
- Backend: `memories-backend/specs/albums` A1 (PR #40): `POST`, `GET`,
  `GET /{id}`, `PATCH /{id}` y `DELETE /{id}` en `/api/v1/albums`. Reglas:
  RN-03, RN-05, RN-20, RN-21, RN-22, RN-25, RN-26, RN-36, RN-63, RN-66.
- Entregas: las mismas del backend (A1 a A5). Esta spec detalla **A1 · Mis
  álbumes**; las demás se agregan cuando su backend esté listo.

Lo que el mockup muestra y **no** llega en A1 (se ve cuando llegue su
entrega): etiquetas (A2), miembros, "Compartidos conmigo" con dueño y el
ícono de miembros (A3), portada, fotos y contadores (A4), textos (A5), buscar
(RF-19), "Recuerdos" y "Generar recuerdo" (módulo `memories`) y el aviso anual
por correo (RF-14).

## HU-01 · Ver mis álbumes en Inicio (RF-06)

Como persona con sesión iniciada, quiero ver mis álbumes al entrar.

- **Dado** que tengo álbumes, **cuando** abro Inicio, **entonces** bajo el
  saludo y "Tus álbumes" veo "MIS ÁLBUMES" con una tarjeta tipo polaroid por
  álbum, del más nuevo al más antiguo: el color de la categoría con su nombre
  donde irá la portada, el nombre del álbum y, si tiene, su fecha ("12–16 mar
  2026" o "12 mar 2026").
- **Dado** álbumes de los que soy editor o lector (desde A3), **cuando** abro
  Inicio, **entonces** aparecen aparte, en "COMPARTIDOS CONMIGO", con mi rol
  ("Editor" o "Lector"). Sin ninguno, esa sección no se muestra.
- **Dado** más de 20 álbumes, **cuando** llego al final, **entonces** un
  botón "Cargar más" trae los siguientes, como en Administración.
- **Dado** que no tengo álbumes, **cuando** abro Inicio, **entonces** veo
  "Todavía no tienes álbumes." y un botón "Crear mi primer álbum".
  (aprobado: el mockup no tiene este caso)
- **Dado** que la lista está cargando, **cuando** abro Inicio, **entonces**
  veo un indicador de carga; **dado** que falla, "No pudimos cargar tus
  álbumes." con "Reintentar".
- **Dado** que cierro sesión y entro con otra cuenta, **cuando** veo Inicio,
  **entonces** solo veo los álbumes de la cuenta nueva (RNF-02).
- **Dado** PC (ancho de 720 px, como hoy), **cuando** abro Inicio,
  **entonces** las tarjetas van en 3 columnas en vez de 2.

## HU-02 · Crear un álbum (RF-06, RN-20, RN-22, RN-25)

- **Dado** el botón redondo "Álbum" de la barra inferior (o "Crear mi primer
  álbum"), **cuando** lo toco, **entonces** se abre "Nuevo álbum" (botón de
  cerrar arriba a la izquierda).
- **Dado** "Nuevo álbum", **cuando** lo veo, **entonces** tiene:
  - "NOMBRE DEL ÁLBUM";
  - "CATEGORÍA": chips Familia, Amigos, Pareja, Viajes, Celebraciones,
    Estudios, Trabajo, Personal y "+ Personalizada". Esta última muestra un
    campo "Nombre de la categoría" (hasta 50 caracteres, RN-63);
  - "FECHA · opcional": selector "Sin fecha · Un día · Rango"
    (aprobado: el mockup tiene solo "Un día · Rango"; "Sin fecha" deja
    claro que es opcional y permite quitarla al editar). "Un día" muestra un
    campo de fecha; "Rango", dos ("Desde" y "Hasta");
  - "DESCRIPCIÓN · opcional, máx. 500", de varias líneas;
  - el botón fijo abajo "Crear álbum".
- **Dado** datos válidos, **cuando** toco "Crear álbum", **entonces** entro al
  álbum nuevo y veo el aviso "Álbum creado".
- **Dado** el nombre vacío, ninguna categoría elegida, una personalizada vacía
  o un "Hasta" anterior al "Desde", **cuando** toco "Crear álbum",
  **entonces** el campo dice qué falta y no se envía nada. Los largos máximos
  (100, 50, 500) no dejan escribir más.
- **Dado** un nombre que ya usé (sin importar mayúsculas), **cuando** creo el
  álbum, **entonces** el campo del nombre dice "Ya tienes un álbum con ese
  nombre." (RN-21).
- **Dado** que se está guardando, **cuando** toco cerrar o "Crear álbum",
  **entonces** no hace nada hasta que responda.

## HU-03 · Ver un álbum (RF-06)

- **Dado** una tarjeta de Inicio, **cuando** la toco, **entonces** veo el
  álbum: botón de volver; chip de la categoría; el nombre (Fraunces, 30 px);
  "Eres dueño · 12–16 mar 2026" (o "Editor"/"Lector", y sin fecha si no
  tiene); y la descripción, si tiene.
- **Dado** A1, **cuando** veo el álbum, **entonces** donde irán las fotos dice
  "Pronto podrás subir fotos aquí." (llegan con A4).
- **Dado** un álbum que ya no existe o al que ya no tengo acceso (D60),
  **cuando** lo abro, **entonces** veo "Este álbum ya no está disponible." con
  "Volver a Inicio".

## HU-04 · Editar un álbum (RF-06, RN-05, D93)

- **Dado** que soy el dueño, **cuando** toco "⋯" (más opciones), **entonces**
  se abre la hoja "Opciones del álbum" con el nombre y dos filas: "Editar
  álbum" (subtítulo "Nombre, categoría, fecha y descripción") y "Borrar álbum"
  (en rojo, "Se borra todo su contenido"). "Miembros" llega con A3.
- **Dado** que soy editor o lector, **cuando** veo el álbum, **entonces** no
  aparece "⋯" (las opciones de A1 son solo del dueño, RN-05).
- **Dado** "Editar álbum", **cuando** lo abro, **entonces** veo el mismo
  formulario de "Nuevo álbum" con los datos del álbum y el botón "Guardar
  cambios".
- **Dado** cambios válidos, **cuando** guardo, **entonces** vuelvo al álbum
  con el aviso "Álbum actualizado", y Inicio también muestra lo nuevo. Se
  mandan solo los campos que cambiaron; quitar la descripción o la fecha las
  borra.
- **Dado** que no cambié nada, **cuando** guardo, **entonces** vuelvo sin
  llamar a la API.
- **Dado** las mismas reglas que al crear, **cuando** guardo, **entonces** se
  muestran los mismos mensajes.
- **Dado** que la API responde 403 `album_permission_denied` (me quitaron el
  rol de dueño en otro lado, cosa que hoy no pasa), **cuando** guardo,
  **entonces** veo "Solo el dueño puede cambiar este álbum."

## HU-05 · Borrar un álbum (RF-06, RN-26, D93)

- **Dado** "Borrar álbum", **cuando** lo toco, **entonces** se abre la hoja
  "¿Borrar “Nombre”?" con:
  - "Se borra todo lo que tiene." (en A1 el álbum todavía no tiene fotos;
    desde A4 dirá cuántas fotos, textos y recuerdos);
  - "No se puede deshacer.";
  - el campo "ESCRIBE EL NOMBRE DEL ÁLBUM PARA CONFIRMAR";
  - "Borrar álbum" (rojo) y "Cancelar".
- **Dado** el campo, **cuando** el nombre no coincide (sin importar
  mayúsculas ni espacios a los lados), **entonces** "Borrar álbum" está
  desactivado.
- **Dado** el nombre correcto, **cuando** toco "Borrar álbum", **entonces**
  vuelvo a Inicio, ya sin ese álbum, con el aviso "Álbum borrado".
- **Dado** que el álbum ya no existe (404), **cuando** lo borro, **entonces**
  también vuelvo a Inicio con "Álbum borrado": el resultado es el mismo.
- **Dado** un error, **cuando** lo borro, **entonces** la hoja sigue abierta
  con "No pudimos borrar el álbum. Inténtalo de nuevo." (sin conexión, el
  mensaje de conexión de siempre).

## Accesibilidad (RNF de accesibilidad, como en auth y users)

- Cada tarjeta se lee como un solo botón: "Viaje de promoción, Viajes, del 12
  al 16 de marzo de 2026".
- Los chips de categoría y el selector de fecha anuncian si están elegidos.
- Todo lo que se toca mide al menos 44 px.

---

# A2 · Etiquetas (RF-29)

- Fuente: Lista de requisitos (RF-29; RNF-02), 01-decisiones (D60, D93,
  D94), 05 (RN-05, RN-41, RN-72, RN-73, RN-74).
- Mockup: "Álbum: contenido" (V4Album) muestra `#promo2026 #cusco` junto al
  chip de la categoría; "Editar álbum" (V4EditarAlbum) tiene un campo de
  texto "ETIQUETAS · opcional".
- Backend: `memories-backend/specs/albums` A2 (PR #41):
  `POST /albums/{id}/tags`, `DELETE /albums/{id}/tags/{name}` y `tags`
  (`name`, `removable`) en el detalle del álbum.
- **Decidido por Victor (2026-12-11): las etiquetas se ponen y se quitan desde
  el álbum, no en el formulario.** El formulario de editar es solo del dueño
  (RN-05) y las etiquetas también las ponen los editores (RN-72); así hay un
  solo camino para todos y cada etiqueta se guarda al instante. Se aparta del
  mockup, que las pone en "Editar álbum".

Fuera de A2: buscar o filtrar por etiqueta (RF-19), etiquetas en las
tarjetas de Inicio (la lista no las trae) y sugerir etiquetas ya usadas.

## HU-06 · Ver las etiquetas de un álbum (RF-29)

- **Dado** un álbum con etiquetas, **cuando** lo abro, **entonces** veo cada
  una como `#cusco` junto al chip de la categoría, en orden alfabético.
- **Dado** un álbum sin etiquetas, **cuando** lo abro como lector,
  **entonces** solo veo la categoría.

## HU-07 · Poner una etiqueta (RF-29, RN-05, RN-41, RN-73)

- **Dado** que soy dueño o editor, **cuando** abro el álbum, **entonces**
  junto a las etiquetas veo "+ Etiqueta". Como lector no lo veo.
- **Dado** "+ Etiqueta", **cuando** lo toco, **entonces** se abre la hoja
  "Etiquetas" con un campo "Nueva etiqueta", el botón "Agregar", la ayuda
  "Letras, números y _, sin espacios. Hasta 50." y las etiquetas que ya
  tiene.
- **Dado** que escribo `#Cusco` y toco "Agregar" (o Enter), **entonces** se
  guarda como `cusco`, aparece en la hoja y en el álbum, el campo se vacía y
  la hoja sigue abierta para poner otra.
- **Dado** una etiqueta que el álbum ya tiene, **cuando** la agrego, **entonces**
  no se repite y no hay error.
- **Dado** un texto con espacios, guiones u otros signos, o de más de 50,
  **cuando** toco "Agregar", **entonces** el campo dice "Usa solo letras,
  números y _, sin espacios (hasta 50)." y no se guarda. Vacío: "Agregar"
  está desactivado.

## HU-08 · Quitar una etiqueta (RF-29, RN-72, RN-74)

- **Dado** la hoja "Etiquetas", **cuando** veo una etiqueta que puedo quitar
  (dueño: todas; editor: las que puso él; `removable` de la API),
  **entonces** tiene una × con la etiqueta "Quitar #cusco". Las demás no la
  tienen.
- **Dado** la ×, **cuando** la toco, **entonces** la etiqueta desaparece de la
  hoja y del álbum, sin pedir confirmación (se vuelve a poner en un paso).

## Errores de A2

- **Dado** que el álbum ya no existe o perdí el acceso (404, D60), **cuando**
  pongo o quito una etiqueta, **entonces** la hoja se cierra y el álbum
  muestra "Este álbum ya no está disponible.".
- **Dado** un 403 (mi rol cambió, D93), **entonces** la hoja dice "Tu rol en
  este álbum ya no permite cambiar esta etiqueta." y recargo el álbum.
- **Dado** que falla la conexión, **entonces** la hoja dice el mensaje de
  conexión de siempre y puedo volver a intentar; la etiqueta no cambia.

## Accesibilidad de A2

- Las etiquetas del álbum se leen juntas: "Etiquetas: cusco, promo2026".
- "+ Etiqueta" y cada × miden al menos 44 px.
- Al agregar o quitar, el lector de pantalla anuncia "Etiqueta agregada" o
  "Etiqueta quitada".

# A2b · Tope de 10 etiquetas (RF-29, RN-75, D95)

- Fuente: 01 (D95), 05 (RN-75, que reemplaza el "No hay máximo por álbum" de
  RN-53). Backend: `memories-backend/specs/albums` A2b (HU-09):
  `POST /albums/{id}/tags` responde 422 `too_many_tags` con 10 y una nueva.
- Fuera de A2b (D95): filtrar palabras malsonantes.

## HU-09 · No pasar de 10 etiquetas

- **Dado** un álbum con 10 etiquetas, **cuando** abro la hoja "Etiquetas",
  **entonces** el campo "Nueva etiqueta" se ve bloqueado (fondo apagado y
  candado, como el correo en Editar perfil), "Agregar" está desactivado y la
  ayuda dice "Ya tiene 10 etiquetas, el máximo. Quita una para poner otra.".
- **Dado** un álbum con menos de 10, **entonces** la ayuda es la de siempre
  ("Letras, números y _, sin espacios. Hasta 50.").
- **Dado** 10 etiquetas, **cuando** quito una, **entonces** el campo y
  "Agregar" vuelven a estar activos.
- **Dado** que otra persona llegó a 10 mientras yo escribía y la API responde
  422 `too_many_tags`, **entonces** el campo dice "Un álbum puede tener hasta
  10 etiquetas." y el álbum se recarga para mostrar las que tiene.

# A3 · Invitaciones (RF-07, RF-21, RN-28, RN-76 a RN-80, D96)

Estado: **aprobada** por Victor el 2026-12-11, con las cuatro propuestas.

- Fuente: Lista de requisitos (RF-07, RF-21), 01 (D60, D80, D93, D96), 05
  (RN-28, RN-76 a RN-80).
- Mockup "Recuerdos 4.0 Movil": "Opciones del álbum" (V4OpcionesAlbum),
  "Miembros" (V4Miembros), "Invitar al álbum" (V4Invitar), "Invitación
  enviada" (V4InvitacionEnviada) y "Aceptar invitación"
  (V4AceptarInvitacion).
- Backend: `memories-backend/specs/albums` A3 (HU-10 a HU-12, PR #43,
  fusionado).
- Queda para A3b (cuando su backend esté): la lista de miembros, cambiar el
  rol, sacar a alguien, salir del álbum y el dueño en "Compartidos conmigo".

## HU-10 · Invitar a alguien (RF-07, RF-21, RN-77, RN-80)

- **Dado** un álbum mío, **cuando** abro "⋯" → "Miembros", **entonces** veo
  la pantalla "Miembros" con mi fila (dueño), las "INVITACIONES PENDIENTES"
  y el botón fijo "Invitar al álbum". Editores y lectores no ven "⋯" (como
  hoy) y no llegan a esta pantalla.
- **Dado** "Invitar al álbum", **cuando** escribo un correo, elijo "Editor"
  (Sube y genera) o "Lector" (Solo ve) y toco "Enviar invitación",
  **entonces** vuelvo a "Miembros", aparece la invitación en la lista y un
  aviso dice "Invitación enviada · vence en 24 h".
- **Dado** un correo vacío o mal escrito, **entonces** el campo lo dice sin
  llamar a la API ("Escribe el correo de la persona." o "Escribe un correo
  válido.").
- **Dado** la respuesta de la API, **entonces** cada error se muestra en el
  campo del correo:
  - 409 `already_member`: "Esta persona ya es miembro del álbum."
  - 422 `cannot_invite_yourself`: "Ese es tu correo: ya eres el dueño."
  - 422 `album_full`: "Un álbum puede tener hasta 10 personas."
- **Dado** un 429, **entonces** el aviso de siempre con los segundos que
  faltan, como error general (no es de un campo, igual que en el resto de
  la app).
- **Dado** un correo que ya tiene una invitación pendiente, **cuando** lo
  invito otra vez, **entonces** la lista muestra solo la nueva (RN-77).

## HU-11 · Ver y anular invitaciones (RF-21)

- **Dado** "Miembros", **entonces** cada pendiente muestra el correo, el
  rol y cuánto falta para que venza ("Vence en 18 h", "Vence en menos de
  1 h"), de la más nueva a la más antigua. Sin pendientes, la sección no
  aparece.
- **Dado** una pendiente, **cuando** toco "Anular", **entonces** una hoja
  pregunta "¿Anular la invitación a ana@correo.com?" con "El enlace del
  correo deja de funcionar." y "Si cambias de idea, puedes volver a invitar
  a esa persona.", y los botones "Anular invitación" (rojo) y "Cancelar".
  Al confirmar, sale de la lista y un aviso dice "Invitación anulada".
  (Antes no pedía confirmar; Victor pidió el 2026-12-15 que sí, por ser una
  acción sensible.)
- **Dado** un álbum que ya no existe o dejó de ser mío, **entonces**
  "Miembros" muestra "Este álbum ya no está disponible." (404, D60).

## HU-12 · Abrir y aceptar una invitación (RF-07, RN-28, RN-76)

- **Dado** el enlace `/invitations?token=…` y una sesión abierta,
  **entonces** veo "Abriste una invitación", "Victor Vergara te invitó a su
  álbum", el nombre del álbum, el rol con lo que permite y cuánto falta para
  que venza. Botón "Aceptar invitación".
- **Cuando** acepto, **entonces** voy al álbum con mi rol y un aviso dice
  "Ya eres parte de Viaje a Cusco". El álbum aparece en "COMPARTIDOS
  CONMIGO".
- **Dado** el enlace sin sesión, **entonces** veo el chip "Abriste una
  invitación", el título "Te invitaron a un álbum" y "Entra con la cuenta de
  ese correo para verla", con "Iniciar sesión" y "No
  tengo cuenta: crearla". Al iniciar sesión vuelvo a la invitación.
- **Dado** un enlace vencido (400 `invitation_expired`), **entonces** veo
  "La invitación venció", "Pídele a quien te invitó que te envíe otra." e
  "Ir a Inicio".
- **Dado** un enlace usado, anulado o que no existe (404
  `invitation_not_found`), **entonces** veo "Esta invitación ya no sirve."
  e "Ir a Inicio".
- **Dado** que entré con otra cuenta (403
  `invitation_for_another_account`), **entonces** veo "Esta invitación es
  para otro correo. Entra con la cuenta a la que llegó." y "Cerrar sesión";
  no aparece el álbum.
- **Dado** un enlace sin `token`, **entonces** veo "Esta invitación ya no
  sirve.".
- **Dado** que ya era miembro, **cuando** acepto, **entonces** voy al álbum
  con el rol que ya tenía (la API lo decide).

## Accesibilidad de A3

- Las pendientes se leen como una sola frase: "diego@correo.com, editor,
  vence en 18 horas"; "Anular" dice a quién: "Anular la invitación a
  diego@correo.com".
- El selector de rol es el `AppSegmented` de siempre, con 44 px o más.
- Los mensajes de error y de estado se anuncian (`liveRegion`), como en el
  resto de la app.

## Propuestas de A3 (para que Victor decida)

- **P1 · Sin el correo de los miembros.** El mockup muestra el correo debajo
  de cada miembro; RN-78 dice que nunca se muestra. Se usa el @usuario, como
  en Perfil. (Aplica a la lista de miembros de A3b; en A3 solo está tu fila.)
- **P2 · Crear cuenta desde una invitación.** El registro pasa por verificar
  el correo, que abre otra pestaña: llevar la invitación por todo ese camino
  es frágil. Propuesta: "No tengo cuenta: crearla" lleva al registro y la
  pantalla de "Revisa tu correo" agrega "Después de verificar, abre otra vez
  el enlace de la invitación." Iniciar sesión sí vuelve solo a la
  invitación.
- **P3 · El token se queda en la barra.** Como en verificar correo y
  recuperar contraseña: la invitación solo la acepta la cuenta de ese
  correo (RN-76), así que verla en el historial no le sirve a otra persona,
  y la app no carga nada de otros sitios que pueda recibir la dirección.
  Quitarlo haría que recargar la página la pierda.
- **P4 · Polaroid sin categoría.** La vista previa de la API no trae la
  categoría: la tarjeta del mockup usa el color de "personalizada" y el
  nombre del álbum, sin el nombre de la categoría.

# A3b · Miembros (RF-07, RF-27, RF-32, RN-27, RN-69, RN-70, RN-78, D96)

Estado: **aprobada** por Victor el 2026-12-15, con la mejor versión de cada
propuesta (abajo, "Decisión").

- Fuente: Lista de requisitos (RF-07, RF-27, RF-32), 01 (D60, D93, D96), 05
  (RN-03, RN-05, RN-27, RN-69, RN-70, RN-78, RN-80).
- Mockup "Recuerdos 4.0 Movil": "Miembros" (V4Miembros), ya medido en
  design §10.3. "Inicio" (V4Inicio) para "COMPARTIDOS CONMIGO".
- Backend: `memories-backend/specs/albums` A3b (HU-13 a HU-16, PR #44,
  fusionado). `GET /api/v1/albums` trae ahora `owner` en cada álbum.

## HU-13 · Ver los miembros (RF-07, RN-78)

- **Dado** un álbum en el que soy dueño, editor o lector, **cuando** toco el
  ícono de personas de la barra del álbum, **entonces** veo "Miembros": el
  dueño primero y después los demás por nombre. Cada fila: círculo, nombre y
  apellido ("(tú)" en la mía), @usuario debajo y el rol a la derecha
  ("Dueño", "Editor", "Lector"). Nunca el correo (P1 de A3).
- **Dado** que soy el dueño, **entonces** también veo las "INVITACIONES
  PENDIENTES" y "Invitar al álbum", como en A3. Editores y lectores no los
  ven (la API se los niega).
- **Dado** que el álbum ya no existe o ya no soy miembro, **entonces** veo
  "Este álbum ya no está disponible." (404, D60).
- **Dado** "COMPARTIDOS CONMIGO" en Inicio, **entonces** cada tarjeta dice
  de quién es y mi rol: "De Ana Ríos · Editor".

## HU-14 · Cambiar el rol (RF-27, RN-69)

- **Dado** que soy el dueño, **cuando** toco la fila de un miembro,
  **entonces** se abre una hoja con su nombre, "Hacer lector" (si es editor)
  o "Hacer editor" (si es lector) y "Sacar del álbum".
- **Cuando** toco "Hacer lector", **entonces** la fila muestra el rol nuevo
  y un aviso dice "Ana Ríos ahora es Lector.". Sin confirmación: se deshace
  con otro toque.
- **Dado** que esa persona ya no era miembro (404 `member_not_found`),
  **entonces** la lista se recarga y el aviso dice "Esa persona ya no es
  miembro del álbum.".
- La fila del dueño no se toca.

## HU-15 · Sacar a alguien (RF-27, RN-27)

- **Dado** la hoja de un miembro, **cuando** toco "Sacar del álbum",
  **entonces** pide confirmar: "¿Sacar a Ana Ríos del álbum?", "Perderá el
  acceso al álbum. Lo que subió se queda.", con "Sacar del álbum" (rojo) y
  "Cancelar".
- **Cuando** confirmo, **entonces** sale de la lista y un aviso dice
  "Sacaste a Ana Ríos del álbum.".

## HU-16 · Salir del álbum (RF-32, RN-70)

- **Dado** que soy editor o lector, **cuando** abro "Miembros", **entonces**
  abajo está "Salir del álbum" (en lugar de "Invitar al álbum").
- **Cuando** lo toco, **entonces** pide confirmar: "¿Salir de “Viaje a
  Cusco”?" (con comillas, como "Borrar álbum"), "Perderás el acceso al
  álbum." y "Lo que subiste se queda; si quieres borrar algo, hazlo antes de
  salir.", con "Salir del álbum" (rojo)
  y "Cancelar".
- **Cuando** confirmo, **entonces** vuelvo a Inicio, el álbum ya no está y
  un aviso dice "Saliste de Viaje a Cusco.". Al dueño le llega un correo
  (lo manda la API).
- El dueño no ve "Salir del álbum" (RN-70: puede borrarlo).

## Accesibilidad de A3b

- Cada fila se lee como una frase: "Ana Ríos, arroba ana.rios, Editor"; si
  se puede tocar, como botón con la pista "Cambiar el rol o sacar".
- El ícono de miembros de la barra dice "Miembros del álbum"; mide 46 px,
  como "Volver".
- Las hojas y los avisos usan los componentes de siempre (`liveRegion`).

## Propuestas de A3b (para que Victor decida)

- **P1 · Entrar a "Miembros" desde la barra del álbum.** Hoy solo el dueño
  llega, por "⋯". Editores y lectores necesitan ver la lista y salir: un
  ícono de personas junto a "⋯", para todos. El dueño mantiene también la
  fila "Miembros" en "⋯" (subtítulo "Invitar, cambiar rol o sacar", como el
  mockup).
- **P2 · Cambiar el rol y sacar desde una hoja al tocar la fila.** El mockup
  no muestra cómo se hace. Una hoja con las dos acciones deja la fila
  limpia; sacar pide confirmar porque no se deshace, cambiar el rol no.
- **P3 · Tope visible.** Ahora la app sabe cuántas personas hay (dueño,
  miembros y pendientes). Con 10, "Invitar al álbum" se desactiva y debajo
  dice "El álbum ya tiene 10 personas. Anula una invitación o saca a
  alguien para invitar a otra." (RN-80). El 422 `album_full` sigue
  manejado por si otra sesión llena el álbum.
- **P4 · "De Ana Ríos · Editor" en "COMPARTIDOS CONMIGO".** El mockup solo
  muestra el rol; con el dueño se sabe de quién es cada álbum compartido.

**Decisión (2026-12-15):** Victor pidió la mejor versión de cada una.

- P1: el ícono va en la barra para los tres roles. "Salir del álbum" se
  queda dentro de "Miembros", junto a la lista, para no tocarlo por error.
- P2: la hoja se abre al tocar la fila, y las filas que se pueden tocar
  muestran "›" a la derecha para que se note.
- P3: además del botón desactivado con 10, el dueño ve "PERSONAS · 3 DE 10"
  sobre la lista. Editores y lectores ven solo "PERSONAS".
- P4: "De Ana Ríos · Editor" en una línea; si no cabe, se corta con "…" y
  el lector de pantalla dice el nombre completo.

# A4a · Fotos y portada (RF-11, RF-06, RN-23, RN-24, RN-37 a RN-39, RN-54, RN-81, D97, D98)

Estado: **aprobada** por Victor el 2026-12-15, con P1 a P6 como se proponen
abajo.

- Fuente: Lista de requisitos (RF-11; la portada de RF-06), 01 (D59, D60,
  D93, D97, D98), 05 (RN-05, RN-15, RN-23, RN-24, RN-37 a RN-39, RN-54,
  RN-55, RN-58, RN-62, RN-81).
- Mockup "Recuerdos 4.0 Movil": "Álbum: contenido" (V4Album, V4AlbumEditor,
  V4AlbumLector), "Subir fotos" (V4SubirFotos), "Fotos subidas"
  (V4FotosSubidas), "Foto" (V4Foto), "Borrar foto" (V4BorrarFoto), "Editar
  álbum" (V4EditarAlbum, fila de la portada). En PC: "Web: álbum" (W4Album).
  Medido en design §12.
- Backend: `memories-backend/specs/albums` A4a (HU-17 a HU-21, PR #45,
  fusionado).
- Lo que el mockup muestra y **no** llega en A4a: lugar y mapa (A4b),
  "Descargar" (A4c), descripción de la foto, "Escribir" y textos sueltos
  (A5), los íconos de texto y lugar en la cuadrícula (A4b y A5), "Generar
  recuerdo" (módulo `memories`). La fecha **no** se lee de la foto: leer EXIF
  está fuera del MVP (D59, RF-33).

## HU-17 · Subir fotos (RF-11, RN-37 a RN-39, RN-55, RN-62, RN-81)

- **Dado** que soy dueño o editor, **cuando** toco "Subir fotos",
  **entonces** se abre la galería del teléfono (o el selector de archivos
  en PC) y puedo elegir varias fotos, hasta 20 por vez ("Puedes subir
  hasta 20 fotos por vez." si elijo más; se quedan las 20 primeras).
- **Cuando** las elijo, **entonces** veo "Subir fotos": la tira de
  miniaturas (la elegida resaltada y un "+" para agregar más), "FOTO 1 DE 3"
  y "FECHA DE LA FOTO" con día, mes y año. Mes y año son obligatorios; el
  día es opcional ("Sin día"). Debajo: "Mes y año son obligatorios; el día
  es opcional."
- La fecha empieza con el mes y año de inicio del álbum, o con el mes
  actual si el álbum no tiene fecha (P3). No se puede elegir una fecha
  futura.
- "Usar esta fecha en las N fotos" (marcado por defecto) copia la fecha a
  todas; si lo desmarco, cada foto tiene la suya y se elige tocando su
  miniatura.
- Puedo quitar una foto de la tira antes de subir (✕ en la miniatura
  elegida).
- **Cuando** toco "Subir 3 fotos", **entonces** se suben de a una (RN-39);
  el botón dice "Subiendo 2 de 3…" y la pantalla no se puede cerrar por
  error (pide confirmar "¿Dejar de subir? Las que ya subiste se quedan.").
- **Dado** que todas se suben, **entonces** vuelvo al álbum, las fotos ya
  están en la cuadrícula y un aviso dice "3 fotos subidas al álbum" ("1 foto
  subida al álbum" si es una).
- **Dado** que alguna falla, **entonces** me quedo en "Subir fotos" solo
  con las que fallaron, cada una con su motivo, y el aviso dice "Se
  subieron 2 de 3 fotos." Motivos:
  - 413 `photo_too_large`: "Pesa más de 5 MB."
  - 422 `unsupported_photo_type`: "No es JPEG, PNG ni WebP."
  - 422 `invalid_photo_date`: "Elige una fecha válida que no esté en el
    futuro."
  - 503 o sin conexión: "No se pudo subir. Intenta de nuevo."
  El botón pasa a "Reintentar 1 foto".
- 403 (me pasaron a lector) o 404 (ya no estoy en el álbum): se detiene,
  vuelvo al álbum y veo el mensaje de siempre ("Solo el dueño y los
  editores pueden subir fotos." o "Este álbum ya no está disponible.").
- Antes de subir, la app achica las fotos muy grandes (P2), así una foto
  normal del teléfono no choca con el límite de 5 MB.

## HU-18 · Ver las fotos (RF-11)

En el álbum:

- **Dado** un álbum al que tengo acceso (cualquier rol), **cuando** lo abro,
  **entonces** bajo el encabezado veo "FOTOS" y una cuadrícula de
  miniaturas de 3 columnas, de la fecha más reciente a la más antigua, de a
  30 con "Cargar más".
- Mientras una miniatura llega, se ve un recuadro del color del álbum; si
  falla, un ícono de imagen rota (la foto se puede seguir abriendo).
- **Dado** que el álbum no tiene fotos, **entonces** veo "Todavía no hay
  fotos." y, si soy dueño o editor, "Sube la primera con «Subir fotos».".
- **Dado** que soy lector, **entonces** arriba veo la tarjeta "Como lector
  puedes ver el álbum y sus fotos. No puedes subir ni borrar." y no veo
  "Subir fotos".
- Sin conexión o error: `RetryMessage` en el lugar de la cuadrícula; el
  encabezado sigue visible.

Una foto:

- **Cuando** toco una miniatura, **entonces** se abre "Foto": la foto
  completa arriba, sin recortar, sobre fondo oscuro; puedo pasar a la
  anterior o la siguiente deslizando (en PC también con flechas y el
  teclado).
- Debajo: la fecha ("12 DE MARZO DE 2026" si se conoce el día; "MARZO DE
  2026" si no, RN-81) y "Subida por Ana Ríos", "Subida por ti" o "Subida
  por una cuenta eliminada" (RN-15).
- Si puedo borrarla (dueño, o editor que la subió; RN-54), veo "Borrar".
  Si soy el dueño, veo "Usar como portada" o, si ya lo es, "Es la portada"
  (desactivado).
- Pellizcar o doble toque acerca la foto.

## HU-19 · Borrar una foto (RF-11, RN-54, RN-24, RN-58)

- **Cuando** toco "Borrar", **entonces** una hoja pregunta "¿Borrar esta
  foto del álbum?" con la miniatura y "Los recuerdos que ya la usan no
  cambian." y "No se puede deshacer."; si es la portada, también "Es la
  portada: el álbum quedará sin portada." Botones "Borrar foto" (rojo) y
  "Cancelar".
- **Cuando** confirmo, **entonces** vuelvo al álbum, la foto ya no está y
  un aviso dice "Foto borrada.". Si era la portada, Inicio ya no la muestra.
- 404 (alguien ya la borró): igual que borrada. 403: "Solo puedes borrar
  las fotos que subiste.".

## HU-20 · Elegir la portada (RN-23, RN-24, RF-06)

- **Dado** que soy el dueño, **cuando** abro "⋯", **entonces** veo la fila
  "Portada" con "Elegir, subir o quitar" (P4). Al tocarla, una hoja con la
  portada de ahora (o "Sin portada") y:
  - "Elegir una foto del álbum": abre la cuadrícula; tocar una la deja de
    portada.
  - "Subir una imagen": abre la galería; la imagen queda de portada y no
    aparece entre las fotos (RN-23).
  - "Quitar portada" (rojo, solo si hay): sin confirmar, se puede volver a
    poner.
- También desde "Foto" con "Usar como portada" (HU-18).
- Cada cambio muestra un aviso: "Portada actualizada." o "Portada
  quitada.". Errores de la imagen subida: los mismos de HU-17.
- Editores y lectores no ven la fila ni el botón (la API les da 403).

En Inicio:

- **Dado** un álbum con portada, **entonces** su tarjeta en Inicio muestra
  la imagen en lugar del color de la categoría, recortada para llenar el
  recuadro, con el nombre de la categoría encima sobre una sombra que lo
  hace legible.
- Sin portada, la tarjeta queda como hoy (color de la categoría).
- Mientras la imagen llega o si falla, se ve el color de la categoría.

## Accesibilidad de A4a

- Cada miniatura se lee "Foto del 12 de marzo de 2026, 4 de 30" (o "Foto
  de marzo de 2026…") y es un botón con la pista "Abrir" ("Elegir de
  portada" en "Elegir portada"). La posición solo se dice cuando ya están
  todas cargadas: la API no da el total (P5).
- Las ruedas de fecha se leen con su nombre y su valor: "Día, sin día",
  "Mes, marzo", "Año, 2026".
- "Subiendo 2 de 3…" y los avisos se anuncian (`liveRegion`).
- En "Foto", las flechas dicen "Foto anterior" y "Foto siguiente"; todos los
  botones miden al menos 44 px.

## Propuestas de A4a (aprobadas el 2026-12-15)

- **P1 · Elegir fotos con `image_picker`.** Es el paquete oficial del
  equipo de Flutter (flutter.dev), funciona en Android y web con el mismo
  código y no usa `dart:io`. Se fija una versión publicada hace dos semanas
  o más, como el resto (D79). Es la única dependencia nueva.
- **P2 · Achicar antes de subir.** Las fotos de teléfono suelen pesar 3 a
  8 MB y el límite es 5 MB (RN-38). La app pide a `image_picker` un lado
  largo de hasta 3840 px (4K) con calidad JPEG 90: se ve igual en pantalla y
  casi siempre queda entre 1 y 3 MB. De paso no viajan los datos de
  ubicación escondidos en la foto (privacidad por defecto). Si aun así pasa
  de 5 MB, se ve el motivo de HU-17. Registrada en el 05 como RN-82, que
  reemplaza la compresión de RN-38 (2048 px, cerca de 1 MB).
- **P3 · Fecha inicial.** Sin EXIF (D59), la app no sabe cuándo se tomó.
  Empezar con el mes y año del álbum ahorra elegirla en el caso común (un
  viaje, una fiesta); sin fecha del álbum, el mes actual.
- **P4 · La portada en "⋯" y en "Foto", no en "Editar álbum".** El mockup
  la pone en el formulario, pero ese formulario guarda todo junto con
  "Guardar cambios" y la portada se aplica al momento (otra llamada a la
  API). Mezclar las dos confunde: "¿ya se guardó?". En "⋯" y en "Foto" el
  cambio es inmediato y se confirma con un aviso.
- **P5 · "FOTOS" sin número.** El mockup dice "38 FOTOS", pero la API no da
  el total (llega de a 30). Mostrar "30" cuando hay más sería falso. Se deja
  "FOTOS"; si se quiere el número, es un cambio chico en el backend
  (`photo_count` en el álbum) para otra entrega.
- **P6 · "Foto" sin "5 / 38".** Por lo mismo, en "Foto" no hay contador;
  se pasa de una a otra deslizando y, al llegar a la última cargada, se
  piden las 30 siguientes.

# A4b · Lugar de las fotos y cambiar la fecha (RF-18, RF-11, RN-34, RN-35, RN-55, RN-81, RN-83, RN-84, D59, D64, D99)

Estado: **aprobada** por Victor el 2026-12-17, con P1 a P6 como se proponen
abajo.

- Fuente: Lista de requisitos (RF-18; la parte de RF-11 que faltaba: cambiar
  la fecha después de subir), 01 (D59, D60, D64, D99), 05 (RN-05, RN-15,
  RN-34, RN-35, RN-55, RN-58, RN-62, RN-81, RN-83, RN-84).
- Mockup "Recuerdos 4.0 Movil": "Subir fotos" (V4SubirFotos, tarjeta
  "LUGAR"), "Lugar de la foto" (V4CambiarLugar), "Foto" (V4Foto, tarjeta del
  mapa) y "Álbum: contenido" (V4Album, insignia de lugar en la cuadrícula).
  No hay pantalla para cambiar la fecha y el lugar de una foto ya subida: se
  propone en P3. Medido en design §14.
- Backend: `memories-backend/specs/albums` A4b (sus HU-22 a HU-25, P1 a P5,
  PR #46, fusionado). Lo decidido allí manda aquí: la API busca en
  OpenStreetMap (la app no habla con Nominatim), el mapa lo dibuja la app con
  `flutter_map` y teselas de `tile.openstreetmap.org` (D99), y el nombre
  guardado es el nombre corto con la región ("Machu Picchu, Cusco").
- Fuera de A4b: un mapa con todas las fotos del álbum, buscar álbumes por
  lugar (RF-19), leer el lugar de la foto (D59, RF-33: la app nunca pone un
  lugar que la persona no eligió), "Descargar" (A4c) y la descripción (A5).

## HU-21 · Ponerle lugar a las fotos al subirlas (RF-18, RN-55, RN-84)

- **Dado** que estoy en "Subir fotos", **entonces** bajo la fecha veo
  "LUGAR · OPCIONAL" con la caja "Agregar lugar" (ícono de pin).
- **Cuando** la toco, **entonces** se abre "Lugar de la foto" (HU-23); al
  volver con un lugar, la caja pasa a una tarjeta con un mapa pequeño con el
  pin, el nombre ("Machu Picchu, Cusco"), "Cambiar" y una ✕ "Quitar lugar".
- La casilla de abajo pasa a decir "Usar esta fecha y lugar en las 3 fotos":
  marcada, el lugar elegido va a todas, como la fecha; desmarcada, cada foto
  tiene el suyo y se elige tocando su miniatura.
- Sin lugar, las fotos se suben igual (RN-55).
- **Dado** que la API rechaza el lugar (422 `invalid_location`), **entonces**
  esa foto se queda en la tira con el motivo "Elige otro lugar para esta
  foto." y las demás siguen como en HU-17.

## HU-22 · Ver el lugar de una foto (RF-18, RN-34)

- **Dado** una foto con lugar, **cuando** la abro en "Foto", **entonces**
  bajo la fecha y "Subida por…" veo una tarjeta con un mapa de
  OpenStreetMap centrado en el punto, con el pin, la atribución "©
  colaboradores de OpenStreetMap" y, debajo, el pin y el nombre.
- El mapa de "Foto" no se mueve ni se acerca (es una vista del punto); no
  hay mapa del álbum.
- Sin lugar, no hay tarjeta.
- En la cuadrícula del álbum, una foto con lugar lleva una insignia redonda
  con el pin abajo a la derecha, y el lector dice "con lugar guardado". Sin
  leyenda junto a "FOTOS" (el mockup la tenía; se quitó a pedido de Victor
  el 2026-12-17 porque no se entendía).
- Si el mapa no carga (sin conexión o el servidor de teselas no responde),
  se ve el fondo del mapa con el pin y el nombre igual: el lugar nunca se
  pierde por el mapa.

## HU-23 · Elegir un lugar (RF-18, RN-35)

Pantalla "Lugar de la foto", desde "Subir fotos" o desde "Cambiar fecha y
lugar":

- Arriba, el campo "Buscar un lugar" y, debajo, el mapa; abajo, "Usar este
  lugar" (desactivado hasta tener un lugar con nombre).
- **Cuando** escribo al menos 2 letras y toco "Buscar" (o Enter),
  **entonces** veo hasta 5 resultados, cada uno con su nombre ("Machu
  Picchu") y su detalle ("Aguas Calientes, Cusco, Perú"). No se busca
  mientras escribo: la política del buscador prohíbe autocompletar (D99).
- Con menos de 2 letras: "Escribe al menos 2 letras.".
- Sin resultados: "No encontramos ese lugar. Prueba con otro nombre o toca
  el mapa.".
- **Cuando** toco un resultado, **entonces** queda marcado (✓), el mapa va
  a ese punto con el pin y se activa "Usar este lugar".
- **Cuando** toco el mapa, **entonces** el pin va a ese punto, se ve
  "Buscando el nombre…" y luego el lugar con su nombre, ya marcado. Si ahí
  no hay nada con nombre (404 `place_not_found`), veo "Lugar sin nombre" y
  "Toca otro punto o busca el lugar." y no se puede usar (RN-35: el lugar
  siempre tiene nombre).
- Bajo la lista: "También puedes tocar el mapa para marcar el punto.". La
  atribución que pide OpenStreetMap ya está en el mapa (P6); no se repite
  (pedido de Victor, 2026-12-17).
- **Cuando** toco "Usar este lugar", **entonces** vuelvo a la pantalla de
  antes con ese lugar. Volver sin tocarlo no cambia nada.
- Si la foto ya tenía lugar, la pantalla empieza con ese lugar marcado y el
  mapa en su punto.
- Errores (el resto de la pantalla sigue andando):
  - 429 `too_many_place_searches`: "Espera un momento antes de buscar otra
    vez.";
  - 503 `place_search_unavailable`, o sin conexión: "No pudimos buscar
    lugares ahora. Intenta de nuevo o marca el punto en el mapa." (al
    tocar el mapa, el mismo texto bajo "Lugar sin nombre").

## HU-24 · Cambiar la fecha y el lugar de una foto (RF-11, RF-18, RN-83, D64)

- **Dado** una foto que subí, o cualquier foto si soy el dueño (RN-83, la
  misma regla que para borrarla), **entonces** en "Foto" veo "Editar".
  Editores con fotos de otros y lectores no lo ven (la API les da 403).
- **Cuando** lo toco, **entonces** una hoja "Editar foto" muestra la fecha
  (la misma caja y ruedas de "Subir fotos") y el lugar (la misma caja o
  tarjeta, con "Cambiar" y "Quitar lugar"), y los botones "Guardar cambios"
  y "Cancelar".
- "Guardar cambios" se activa solo si algo cambió y manda solo lo que
  cambió. **Cuando** se guarda, **entonces** la hoja se cierra, "Foto" ya
  muestra la fecha y el lugar nuevos y un aviso dice "Foto actualizada.".
- Cambiar la fecha puede mover la foto en la cuadrícula (se ordena por
  fecha); "Foto" se queda en la misma foto.
- Quitar el lugar y guardar deja la foto sin lugar.
- Errores (la hoja queda abierta con el mensaje, salvo el 404):
  - 403: "Solo puedes cambiar las fotos que subiste.";
  - 404 (alguien la borró): la hoja se cierra, aviso "Esa foto ya no está
    en el álbum." y se recarga la lista;
  - 422 `invalid_photo_date`: "Elige una fecha válida que no esté en el
    futuro."; 422 `invalid_location`: "Elige otro lugar.";
  - sin conexión: el mensaje de red de siempre.
- Los recuerdos ya generados no cambian (RN-58).

## Accesibilidad de A4b

- El mapa de "Foto" se lee "Mapa de Machu Picchu, Cusco" y no recibe el
  foco; la atribución se lee.
- Tocar el mapa no es la única forma de elegir: el buscador hace todo lo
  mismo con teclado y lector de pantalla.
- Cada resultado es un botón que se lee "Machu Picchu, Aguas Calientes,
  Cusco, Perú" y, si está marcado, "elegido". "Buscando…", "Buscando el
  nombre…", los errores y los resultados ("5 lugares encontrados") se
  anuncian (`liveRegion`).
- La insignia de la cuadrícula suma ", con lugar guardado" a la lectura de
  la miniatura ("Foto del 12 de marzo de 2026, con lugar guardado").
- "Quitar lugar" tiene su nombre (no solo la ✕); todos los botones miden al
  menos 44 px.

## Propuestas de A4b (aprobadas el 2026-12-17)

- **P1 · `flutter_map` 8.4.0 y `latlong2` 0.10.1.** Lo decidido en D99 (P3
  del backend). `flutter_map` es el paquete de mapas más usado de Flutter,
  funciona igual en Android y web, no pide una clave ni una cuenta y no usa
  `dart:io` en web. 8.4.0 salió el 2026-12-01 (más de 2 semanas) y pide
  Flutter 3.41 o más (tenemos 3.47.9). `latlong2` es el tipo de coordenadas
  que usa su API; solo lo ven las vistas. Sus dependencias (por ejemplo
  `proj4dart`, `dart_earcut`) quedan fijadas en `pubspec.lock`.
- **P2 · Nombre guardado.** La API da `name` ("Machu Picchu") y `detail`
  ("Aguas Calientes, Cusco, Perú": localidad, región y país). La app guarda
  el nombre y el tramo antes del país ("Machu Picchu, Cusco"); si el detalle
  tiene un solo tramo, ese ("Lima, Perú"); sin detalle, solo el nombre.
  Hasta 150 caracteres (P5 del backend, RN-84).
- **P3 · "Editar" en "Foto", con una hoja.** El mockup no tiene esta
  pantalla. Se propone un botón "Editar" (ícono de lápiz) junto a "Borrar",
  para las mismas personas, que abre la hoja "Editar foto" con la fecha y el
  lugar y "Guardar cambios", como "Editar álbum". Con tres botones (dueño),
  van "Editar" y "Borrar" en una fila y "Usar como portada" a todo el ancho
  debajo.
- **P4 · "Lugar de la foto" como pantalla sin dirección propia.** Es un
  selector, como la galería: se abre encima y devuelve el lugar. No tiene
  ruta en la barra de direcciones (en web, recargar en ella no tiene sentido
  porque no sabría a qué foto volver); se abre con
  `Navigator.push` como pantalla completa.
- **P5 · Mapa pequeño también en "Subir fotos".** Como el mockup (80 px), en
  la tarjeta del lugar elegido, para confirmar que el punto es el correcto
  antes de subir. Es fijo, como el de "Foto". Victor dijo que no haya mapa
  del álbum; este no lo es. Si prefieres solo el nombre en "Subir fotos",
  se quita sin tocar lo demás.
- **P6 · Atribución sin enlace.** OpenStreetMap pide la atribución visible
  y, donde se pueda, un enlace a su página de derechos. Abrir un enlace
  necesita otra dependencia (`url_launcher`); por ahora va solo el texto,
  como el mockup, y el enlace queda en "Pendientes para el lanzamiento"
  junto al proveedor de teselas.

# A4d · Fecha flexible de las fotos (RF-11, RF-33, RN-55, RN-62, RN-83, RN-85, RN-86, D59, D101, D102)

Estado: **aprobada** por Victor el 2026-12-17, con P1 a P5 como se proponen.

- Fuente:
  - Lista de requisitos: RF-11 (la fecha pide como mínimo el año) y RF-33, que entra al MVP solo para la fecha.
  - 01: D59, D101 y D102.
  - 05: RN-55, RN-62, RN-83 y RN-85 (reemplaza a RN-81), y RN-86 (la API guarda la foto sin los datos de la cámara).
- Backend: `memories-backend/specs/albums` A4d (sus HU-26 a HU-29 y P1 a P5; PR #47, **fusionado**). Lo decidido allí manda aquí:
  - `PhotoResponse` trae `date_precision` (`year`, `month` o `day`) en lugar de `day_known`;
  - subir pide `year` y acepta `month` y `day`;
  - el `PATCH` manda la fecha completa.
- **Urgente:** el backend ya está en `main`, así que la app de `main` no puede leer las fotos (espera `day_known`) hasta que entre este PR.
- Mockup: no tiene "Desde la foto", "Sin mes" ni la casilla dividida. Se usan los componentes que ya existen (design §15).
- Fuera de A4d:
  - leer el lugar de la foto: la app nunca lee el GPS (D59, D101);
  - el calendario (RF-13);
  - "Descargar" (A4c);
  - el texto de la foto (A5).

## HU-25 · La fecha sale de la foto (RF-33, D101)

- **Dado** que elijo fotos en "Subir fotos", **cuando** una trae su fecha de toma (EXIF), **entonces** esa foto empieza con ese día, mes y año, y bajo la fecha dice "Desde la foto".
- Una foto que no la trae (captura de pantalla, imagen de internet, PNG) empieza como hasta ahora: con el mes de inicio del álbum, o el mes actual si el álbum no tiene fecha o la suya todavía no llega (D102).
- **Cuando** cambio la fecha a mano, **entonces** "Desde la foto" desaparece.
- Una fecha de la foto que está en el futuro o es anterior a 1900 (reloj de la cámara mal puesto) no se usa: la foto empieza como si no trajera fecha.
- La app lee solo la fecha. No lee ni guarda la ubicación ni otros datos de la cámara. El archivo que se sube puede traerlos, pero la API los quita al guardarlo (RN-86).
- Igual en Android y en PC (P2).

## HU-26 · Elegir solo el año, o mes y año (RF-11, RN-85, D102)

- **Dado** que abro "Fecha de la foto" (al subir o en "Editar foto"), **entonces** la rueda del mes empieza con "Sin mes" y la del día con "Sin día".
- Con "Sin mes", el día queda en "Sin día" y no se puede mover.
- La vista previa dice "2024", "marzo de 2024" o "12 de marzo de 2024".
- El año siempre va (D102): no hay "Sin año" ni "Sin fecha".
- Bajo la fecha, en "Subir fotos": "El año es obligatorio; el mes y el día, opcionales." (o "Desde la foto", HU-25).
- No se puede elegir una fecha futura. Con el año actual y "Sin mes" sí se puede ("2026").

## HU-27 · Una casilla para la fecha y otra para el lugar (D101)

- **Dado** que subo 2 o más fotos, **entonces** abajo veo dos casillas: "Usar esta fecha en las N fotos" y "Usar este lugar en las N fotos". Antes era una sola: "Usar esta fecha y lugar en las N fotos".
- La del lugar empieza marcada, como hasta ahora.
- La de la fecha empieza **desmarcada si alguna foto trajo su fecha**, para no pisarla, y marcada si ninguna la trajo.
- Marcada, la fecha de la foto que se ve pasa a todas, y cambiarla las cambia a todas. Desmarcada, cada foto tiene la suya.
- Al marcarla, las fechas leídas de las fotos se reemplazan, porque es lo que pedí.
- Al sumar fotos con "+", cada una que trae fecha usa la suya. Las demás toman la fecha de la foto que se ve si la casilla está marcada, o la fecha inicial (HU-25) si no.

## HU-28 · Ver fechas de distinto nivel (RF-11, RN-85)

- **Dado** un álbum con fotos de solo año, de mes y año, y completas, **entonces**:
  - la cuadrícula se lee "Foto de 2024", "Foto de marzo de 2024" o "Foto del 12 de marzo de 2024";
  - "Foto" muestra "2024", "MARZO DE 2024" o "12 DE MARZO DE 2024";
  - "Editar foto" muestra la fecha como está.
- El orden es el de la API (D98): "2024" va donde el 1 de enero de 2024.

## Accesibilidad de A4d

- "Desde la foto" se lee junto con la fecha: "Fecha de la foto, 12 de marzo de 2024, desde la foto".
- "Sin mes" y "Sin día" se leen tal cual en las ruedas. Si el día no se puede mover, se lee "no disponible".
- Cada casilla tiene su texto completo y mide al menos 44 px de alto.

## Propuestas de A4d (para que Victor decida)

- **P1 · Leer la fecha con código propio, sin otro paquete.**
  - Solo se necesita un dato: la fecha de toma (`DateTimeOriginal`; si no está, `DateTimeDigitized`) del EXIF de un JPEG. Son unas 80 líneas de Dart con sus pruebas, que no leen el GPS ni ningún otro dato.
  - La alternativa es `exif_reader` 4.2.0 (MIT). Lee todo el EXIF, también el GPS, y tiene poco uso (9 mil descargas). Para una fecha no compensa sumar una dependencia.
  - PNG y WebP casi nunca traen la fecha: quedan sin leer, y empiezan con la fecha inicial.
- **P2 · Cómo se lee antes de comprimir.**
  - **Android:** `image_picker` ya comprime y copia la fecha del EXIF a la foto comprimida (lo revisé en su código: `ExifDataCopier` copia `DateTimeOriginal`). La fecha se lee de lo que devuelve; no cambia nada más.
  - **Web:** `image_picker` comprime con un canvas del navegador, y el canvas borra el EXIF. En web se pide el archivo original, se lee la fecha y se comprime después en el navegador, con el mismo canvas y las mismas medidas: 3840 px de lado y calidad 90. Va en un archivo solo para web (`package:web`, que ya está en el proyecto como dependencia de otra; pasa a directa en 1.1.2, publicada por dart.dev el 2026-10-23).
  - Resultado: la foto que se sube pesa y mide lo mismo que hoy en los dos.
- **P3 · "Desde la foto" como texto bajo la fecha.** Va donde hoy está "Mes y año son obligatorios…", con un ícono pequeño de cámara y el color del texto secundario. No es una insignia nueva: se ve como el resto de los textos de ayuda.
- **P4 · "Sin mes" en la rueda del mes**, como el "Sin día" que ya existe. Es la forma más corta de elegir solo el año, con las mismas ruedas, en "Subir fotos" y en "Editar foto".
- **P5 · La casilla de la fecha empieza desmarcada si alguna foto trajo su fecha** (D101 punto 5). Así nunca se pisa una fecha leída sin que la persona lo pida.

# A4e · Orden de las fotos (RF-34, RN-05, RN-88, RN-89, D93, D98, D104)

Estado: **aprobada** por Victor el 2026-12-20 (primera versión, D103) y
**revisada** el mismo día (D104: un solo orden, arrastrando en el álbum).

- Fuente:
  - Lista de requisitos: **RF-34** ("Ordenar las fotos del álbum"), MVP; lo confirmaron Joey y Victor Avalos (D49).
  - 01: D93, D98 (4), D103 y **D104** (reemplaza los cuatro modos de D103).
  - 05: RN-05, RN-88 (las fotos nuevas van al final) y **RN-89** (un solo orden; dueño y editores lo cambian igual). RN-87 quedó reemplazada.
- Backend: `memories-backend/specs/albums` A4e revisada (D104), PR #50. Lo que decida allí manda aquí:
  - el álbum ya no trae `photo_order`;
  - la lista de fotos llega en el orden del álbum: el de llegada si nadie las ordenó;
  - el orden se guarda entero con `PUT …/photos/order` (dueño o editor; lector 403);
  - un cursor de antes de un orden nuevo da 409 `photo_order_changed`.
- Mockup: no tiene orden de fotos. Se usan la cuadrícula del álbum y `BottomActions`.
- Fuera de A4e:
  - un orden distinto para cada persona;
  - ordenar por fecha u otros criterios (D104: solo arrastrando);
  - ordenar el recuerdo (RF-08) o el calendario (RF-13).

## HU-30 · Ordenar arrastrando en el álbum (RF-34, RN-89, D104)

- **Dado** que soy el dueño o un editor de un álbum con dos fotos o más, **entonces** veo debajo de "FOTOS" "Arrastra una foto para cambiarla de lugar (en el teléfono, mantenla apretada primero)."
- **Teléfono:** mantengo apretada una foto, la arrastro y la suelto en otro lugar; las demás se corren.
- **PC:** la arrastro con el mouse.
- **Un toque** (o un clic sin mover) sigue abriendo la foto.
- **Cuando** muevo algo, **entonces** aparecen abajo "Guardar orden" y "Descartar". Si la dejo donde estaba, desaparecen.
- **Cuando** toco "Guardar orden", **entonces** se guarda el orden entero (las fotos que no había cargado con "Cargar más" quedan detrás, en su orden), sale "Orden guardado." y el pie desaparece.
- **Cuando** toco "Descartar", **entonces** vuelve el orden guardado.
- **Cuando** salgo del álbum habiendo movido algo, **entonces** me pregunta "¿Descartar el orden nuevo?", con "Descartar" y "Seguir ordenando".
- **Si alguien subió fotos** mientras ordenaba, se guarda igual: al guardar se piden todas de nuevo y las suyas quedan al final.
- **Si alguien subió o borró fotos** justo entre esa carga y el guardado (una carrera muy corta): "Las fotos del álbum cambiaron mientras ordenabas. Vuelve a intentarlo."; mi orden sigue en pantalla.
- **Si me cambiaron a lector** mientras ordenaba: "Ya no puedes ordenar las fotos de este álbum." y vuelve el orden guardado.
- **Dado** que soy lector, **entonces** veo la cuadrícula normal, sin texto ni arrastre.

## HU-31 · Las fotos en el orden del álbum (RF-34, RN-89)

- La cuadrícula, "Foto" (deslizar entre fotos) y "Elegir portada" siguen el orden del álbum; si nadie las ordenó, el orden en que se agregaron.
- Cambiar la fecha de una foto no la mueve.
- Si alguien guarda otro orden mientras paso las páginas ("Cargar más"), la lista vuelve a empezar sin mostrar un error.

## HU-32 · Las fotos nuevas van al final (RN-88)

- **Cuando** subo fotos, **entonces** quedan al final del álbum. Si faltan páginas por cargar, aparecen con "Cargar más".

## Accesibilidad de A4e

- Cada foto se lee "Foto del 12 de marzo de 2026, 3 de 20" (sin "de 20" si faltan páginas), con el toque "Abrir" y las acciones "Mover antes" y "Mover después". Al moverla se anuncia la nueva posición ("Ahora es la 2 de 20").
- Teclado: con una foto enfocada, Ctrl + ← y Ctrl + → la mueven un lugar.
- Arrastrar no es la única forma de ordenar (WCAG 2.5.7): quien no arrastra usa el lector o el teclado (Victor eligió no sumar botones, 2026-12-20).

## Decisiones de A4e revisada (aprobadas el 2026-12-20, D104)

- **P1 · Un solo orden.** Sin modos: el álbum se ve en el orden en que se agregaron las fotos hasta que alguien lo cambia arrastrando. Se quitan el botón "Personalizado ▾", la hoja de modos y la pantalla "Ordenar fotos".
- **P2 · En el álbum.** Se arrastra directo en la cuadrícula del álbum y se guarda con "Guardar orden" al pie. Al guardar se piden todas las páginas y se manda la lista entera, como pide la API.
- **P3 · Sin dependencias nuevas.** `LongPressDraggable` (dedo) y `Draggable` (mouse), con `DragTarget` en cada miniatura. El mouse solo arrastra después de moverse un poco, así un clic abre la foto.
- **P4 · Accesibilidad.** Solo lector y teclado (se quitan "Mover antes" y "Mover después" del pie).
- **P5 · Dueño y editores igual** (RN-89). El lector no ordena; decide la API.

# A4c · Descargar fotos (RF-28, RN-05, RN-40, RN-86)

Estado: **aprobada** por Victor el 2026-12-27 (P1 a P6, D105).

- Fuente:
  - Lista de requisitos: **RF-28** ("Descargar fotos"), MVP, Must: descarga cualquier persona con cuenta que tenga acceso al álbum.
  - 05: RN-05 (descargar fotos: dueño, editor y lector), RN-40 (el invitado anónimo no descarga), RN-45 (el editor puede descargar y enviar las fotos por su cuenta) y RN-86 (el archivo guardado no trae EXIF).
- Backend: no hace falta un endpoint nuevo. Se usa `GET /albums/{id}/photos/{photo_id}/file` (HU-18 de A4a), que ya entrega la foto guardada a cualquier miembro y da 404 a quien no lo es. Se anota en `memories-backend/specs/albums` (P6).
- Mockup "Recuerdos 4.0 Movil": "Foto" (V4Foto: "Descargar" con el ícono de bajar, `btn2` de 50 px) y "Foto descargada" (V4FotoDescargada: aviso oscuro "Foto guardada en tu teléfono" con el mismo ícono en dorado).
- Fuera de A4c:
  - descargar varias fotos o el álbum entero de una vez (P1);
  - descargar un recuerdo (RF-22, módulo `memories`);
  - devolver a la foto los datos de la cámara (D59, RN-86).

## HU-33 · Descargar una foto (RF-28, RN-05)

- **Dado** que soy dueño, editor o lector del álbum, **cuando** abro una foto, **entonces** veo "Descargar".
- **Cuando** lo toco, **entonces** el botón muestra que está trabajando y no se puede tocar de nuevo hasta que termine.
- **Android:** la foto queda en la galería del teléfono, en el álbum "Memories", y sale "Foto guardada en tu teléfono."
- **Web (PC):** el navegador la guarda como cualquier descarga (normalmente en "Descargas") y sale "Foto descargada."
- **Si la foto ya no existe** (alguien la borró, o me sacaron del álbum): el aviso que ya usa la app, "Esa foto ya no está en el álbum.", y la lista se recarga, como al editarla (`photoGoneNotice`).
- **Si no hay conexión:** "No se pudo descargar la foto. Revisa tu conexión e inténtalo de nuevo."
- **Android, si niego el permiso** (solo lo pide Android 10 o anterior): "Para guardar fotos, Memories necesita permiso. Puedes darlo en Ajustes."
- **Android, si el teléfono no tiene espacio:** "No hay espacio en el teléfono para guardar la foto."

## HU-34 · Qué archivo recibo (RN-86)

- Recibo la misma foto que se ve en Memories: JPEG, PNG o WebP, de hasta 3840 px de lado, sin los datos de la cámara (ni GPS, ni modelo, ni fecha).
- El archivo se llama `memories-` + la fecha de la foto + 8 letras de su identificador, por ejemplo `memories-2026-03-12-a1b2c3d4.jpg`. Si la foto solo tiene mes y año, `memories-2026-03-…`; si solo tiene año, `memories-2026-…`.

## Accesibilidad de A4c

- El botón se lee "Descargar" y es un botón normal: se usa con Tab y Enter en PC y con el lector en el teléfono.
- El aviso de resultado se anuncia solo, como los demás avisos de la app.

## Decisiones de A4c (aprobadas el 2026-12-27, D105)

- **P1 · Una foto a la vez, desde "Foto".** Como el mockup. Bajar varias o el álbum entero en un .zip queda fuera de A4c: el álbum no tiene tope de fotos y armar un .zip grande en la API pesa en memoria; además el navegador frena varias descargas seguidas. Si hace falta después, entra a la Lista como requisito "No MVP".
- **P2 · Se baja la foto guardada, sin tocar la API.** Es la que ya entrega `GET …/file`: hasta 3840 px y sin EXIF (RN-86). Consecuencia: como el archivo no trae fecha, la galería del teléfono la ordena por el día en que se descargó, no por la fecha de la foto. Devolverle la fecha obligaría a la API a escribir EXIF al descargar; no se propone.
- **P3 · Dónde queda.**
  - **Web:** la app pide la foto con su sesión y la entrega al navegador como descarga (con `package:web`, que ya está en el proyecto). Sin dependencias nuevas.
  - **Android:** en la galería, álbum "Memories", con **`gal` 3.0.1** (licencia BSD-3, editor verificado midoridesign.studio, 160/160 puntos en pub.dev, 851 mil descargas). Se fija la 3.0.1 (publicada el 2026-11-15) porque la 3.0.2 tiene menos de dos semanas. Desde Android 11 no pide permisos; en Android 10 o anterior pide el de almacenamiento (lo dice la documentación de `gal` 3.0.1).
  - Alternativa a `gal`: abrir la hoja de compartir de Android (`share_plus`) para que la persona elija "Guardar" o una app. Es menos directa y no coincide con el mockup ("Foto guardada en tu teléfono").
- **P4 · Nombre del archivo** como en HU-34: sin el nombre del álbum (puede tener símbolos que no sirven en un archivo) y con la fecha según lo que se sabe de ella (RN-85).
- **P5 · "Descargar" arriba, para todos.** En "Foto", "Descargar" ocupa la primera fila; debajo siguen "Editar" y "Borrar" (si la persona puede) y "Usar como portada" (el dueño). El lector ve solo "Descargar". Así el botón está siempre en el mismo lugar, sea cual sea el rol.
- **P6 · Backend sin código nuevo.** En `memories-backend/specs/albums` se anota A4c y, si falta, se agrega una prueba de que el editor y el lector reciben `GET …/file` y alguien de fuera recibe 404 (RNF-02).

# A5 · Textos del álbum (RF-10, RN-54, RN-36, RN-60, RN-64, RN-90, RN-91)

Estado: **aprobada** por Victor el 2026-12-27 (P1 a P7 como se proponen, D107).

- Fuente:
  - Lista de requisitos: **RF-10** ("Descripciones del álbum"), MVP, Must.
  - 05: RN-54 (escriben el dueño y los editores; cada uno borra lo suyo y el dueño, todo), RN-36 (hasta 2000 caracteres), RN-55 (un texto no tiene fecha ni lugar), RN-60 (el lector los ve todos), RN-64 (borrar la foto borra su texto), RN-15 y RN-68 (cuentas eliminadas o desactivadas), RN-90 (solo quien lo escribió lo corrige) y RN-91 (el texto de una foto lo escriben quien la subió o el dueño).
  - 01: D33, D34, D36, D39, D60, D93 y D106.
- Backend: A5 de `memories-backend/specs/albums` (PR #53, fusionado). Endpoints `…/descriptions` (lista, escribir, corregir, borrar) y `PUT …/photos/{photo_id}/description`; `Photo.description` y `Album.standalone_description_count`.
- Mockup "Recuerdos 4.0 Movil":
  - "Álbum: contenido" (V4TextoGuardado): "Subir fotos" y "Escribir" lado a lado, "38 FOTOS · 3 TEXTOS SUELTOS" con la leyenda "texto · lugar", el ícono de texto abajo a la izquierda de la miniatura, la tarjeta del texto suelto y el aviso "Texto guardado en el álbum".
  - "Descripción" (V4Descripcion): "Escribir", "Un texto para el álbum", el campo TEXTO con contador y "Guardar en el álbum".
  - "Foto" (V4Foto): el texto de la foto entre comillas, debajo de la fecha.
- En la app se dice **"texto"**, como en el mockup; "descripción" queda para la del álbum (A1), que es otra cosa.
- Fuera de A5: usar los textos en un recuerdo (RF-08), buscar en ellos (RF-19), darles formato, más de un texto por foto.

## HU-40 · Escribir un texto suelto (RF-10, RN-54, RN-36)

- **Dado** que soy dueño o editor, **cuando** abro el álbum, **entonces** veo "Escribir" junto a "Subir fotos". El lector no lo ve.
- **Cuando** lo toco, **entonces** se abre "Un texto para el álbum" con el campo vacío y el contador "0 / 2000".
- **Mientras** el texto esté vacío o solo tenga espacios, "Guardar en el álbum" no se puede tocar. No deja escribir más de 2000 caracteres.
- **Cuando** guardo, **entonces** vuelvo al álbum, el texto aparece primero en "TEXTOS SUELTOS", el conteo sube y sale "Texto guardado en el álbum.".
- **Si** salgo con algo escrito sin guardar, **entonces** pregunta "¿Dejar el texto sin guardar?" ("Seguir escribiendo" / "Salir sin guardar").

## HU-41 · Ver los textos sueltos (RF-10, RN-60, RN-15)

- **Dado** un álbum con textos sueltos, **entonces** los veo todos (también como lector), del más reciente al más antiguo, de a 30 con "Cargar más".
- **Entonces** cada tarjeta muestra el texto entre comillas y debajo quién lo escribió y cuándo: "Escrito por Ana Ríos · 12 mar 2026", "Escrito por ti · 12 mar 2026" o "Escrito por una cuenta eliminada · 12 mar 2026" (con "Escrito por" siempre, igual que en "Foto").
- **Dado** un álbum sin textos sueltos, **entonces** no se ve la sección (no hay un "vacío" extra; el álbum ya invita con "Escribir").
- **Si** falla la carga: "No pudimos cargar los textos." con "Reintentar", sin tapar las fotos.

## HU-42 · El texto de una foto (RF-10, RN-91, RN-64)

- **Dado** una foto con texto, **entonces** en la cuadrícula su miniatura lleva el ícono de texto abajo a la izquierda (el del lugar sigue abajo a la derecha) y en "Foto" el texto va debajo de la fecha, entre comillas, con quién lo escribió.
- **Dado** que puedo escribir en la foto (la subí yo o soy el dueño, RN-91), **cuando** no tiene texto, **entonces** veo "Escribir un texto" en "Foto"; **cuando** lo toco, se abre la misma pantalla con el título "Un texto para esta foto" y "Guardar en la foto".
- **Cuando** guardo, **entonces** vuelvo a "Foto", el texto se ve ahí y en la miniatura, y sale "Texto guardado en la foto.".
- **Si** la foto ya no existe: "Esa foto ya no está en el álbum." y la lista se recarga, como al editarla.

## HU-43 · Corregir un texto (RN-90, RN-91)

- **Dado** un texto suelto que escribí yo, **cuando** toco su tarjeta, **entonces** veo "Corregir texto" (y "Borrar texto").
- **Dado** el texto de una foto que puedo cambiar (`can_change`), **entonces** en "Foto" veo "Corregir texto". Si lo escribió otra persona y soy el dueño, el botón dice "Reemplazar texto" (RN-91).
- **Cuando** lo abro, **entonces** el campo trae el texto actual; "Guardar" no se puede tocar hasta que cambie algo.
- **Cuando** guardo, **entonces** sale "Texto corregido." y se ve el nuevo.

## HU-44 · Borrar un texto (RN-54, RN-58)

- **Dado** un texto que puedo borrar (`can_delete`: lo escribí yo o soy el dueño), **cuando** toco "Borrar texto", **entonces** pregunta "¿Borrar este texto?" con "Se borra para todos los miembros del álbum." y "Borrar texto" en rojo.
- **Cuando** confirmo, **entonces** desaparece (de la lista o de la foto), el conteo baja y sale "Texto borrado.".
- **Dado** un texto que no puedo corregir ni borrar, **entonces** su tarjeta no se puede tocar.

## HU-45 · Errores al escribir

- 422 `invalid_description`: bajo el campo, "Escribe un texto de hasta 2000 caracteres."
- 403 (me cambiaron a lector mientras escribía): "Ya no puedes escribir en este álbum." y el álbum se recarga.
- 404 del texto (alguien lo borró): "Ese texto ya no está en el álbum." y la lista se recarga.
- 404 del álbum: "Este álbum ya no está disponible." (D60), como en el resto.
- Sin conexión: el mensaje general de la app; lo escrito no se pierde.

## Accesibilidad de A5

- La miniatura se lee "Foto del 12 mar 2026, con texto, con lugar guardado".
- El campo se lee "Texto, 112 de 2000 caracteres".
- La tarjeta que se puede tocar es un botón que lee el texto y quién lo escribió, con la pista "Opciones" ("“Fue el mejor viaje.” Escrito por Ana Ríos · 27 dic 2026. Opciones").
- Los avisos se anuncian solos, como los demás.

## Decisiones de A5 (aprobadas el 2026-12-27, D107)

- **P1 · Dónde van los textos sueltos.** El mockup los pone debajo de la cuadrícula, pero la cuadrícula crece con "Cargar más": en un álbum de 200 fotos los textos quedarían al final de todo.
  - **[PROPUESTA]** Sección "TEXTOS SUELTOS · 3" **antes** de "FOTOS", con sus tarjetas y su propio "Cargar más". Suele haber muchos menos textos que fotos.
  - Alternativa: debajo, como el mockup, aceptando que se ven después de las fotos ya cargadas.
- **P2 · El conteo.** La API no dice cuántas fotos tiene el álbum, así que "38 FOTOS · 3 TEXTOS SUELTOS" no se puede armar sin otro cambio del backend.
  - **[PROPUESTA]** Cada sección con su título: "TEXTOS SUELTOS · 3" y "FOTOS", sin el número de fotos. Sin cambios en la API.
  - Alternativa: sumar `photo_count` al álbum en el backend (otro PR antes de este) y poner "38 FOTOS".
- **P3 · Leyenda.** Con dos íconos en la miniatura (texto y lugar), junto a "FOTOS" va la leyenda del mockup: "texto · lugar", con sus íconos. Hoy no hay leyenda porque había un solo ícono. Muestra solo lo que tienen las fotos cargadas: si ninguna tiene texto, solo "lugar".
- **P4 · Una sola pantalla para escribir.** "Un texto para el álbum" sirve para el texto suelto, el de una foto y para corregir; cambian el título, el botón y el aviso. En la de una foto se ve su miniatura arriba, para saber a cuál se le escribe.
- **P5 · Opciones del texto suelto en una hoja.** Tocar la tarjeta abre una hoja (como la de un miembro) con "Corregir texto" y "Borrar texto", según `can_change` y `can_delete`. En "Foto", los botones van debajo del texto, de a dos por fila como "Editar" y "Borrar".
- **P6 · Texto largo en la tarjeta.** Hasta 6 líneas y "Ver todo" para abrirlo ahí mismo. Así un texto de 2000 caracteres no empuja la página.
- **P7 · El largo se cuenta como la API.** La API cuenta caracteres sin los espacios de los bordes; un emoji compuesto (👨‍👩‍👧) son varios caracteres para ella. El contador y el tope cuentan igual que la API, para que nunca se acepte en la app algo que la API rechace.

---

# A5b · Ordenar los textos sueltos (RF-10, D109)

- Backend: A5b de `memories-backend/specs/albums` (`PUT
  …/descriptions/order`, RN-94). Primero va su PR (backend primero).
- Origen: prueba manual de M1, 2026-12-29. Victor Vergara: arrastrar
  también los textos en el álbum, en su propia sección, sin mezclarlos con
  las fotos.
- Estado: **aprobada** por Victor el 2026-12-29 (D109).

## HU-48 · Ordenar los textos sueltos arrastrando (RN-94)

- **Dado** que soy dueño o editor y hay 2 textos sueltos o más, **cuando**
  mantengo apretada una tarjeta (o la arrastro con el mouse desde su
  agarradera), **entonces** la muevo dentro de "TEXTOS SUELTOS", como las
  fotos en "FOTOS" (Pt5).
- **Dado** que moví textos, fotos o los dos, **entonces** el pie del álbum
  muestra "Guardar orden" y "Descartar", uno solo para las dos secciones;
  guardar manda lo que cambió (Pt6).
- **Dado** que soy lector, **entonces** las tarjetas no se arrastran.
- Un toque sigue abriendo las opciones del texto (Corregir / Borrar).
- Errores como en las fotos: 409 `text_order_outdated` con su mensaje y el
  borrador sigue; 403 "Ya no puedes ordenar…"; 404 recarga el álbum.
- Los textos sin ordenar salen del primero al último que se escribió, y uno
  nuevo va al final (cambia lo de hoy: el más reciente primero).
- Teclado y lector de pantalla como las fotos: Ctrl + ↑/↓ y las acciones
  "Mover antes/después".

## Decisiones de A5b

- **Pt5 · Cómo se arrastra.** Lista vertical (`SliverReorderableList`), con
  mantener apretado en el teléfono y una agarradera visible en PC, como el
  paso 2 de "Generar recuerdo" (que ya lo hace así).
- **Pt6 · Un solo pie.** Si cambian las dos secciones, "Guardar orden"
  guarda las fotos y después los textos; si falla el segundo, el primero
  queda guardado y el mensaje dice cuál faltó. Así no hay dos barras
  apiladas al pie.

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

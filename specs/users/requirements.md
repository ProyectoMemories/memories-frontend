# Users en la app — requisitos

Estado: U1 **aprobada** (2026-11-28) y entregada (PR #13). U2 **aprobada** (2026-11-29) y entregada (PR #17). U3 **aprobada** con el backend (2026-12-07) y entregada (PR #23). U4 **aprobada** con el backend (2026-12-07) y entregada (PR #26). U5 **aprobada** (2026-12-07) y entregada (PR #28). Módulo terminado.

- Fuente: Lista de requisitos (RF-04, RNF-02), 01-decisiones (D50, D57, D78,
  D79; por registrar: D81 "users es dueño del perfil" y D82 "el nombre va
  antes de F7").
- Mockup: "Memories — Mockup v3", página "Recuerdos 4.0 Movil" (D50),
  pantallas "Perfil" e "Inicio: álbumes".
- Backend: `memories-backend/specs/users` (ya en `main`, PR #27):
  `GET /api/v1/users/me`.
- Backend de U2: `memories-backend/specs/users` U2 (PR #28):
  `PATCH /api/v1/users/me` y `PATCH /api/v1/auth/username` (D83). Reglas:
  RN-07, RN-09, RN-10, RN-71.
- Backend de U3: `memories-backend/specs/users` U3 (PR #32):
  `POST /api/v1/auth/account/deactivate` (RF-25, RN-68, D87).
- Backend de U4: `memories-backend/specs/users` U4 (PR #35):
  `POST /api/v1/auth/account/delete` y la purga automática (RF-26, RN-14,
  RN-15, D88, D89).
- Backend de U5: `memories-backend/specs/users` U5a, U5b y U5c (PR #37, #38
  y #39): `GET /api/v1/admin/accounts` (con los filtros `status` y
  `superuser`), `POST …/{id}/suspend`, `POST …/{id}/unsuspend` e
  `is_superuser` en `/users/me` (RF-15, RN-02, RN-16, RN-17, D90, D91, D92).
- Entregas: U1 mostrar quién inició sesión (hecha); U2 editar el perfil
  (hecha); U3 desactivar la cuenta (hecha); U4 eliminar la cuenta (hecha);
  U5 administración del superusuario.

## HU-01 · Saber con qué cuenta entré (RF-04)

Como persona con sesión iniciada, quiero ver mi nombre en la app para saber
con qué cuenta entré.

- **Dado** que inicié sesión, **cuando** llego a Inicio, **entonces** el
  saludo dice mi nombre: "Buenas noches, Victor" (según la hora, como hoy).
- **Dado** Perfil, **cuando** lo abro, **entonces** veo arriba una tarjeta con
  mis iniciales, mi nombre y apellido paterno, mi usuario con `@` y mi correo.
- **Dado** que mis datos todavía no llegan, **cuando** veo Inicio, **entonces**
  el saludo dice solo "Buenas noches", sin texto de relleno; en Perfil, la
  tarjeta muestra que está cargando.
- **Dado** que no se pudieron cargar mis datos (sin conexión o error de la
  API), **cuando** veo Inicio, **entonces** el saludo queda sin nombre y no se
  muestra ningún error (el saludo no es crítico); en Perfil, la tarjeta dice
  "No pudimos cargar tus datos." con un botón "Reintentar".
- **Dado** que cierro sesión y entro con otra cuenta, **cuando** veo Inicio o
  Perfil, **entonces** aparecen los datos de la cuenta nueva, nunca los de la
  anterior (RNF-02).
- **Dado** que mi sesión venció o se cerró en otro lado, **cuando** la app pide
  mis datos, **entonces** vuelvo a Iniciar sesión, como en el resto de la app.
- **Dado** un lector de pantalla, **cuando** llega a la tarjeta de Perfil,
  **entonces** lee el nombre, el usuario y el correo, sin leer las iniciales
  del avatar.

## HU-02 · Editar mi perfil (RF-04, U2, D83)

Como persona con sesión iniciada, quiero corregir mi nombre, mis apellidos y
mi nombre de usuario.

- **Dado** Perfil, **cuando** lo abro, **entonces** la primera fila de la
  tarjeta de opciones es "Editar perfil" (ícono de lápiz), sobre "Cambiar
  contraseña", como en el mockup.
- **Dado** "Editar perfil", **cuando** lo abro, **entonces** veo mis datos ya
  escritos en "Nombre", "Apellido paterno", "Apellido materno · opcional" y
  "Nombre de usuario" (con la ayuda "Puedes cambiarlo; debe ser único."), y mi
  correo sin poder editarlo, con la ayuda "El correo no se puede cambiar por
  ahora." (el mockup lo deja editar; D83 lo deja fijo).
- **Dado** que cambio datos válidos, **cuando** toco "Guardar cambios",
  **entonces** vuelvo a Perfil con el aviso "Perfil actualizado" y la tarjeta
  y el saludo de Inicio ya muestran lo nuevo.
- **Dado** que no cambié nada, **cuando** toco "Guardar cambios", **entonces**
  vuelvo a Perfil sin llamar a la API.
- **Dado** el nombre o el apellido paterno vacíos, o un usuario que no cumple
  RN-10, **cuando** toco "Guardar cambios", **entonces** el campo dice qué
  falta, con los mismos mensajes del registro, y no se envía nada.
- **Dado** un usuario que ya usa otra cuenta, **cuando** guardo, **entonces**
  el campo dice "Ese nombre de usuario ya está en uso." y sigo en la pantalla.
- **Dado** que la fecha de nacimiento no se cambia (RN-71), **cuando** abro
  "Editar perfil", **entonces** no aparece.
- **Dado** que mientras se guarda toco atrás o vuelvo a tocar "Guardar
  cambios", **cuando** pasa, **entonces** no hace nada hasta que responda.
- **Dado** que cambio de cuenta, **cuando** abro "Editar perfil", **entonces**
  veo los datos de la cuenta nueva (RNF-02).

## HU-03 · Desactivar mi cuenta (RF-25, RN-68, D87, U3)

Como persona con sesión iniciada, quiero desactivar mi cuenta por un tiempo,
sin perderla.

- **Dado** Perfil, **cuando** lo abro, **entonces** la segunda tarjeta tiene
  "Cerrar sesión" y "Desactivar cuenta" (ícono de luna, debajo "Vuelve cuando
  quieras"), como en el mockup.
- **Dado** que toco "Desactivar cuenta", **cuando** se abre la hoja,
  **entonces** veo "¿Desactivar tu cuenta?", lo que pasa (no podré usar la app
  hasta volver a iniciar sesión; mis fotos, textos y recuerdos **siguen
  visibles** para los miembros de mis álbumes; para reactivarla solo inicio
  sesión), el campo "Contraseña actual" (D87) y los botones "Desactivar
  cuenta" y "Cancelar".
- **Dado** mi contraseña correcta, **cuando** toco "Desactivar cuenta",
  **entonces** la app queda sin sesión y voy a Iniciar sesión con el aviso
  "Tu cuenta está desactivada. Para volver, inicia sesión.".
- **Dado** la contraseña vacía o incorrecta, **cuando** toco "Desactivar
  cuenta", **entonces** el campo dice "Escribe tu contraseña actual." o "La
  contraseña actual no es correcta." y sigo en la hoja.
- **Dado** demasiados intentos o sin conexión, **cuando** pasa, **entonces**
  veo el mismo mensaje general que en el resto de la app.
- **Dado** que mientras se desactiva toco atrás, "Cancelar" o fuera de la
  hoja, **cuando** pasa, **entonces** no hace nada hasta que responda.
- **Dado** mi cuenta desactivada, **cuando** inicio sesión, **entonces** entro
  como siempre (la API la reactiva, RN-68).

## HU-04 · Eliminar mi cuenta (RF-26, RN-14, RN-15, D88, U4)

Como persona con sesión iniciada, quiero eliminar mi cuenta y todo lo mío,
con tiempo para arrepentirme.

- **Dado** Perfil, **cuando** lo abro, **entonces** bajo "Desactivar cuenta"
  está "Eliminar cuenta" en rojo (ícono de tacho, debajo "Tienes 30 días para
  arrepentirte"), como en el mockup.
- **Dado** que toco "Eliminar cuenta", **cuando** se abre la hoja, **entonces**
  veo "¿Eliminar tu cuenta?", lo que pasa (30 días para arrepentirme iniciando
  sesión; después se borran mi cuenta y mis álbumes con todo su contenido; lo
  que creé en álbumes de otros se queda como "usuario eliminado"), el campo
  "Contraseña actual" (D88) y los botones "Eliminar cuenta" (en rojo) y
  "Cancelar".
- **Dado** mi contraseña correcta, **cuando** toco "Eliminar cuenta",
  **entonces** la app queda sin sesión y voy a Iniciar sesión con el aviso
  "Tu cuenta se eliminará en 30 días. Para cancelarlo, inicia sesión antes.".
- **Dado** la contraseña vacía o incorrecta, demasiados intentos o sin
  conexión, **cuando** pasa, **entonces** los mismos mensajes que al
  desactivar.
- **Dado** que mientras se elimina toco atrás, "Cancelar" o fuera de la hoja,
  **cuando** pasa, **entonces** no hace nada hasta que responda.
- **Dado** que inicio sesión antes de 30 días, **cuando** entro, **entonces**
  la eliminación se cancela (lo hace la API, RN-14).

## HU-05 · Pedir otro enlace de verificación sin la contraseña (RF-23)

Pedido por Victor el 2026-12-07: si el enlace venció o no llegó, la persona
debe poder pedir otro sin acordarse de la contraseña.

- **Dado** Iniciar sesión, **cuando** lo abro, **entonces** veo el enlace
  "¿No te llegó el correo de verificación?".
- **Dado** que lo toco, **cuando** se abre "Revisa tu correo", **entonces**
  dice que si el enlace venció o no llegó escriba su correo y pida otro, y
  tiene el campo "Correo" y "Reenviar correo" (ya existe).
- **Dado** el login con una cuenta sin verificar y la contraseña correcta,
  **cuando** entro, **entonces** sigo yendo a "Revisa tu correo" (ya existe).
  Con la contraseña incorrecta sigue el mensaje general: así nadie averigua
  qué cuentas existen.

## HU-06 · La política se lee cómoda en PC

Pedido por Victor el 2026-12-07.

- **Dado** la política de privacidad en una pantalla ancha, **cuando** la
  abro, **entonces** el texto ocupa hasta 720 px de ancho (como Inicio y
  Perfil) y no la columna de 420 px de auth. En el teléfono se ve igual que
  antes.

## HU-07 · Entrar a Administración (RF-15, D91, U5)

Como superusuario, quiero llegar a la lista de cuentas desde Perfil.

- **Dado** que soy superusuario, **cuando** abro Perfil, **entonces** bajo
  "Cambiar contraseña" veo "Administración" con el ícono de escudo y debajo
  "Solo lo ve el superusuario", como en el mockup.
- **Dado** que no soy superusuario, o que mis datos todavía cargan o fallaron,
  **cuando** abro Perfil, **entonces** no veo esa fila.
- **Dado** que no soy superusuario, **cuando** escribo la dirección
  `/profile/admin` a mano, **entonces** veo "No encontramos esta página." (la
  API además responde 404, D91).

## HU-08 · Ver y buscar cuentas (RF-15, RN-02, U5)

- **Dado** Administración, **cuando** la abro, **entonces** veo las cuentas de
  la más nueva a la más antigua. Cada una muestra nombre y apellido,
  `@usuario · correo` y su estado: "Activa", "Sin verificar", "Desactivada",
  "Suspendida" o "Se eliminará". Un superusuario lleva además "Superusuario".
  Nada de álbumes, fotos ni recuerdos (RN-02).
- **Dado** que escribo en "Buscar por usuario o correo", **cuando** dejo de
  escribir, **entonces** la lista muestra solo las cuentas cuyo usuario o
  correo empieza con eso. Si no hay ninguna: "No hay cuentas con ese usuario
  o correo.".
- **Dado** la fila de filtros bajo la búsqueda ("Todas", "Activas", "Sin
  verificar", "Desactivadas", "Suspendidas", "Se eliminarán",
  "Superusuarios"), **cuando** toco uno, **entonces** queda marcado (uno a la
  vez) y la lista se vuelve a pedir desde el principio, junto con lo que haya
  en la búsqueda. Si no hay ninguna: "No hay cuentas en este filtro." (o "…con
  ese usuario o correo en este filtro." si además busqué). "Cargar más" sigue
  con el mismo filtro.
- **Dado** que hay más de 20 cuentas, **cuando** llego al final, **entonces**
  veo "Cargar más" y al tocarlo se agregan las siguientes, sin repetir.
- **Dado** que no hay conexión o la API falla, **cuando** carga, **entonces**
  veo "No pudimos cargar las cuentas." y "Reintentar".

## HU-09 · Suspender una cuenta y levantar la suspensión (RF-15, RN-16, RN-17, U5)

- **Dado** una cuenta "Activa", "Sin verificar" o "Desactivada", **cuando** la
  toco, **entonces** se abre una hoja con sus datos, lo que pasa al suspender
  (no podrá iniciar sesión, se cierran sus sesiones, le avisamos por correo) y
  los botones "Suspender cuenta" (en rojo) y "Cancelar". Si está "Sin
  verificar", en vez del correo dice "No le enviamos correo: el suyo no está
  verificado." (D92).
- **Dado** la hoja para suspender, **cuando** la abro, **entonces** veo el campo
  "Confirmar" con la ayuda "Escribe @usuario para confirmar" y "Suspender cuenta" está deshabilitado
  hasta que escribo el usuario (con o sin "@", sin importar mayúsculas ni
  espacios a los lados). Levantar la suspensión no lo pide.
- **Dado** una cuenta "Suspendida", **cuando** la toco, **entonces** la hoja
  dice que podrá volver a iniciar sesión y que no le enviamos correo, con
  "Levantar suspensión" y "Cancelar".
- **Dado** un superusuario o una cuenta que "Se eliminará", **cuando** la toco,
  **entonces** la hoja solo explica por qué no se puede suspender ("No se puede
  suspender a un superusuario." / "Se eliminará sola: no se puede suspender.").
  La app no explica cómo se quita el rol: eso es del equipo (D90) y tiene "Cerrar".
- **Dado** que confirmo, **cuando** la API responde, **entonces** se cierra la
  hoja, veo "Cuenta suspendida" o "Suspensión levantada" y la lista se vuelve
  a cargar con el estado nuevo.
- **Dado** un error, **cuando** pasa, **entonces** la hoja sigue abierta con el
  mensaje: la cuenta ya no existe, ya es superusuario, se eliminará,
  demasiados intentos o sin conexión.
- **Dado** que mientras se guarda toco atrás, "Cancelar" o fuera de la hoja,
  **cuando** pasa, **entonces** no hace nada hasta que responda.

## Fuera de esta entrega

Cambiar el correo (D83) y la foto de perfil (el mockup solo muestra
iniciales). En Administración: ver el detalle de una cuenta, sus álbumes o su
actividad (RN-02 no lo permite) y dar o quitar el rol de superusuario (se hace
en `superusers.json`, D90).

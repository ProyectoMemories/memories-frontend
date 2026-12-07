# Users en la app — requisitos

Estado: U1 **aprobada** (2026-11-28) y entregada (PR #13). U2 **aprobada** (2026-11-29) y entregada (PR #17). U3 **aprobada** con el backend (2026-12-07).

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
- Entregas: U1 mostrar quién inició sesión (hecha); U2 editar el perfil
  (hecha); U3 desactivar la cuenta. Eliminar la cuenta (U4) llega después.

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

## Fuera de esta entrega

Cambiar el correo (D83), eliminar la cuenta (U4), "Administración"
del superusuario y la foto de perfil (el mockup solo muestra iniciales).

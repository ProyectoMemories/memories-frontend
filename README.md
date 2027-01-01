# Memories — App (Flutter)

App de Memories para Android y web, con un solo código Flutter. iOS queda fuera
del MVP.

Producto, decisiones, reglas de negocio, requisitos y arquitectura viven en
Google Drive, carpeta "Proyecto Recuerdos". Aquí solo va lo necesario para
levantar y probar la app. Las reglas para trabajar con Claude Code están en
[CLAUDE.md](CLAUDE.md) y los specs en `specs/`.

El código anterior, escrito con el PRD v3.0, se conserva en el tag
`legacy-prd-v3.0`.

## Requisitos

- **Flutter 3.47.9, canal `stable`** (Dart 3.13.7). Comprueba con
  `flutter --version`; si tienes otra, `flutter channel stable` y
  `flutter upgrade`.
- Chrome, para la versión web.
- Android Studio, solo para el SDK y el emulador de Android.
- El backend (`memories-backend`) levantado según su README, para usar la API.

## Cómo levantarla

```powershell
flutter pub get
```

La URL de la API entra al compilar con `--dart-define=API_BASE_URL=...`; sin
ella, la app no arranca.

**Web** (siempre en el puerto 3000: es el único origen que acepta la API):

```powershell
flutter run -d chrome --web-port 3000 --dart-define=API_BASE_URL=http://localhost:8001
```

**Android** (el emulador llega a tu PC por `10.0.2.2`, no por `localhost`):

```powershell
flutter emulators --launch <id>   # lista los ids con: flutter emulators
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8001
```

## Cómo probarla

```powershell
dart format --set-exit-if-changed .   # formato
flutter analyze                       # análisis estático
flutter test                          # pruebas
```

**Recorrido completo** (registro leyendo la política → verificación → login
→ editar perfil → cambiar contraseña → salir → recuperar la contraseña con el
enlace del correo → reusar el enlace → desactivar y volver a entrar →
eliminar y cancelar entrando, con un álbum creado, editado, etiquetado y borrado en
medio; antes de borrarlo, sube dos fotos con un lugar, le quita el lugar a
una con "Editar", genera un collage con las dos, espera a que la API lo
arme, lo abre, lo descarga y lo elimina, pone una de portada, la borra, sube
una imagen de portada, la ve en Inicio y la quita)
contra el backend local, en el emulador y en Chrome. Crea una cuenta nueva
`it.<número>@ejemplo.pe` en cada corrida y lee los enlaces de Mailpit. Las
fotos no salen de la galería: la prueba usa un doble de `PhotoPicker` con PNG
de 1 × 1. El buscador de lugares y las teselas del mapa también son dobles
(no se le pregunta a OpenStreetMap). No toca la sesión que tengas guardada. Las cuentas de prueba quedan en tu base local
(no se borran solas).

**En el emulador:**

```powershell
# Backend levantado (docker compose up -d en memories-backend) y emulador abierto
flutter test integration_test -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8001
```

**En Chrome** (D85). La primera vez, instala `chromedriver`:

1. Mira tu versión de Chrome en `chrome://version` (por ejemplo, 158).
2. En https://googlechromelabs.github.io/chrome-for-testing/ baja el zip
   `chromedriver-win64` de la misma versión mayor.
3. Descomprímelo en una carpeta tuya. Los comandos de abajo usan
   `%USERPROFILE%\tools\chromedriver` como ejemplo.

Antes de correrlo: el backend con Mailpit al día (`docker compose up -d` en
`memories-backend`, que deja a Mailpit aceptar llamadas desde
`localhost:3000`) y el puerto 3000 libre (cierra la app web si la tienes
abierta). `flutter drive` busca chromedriver en el puerto 4444.

```powershell
# Terminal 1: deja chromedriver corriendo
& "$env:USERPROFILE\tools\chromedriver\chromedriver-win64\chromedriver.exe" --port=4444

# Terminal 2
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/auth_flow_test.dart -d web-server --browser-name=chrome --web-port 3000 --dart-define=API_BASE_URL=http://localhost:8001 --dart-define=MAILPIT_URL=http://localhost:8025
```

Debe terminar con `All tests passed.`. Con `-d chrome` en lugar de
`-d web-server` se queda esperando la conexión de depuración: usa
`web-server`.

## Probar auth contra el backend local

**1. Levanta el backend** (`docker compose up -d` en `memories-backend`) y la
app (ver "Cómo levantarla").

**2. Crea una cuenta desde la app** con un correo inventado (por ejemplo
`prueba@ejemplo.pe`): en local los correos no salen a internet, los atrapa
Mailpit en http://localhost:8025.

| Qué haces | Qué debe pasar |
|---|---|
| Iniciar sesión → Crear cuenta → Siguiente, sin llenar nada | Cada campo obligatorio dice qué falta |
| Llenas el paso 1, pasas al paso 2 y vuelves atrás | Lo escrito en el paso 1 sigue ahí |
| Pones una fecha de alguien menor de 14 | "Todavía no puedes crear una cuenta" |
| Terminas el registro | "Revisa tu correo" con tu correo; "Reenviar correo" muestra "Correo reenviado" |
| Abres el correo en Mailpit y tocas el enlace (en Chrome de la PC) | "Correo verificado" |
| Abres un enlace de verificación con la sesión iniciada | "Correo verificado" y sigues dentro ("Ir a Inicio") |
| Entras con una cuenta sin verificar usando su nombre de usuario | "Revisa tu correo", que te pide el correo para reenviar |
| En Android, botón atrás del sistema en Registro o Revisa tu correo | Vuelve de pantalla, no cierra la app |

**Enlace del correo en la app de Android (D65).** La app abre los enlaces
`/verify-email`, `/reset-password` e `/invitations`. En local son `http://localhost:3000/...`
y Android no deja que una app reclame `localhost`, así que tocar el enlace en
el navegador del emulador no abre la app. Para probarlo, copia el enlace de
Mailpit y entrégaselo a la app (con la app abierta o cerrada):

```powershell
$enlace = "http://localhost:3000/verify-email?token=PEGA_EL_TOKEN"
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" shell am start -W -a android.intent.action.VIEW -d "'$enlace'" io.github.proyectomemories.memories
```

Debe abrir la app en "Correo verificado". Que el toque en el correo abra la
app solo, sin preguntar, necesita el dominio real con `https` (despliegue,
[PENDIENTE]).

**3. Revisa la sesión, en Chrome y en el emulador:**

| Qué haces | Qué debe pasar |
|---|---|
| Entras con una contraseña incorrecta o un correo que no existe | "El usuario o la contraseña no son correctos." |
| Entras con tus datos | Llegas a Inicio ("Tus álbumes"), con tu nombre en el saludo ("Buenas noches, Victor") |
| Abres Perfil | Arriba, una tarjeta con tus iniciales, tu nombre y "@usuario · correo" |
| Solo Android: apagas la API (`docker compose stop api`), cierras y abres la app, y vas a Perfil | El saludo queda sin nombre y Perfil dice "No pudimos cargar tus datos."; con `docker compose start api`, "Reintentar" muestra tus datos |
| Cierras sesión y entras con otra cuenta | El saludo y Perfil muestran la cuenta nueva, nunca la anterior |
| Ya en Inicio, recargas la página (web) o cierras y abres la app (Android) | Sigues en Inicio, sin escribir la contraseña |
| Perfil → Cerrar sesión | Vuelves a Iniciar sesión |
| Después de salir, recargas o reabres | Sigues en Iniciar sesión |
| Pones una contraseña incorrecta seis veces seguidas | "Demasiados intentos. Prueba en N segundos.", y N baja cada segundo |

**4. Revisa las contraseñas, en Chrome y en el emulador** (el correo llega a
Mailpit, http://localhost:8025):

| Qué haces | Qué debe pasar |
|---|---|
| Iniciar sesión → "¿Olvidaste tu contraseña?" → tu correo → Enviar enlace | "Te enviamos el enlace" (sale igual con un correo que no existe) |
| Abres el enlace del correo en Chrome de la PC | "Crea una contraseña nueva" |
| Pones dos contraseñas distintas y Guardar contraseña | "Las contraseñas no coinciden." |
| Pones la misma dos veces y Guardar contraseña | Vuelves a Iniciar sesión con "Contraseña cambiada. Inicia sesión."; entras con la nueva |
| Abres otra vez el mismo enlace y guardas | "El enlace venció" con "Pedir otro enlace" |
| Con la sesión iniciada en Chrome, abres un enlace nuevo de contraseña | Se cierra la sesión y ves "Crea una contraseña nueva" |
| Perfil → Cambiar contraseña con la actual incorrecta | "La contraseña actual no es correcta." |
| Perfil → Cambiar contraseña con la actual correcta | Vuelves a Iniciar sesión con el aviso; la otra plataforma (Chrome o emulador) también pierde la sesión |

**5. Revisa Editar perfil, en Chrome y en el emulador:**

| Qué haces | Qué debe pasar |
|---|---|
| Abres Perfil | La primera fila es "Editar perfil", sobre "Cambiar contraseña" |
| Perfil → Editar perfil | Tus datos ya escritos; el correo no se puede editar ("El correo no se puede cambiar por ahora.") y no aparece la fecha de nacimiento |
| Cambias el nombre o un apellido y Guardar cambios | Vuelves a Perfil con "Perfil actualizado"; la tarjeta y el saludo de Inicio muestran lo nuevo |
| Borras el apellido materno y guardas | Se quita (en Swagger, `GET /users/me` da `maternal_surname: null`) |
| No cambias nada y Guardar cambios | Vuelves a Perfil sin aviso |
| Dejas el nombre vacío | "Escribe tu nombre." y no se envía nada |
| Pones el usuario de otra cuenta | "Ese nombre de usuario ya está en uso." y sigues en la pantalla |
| Cambias el usuario, cierras sesión y entras con el nuevo | Entras; con el anterior ya no |

**6. Revisa la política de privacidad, en Chrome y en el emulador:**

| Qué haces | Qué debe pasar |
|---|---|
| Registro 2 → tocas "política de privacidad" | Se abre "Política de privacidad" con "Versión 2026-11-borrador" y el texto con títulos, listas y negritas; la casilla no se marca |
| Vuelves con la flecha | Sigues en Registro 2 con lo que escribiste y la casilla como estaba |
| Tocas el resto de la frase | La casilla se marca o desmarca, como antes |
| Solo web: abres http://localhost:3000/privacy, con o sin sesión | Se ve la política |
| Apagas la API (`docker compose stop api`) y abres la política | "No pudimos cargar la política." con "Reintentar"; con `docker compose start api`, Reintentar la muestra |

**7. Revisa Desactivar cuenta, en Chrome y en el emulador:**

| Qué haces | Qué debe pasar |
|---|---|
| Abres Perfil | La segunda tarjeta tiene "Cerrar sesión" y "Desactivar cuenta" (luna, "Vuelve cuando quieras"); todas las filas con la misma letra |
| Tocas "Desactivar cuenta" | Sube la hoja "¿Desactivar tu cuenta?" con lo que pasa, "Contraseña actual" y los botones "Desactivar cuenta" y "Cancelar" |
| "Cancelar" | Se cierra la hoja y sigues en Perfil |
| Contraseña vacía o incorrecta | "Escribe tu contraseña actual." o "La contraseña actual no es correcta." en el campo |
| Tu contraseña y "Desactivar cuenta" | Vuelves a Iniciar sesión con "Tu cuenta está desactivada. Para volver, inicia sesión."; la otra plataforma también pierde la sesión |
| Inicias sesión otra vez | Entras como siempre: la cuenta se reactiva |
| Abres "Fecha de nacimiento" en Crear cuenta | La hoja tiene el mismo fondo, esquinas y barrita que la de desactivar |

**8. Revisa Eliminar cuenta y los dos ajustes, en Chrome y en el emulador:**

| Qué haces | Qué debe pasar |
|---|---|
| Abres Perfil | Bajo "Desactivar cuenta" está "Eliminar cuenta" en rojo, con el tacho y "Tienes 30 días para arrepentirte" |
| Tocas "Eliminar cuenta" | Sube "¿Eliminar tu cuenta?" con los 30 días, qué se borra y qué se queda, "Contraseña actual" y el botón rojo "Eliminar cuenta" |
| Contraseña vacía o incorrecta | El mismo aviso en el campo que al desactivar |
| Tu contraseña y "Eliminar cuenta" | Vuelves a Iniciar sesión con "Tu cuenta se eliminará en 30 días. Para cancelarlo, inicia sesión antes." |
| Inicias sesión otra vez | Entras como siempre: la eliminación se cancela |
| Iniciar sesión → "¿No te llegó el correo de verificación?" | "Revisa tu correo" te pide el correo; "Reenviar correo" manda otro enlace (míralo en Mailpit) |
| Solo web: abres la política en una ventana ancha | El texto ocupa hasta 720 px, centrado; en el teléfono se ve igual que antes |
| Solo web: abres cualquier otra pantalla u hoja en una ventana ancha (Crear cuenta, Miembros, Invitar…) | Usa el mismo ancho de 720 px que Inicio; solo Iniciar sesión queda en 420 px |
| Solo web: en una ventana ancha, bajas en Inicio, un álbum con muchas fotos o "Foto" | La barra de desplazamiento va en el borde derecho de la ventana, no pegada al contenido de 720 px |

**9. Revisa Administración (solo el superusuario), en Chrome y en el emulador.**
Entra con una cuenta de tu `superusers.json` (ver el README del backend) y
ten a mano una cuenta normal de prueba.

| Qué haces | Qué debe pasar |
|---|---|
| Abres Perfil con tu cuenta de superusuario | Bajo "Cambiar contraseña" está "Administración", con el escudo y "Solo lo ve el superusuario" |
| Abres Perfil con la cuenta normal | No aparece "Administración"; si escribes `/profile/admin` en Chrome sale "No encontramos esta página." |
| Tocas "Administración" | Las cuentas, de la más nueva a la más antigua, con nombre, `@usuario · correo` y su estado; la tuya con "Superusuario" |
| Escribes en "Buscar por usuario o correo" | Al dejar de escribir quedan solo las que empiezan con eso; si no hay, "No hay cuentas con ese usuario o correo." |
| Tocas los filtros ("Suspendidas", "Superusuarios"…) | Queda marcado uno a la vez y solo salen esas cuentas, junto con la búsqueda; si no hay, "No hay cuentas en este filtro." En el teléfono la fila se desliza de lado; en PC pasan a otra línea si no caben |
| Tocas la cuenta de prueba | "Suspender cuenta" está gris hasta que escribes su usuario en "Confirmar" (con o sin @) |
| Escribes el usuario → "Suspender cuenta" | "Cuenta suspendida", la tarjeta dice "Suspendida" y en Mailpit llega el correo; esa cuenta pierde la sesión y su login dice que está suspendida |
| La tocas otra vez → "Levantar suspensión" | "Suspensión levantada", vuelve a "Activa", sin correo; la cuenta entra de nuevo |
| Suspendes una cuenta que nunca verificó su correo | La hoja dice "No le enviamos correo: el suyo no está verificado."; se suspende y en Mailpit no llega nada. Al levantarla vuelve a "Sin verificar" |
| Tocas tu propia cuenta | La hoja dice que no se puede suspender a un superusuario y solo tiene "Cerrar" |

## Probar álbumes contra el backend local

Necesita el backend con el módulo de álbumes (`memories-backend` en `main`,
con la base en el modelo v1.7) y dos cuentas de prueba. En el
teléfono la lista va en dos columnas; en una ventana ancha de Chrome, en tres.

| Qué haces | Qué debe pasar |
|---|---|
| Entras con una cuenta sin álbumes | Inicio dice "Todavía no tienes álbumes." con "Crear mi primer álbum" |
| "Crear mi primer álbum" o el botón "Álbum" de la barra | Se abre "Nuevo álbum" con la X de "Cerrar" |
| "Crear álbum" sin llenar nada | "Escribe el nombre del álbum." y "Elige una categoría." |
| Eliges "Personalizada" sin escribirla | "Escribe el nombre de la categoría." |
| Fecha: "Un día" o "Rango" | Se abre la ruedita con "¿Qué día fue?", o "¿Desde cuándo?" y "¿Hasta cuándo?"; un fin antes del inicio dice "No puede ser antes de la fecha de inicio." |
| Llenas nombre y categoría y "Crear álbum" | Llegas al álbum con "Álbum creado", la categoría, el nombre y "Eres dueño" con la fecha |
| Creas otro con el mismo nombre (sin importar mayúsculas) | "Ya tienes un álbum con ese nombre." en el campo |
| Vuelves a Inicio | Bajo "MIS ÁLBUMES", tus álbumes del más nuevo al más antiguo, como polaroids con el color de su categoría |
| En el álbum: los tres puntos → "Editar álbum" | Los datos ya escritos; cambias algo y "Guardar cambios" vuelve al álbum con "Álbum actualizado" |
| Quitas la descripción o pones "Sin fecha" y guardas | Desaparecen del álbum (en Swagger, `GET /albums/{id}` los da en `null`) |
| Tres puntos → "Borrar álbum" | "Borrar álbum" está gris hasta que escribes el nombre (sin importar mayúsculas); al borrar vuelves a Inicio con "Álbum borrado" |
| Con la otra cuenta, abres en Chrome `/albums/<id>` de un álbum de la primera | "Este álbum ya no está disponible." con "Volver a Inicio" (RNF-02) |
| Apagas la API (`docker compose stop api`) y recargas Inicio | "No pudimos cargar tus álbumes." con "Reintentar" |
| En tu álbum: "+ Etiqueta" | Se abre la hoja "Etiquetas" con "Todavía no tiene etiquetas.", el campo "Nueva etiqueta" y "Agregar" gris |
| Escribes `#Cusco` y "Agregar" (o Enter) | Aparece `#cusco` en la hoja, el campo se vacía y la hoja sigue abierta |
| Escribes `machu picchu` o `fin-de-año` | "Usa solo letras, números y _, sin espacios (hasta 50)." bajo el campo |
| Agregas `cusco` otra vez | No se repite ni sale error |
| La × de `#cusco` | Se quita sin preguntar |
| Agregas hasta tener 10 | El campo y "Agregar" quedan grises y la ayuda dice "Ya tiene 10 etiquetas, el máximo. Quita una para poner otra." |
| Quitas una con la × | El campo y "Agregar" vuelven a estar activos |
| Cierras la hoja | Las etiquetas se ven bajo la categoría, en orden alfabético |
| Las dos cuentas ponen `cusco` en sus álbumes y una la quita | La otra la sigue teniendo |

**Invitaciones (A3).** Con dos cuentas: A (dueña) y B. Los correos llegan a
Mailpit (http://localhost:8025). En el emulador el enlace se entrega con
`adb`, como el de verificar el correo (ver "Enlace del correo en la app de
Android"), con `$enlace = "http://localhost:3000/invitations?token=…"`.

| Qué haces | Qué debe pasar |
|---|---|
| Con A, en su álbum: tres puntos → "Miembros" | "Miembros" con tu fila "(tú)" y "Dueño", y el botón "Invitar al álbum" |
| "Invitar al álbum" → "Enviar invitación" sin correo | "Escribe el correo de la persona." |
| Escribes el correo de B, eliges "Lector" y envías | Vuelves a "Miembros" con "Invitación enviada · vence en 24 h" y la fila "correo · Lector · Vence en 23 h" |
| Invitas otra vez al mismo correo | Sigue una sola fila, la nueva |
| Invitas a tu propio correo | "Ese es tu correo: ya eres el dueño." |
| Con la sesión de A, abres el enlace del correo | "Esta invitación es para otro correo" con "Cerrar sesión" |
| Cierras sesión y abres el enlace | "Te invitaron a un álbum" con "Iniciar sesión" y "No tengo cuenta: crearla" |
| "Iniciar sesión" con B | Vuelves a la invitación: "A … te invitó a su álbum", el nombre del álbum y "Entrarás como Lector" |
| "Aceptar invitación" | Llegas al álbum con "Ya eres parte de …" y "Eres lector"; en Inicio aparece bajo "COMPARTIDOS CONMIGO" |
| Abres el mismo enlace otra vez | "Esta invitación ya no sirve" |
| Con A, invitas a otro correo, tocas "Anular" y luego "Cancelar" | Se cierra la hoja "¿Anular la invitación a …?" y la fila sigue ahí |
| "Anular" y confirmas con "Anular invitación" | La fila se va con "Invitación anulada"; su enlace dice "Esta invitación ya no sirve" |
| "No tengo cuenta: crearla" desde una invitación | Al terminar el registro, "Revisa tu correo" dice "Después de verificar, abre otra vez el enlace de la invitación." |

**Miembros (A3b).** Con A dueña y B ya dentro del álbum como lectora
(acepta una invitación como arriba).

| Qué haces | Qué debe pasar |
|---|---|
| Con A o con B, en el álbum: el ícono de personas de la barra | Se abre "Miembros", igual que con tres puntos → "Miembros" |
| Con A | "PERSONAS · N DE 10" (cuentan las pendientes), tu fila "(tú)" con "Dueño" y la de B con "Lector" y "›" |
| Con A, tocas la fila de B → "Hacer editor" | Sin confirmar: la fila dice "Editor" y sale "B … ahora es Editor." |
| Tocas la fila de B → "Sacar del álbum" | Pide confirmar "¿Sacar a … del álbum?"; al confirmar la fila se va con "Sacaste a … del álbum." |
| Con A y 10 personas (miembros + pendientes) | "Invitar al álbum" gris y la nota "El álbum ya tiene 10 personas…" |
| Con B | "PERSONAS" sin contador, sin "›", sin invitaciones pendientes y con "Salir del álbum" |
| Con B: "Salir del álbum" → confirmar | Vuelves a Inicio con "Saliste de …" y el álbum ya no está en "COMPARTIDOS CONMIGO" |
| Con B, en Inicio antes de salir | La tarjeta compartida dice "De A … · Lector" |

**Fotos y portada (A4a).** Con A dueña, B editora y C lectora del mismo
álbum. En el emulador, arrastra antes unas fotos a la ventana para que estén
en la galería.

| Haces | Ves |
|---|---|
| Con A, en el álbum sin fotos | "FOTOS", "Todavía no hay fotos." y el botón "Subir fotos" |
| "Subir fotos" | Se abre la galería; eliges hasta 20 (más: "Puedes subir hasta 20 fotos por vez.") |
| En "Subir fotos" | La tira de miniaturas, "FOTO 1 DE n" y la fecha (la de la foto, o el mes en que empieza el álbum, o el actual); el mes y el día son opcionales y no deja fechas futuras |
| "Usar esta fecha en las n fotos", "Usar este lugar en las n fotos" y "Subir n fotos" | "Subiendo 1 de n…"; al terminar vuelves al álbum con "n fotos subidas al álbum", ordenadas de la más reciente a la más antigua |
| Subes una de más de 5 MB o un GIF (en Chrome) | Queda marcada en la tira con el motivo y el botón dice "Reintentar 1 foto" |
| Tocas una foto | "Foto" a pantalla completa con la fecha y "Subida por ti"; se acerca con dos dedos (o la rueda) y pasa con deslizar (en PC, flechas o teclado) |
| "Usar como portada" | Cambia a "Es la portada" con "Portada actualizada."; en Inicio la tarjeta muestra la foto |
| "Borrar" en la portada | La hoja dice "Es la portada: el álbum quedará sin portada."; al borrar vuelves al álbum con "Foto borrada." |
| Tres puntos → "Portada" → "Subir una imagen" | "Portada actualizada."; esa imagen no aparece entre las fotos del álbum |
| Tres puntos → "Portada" → "Elegir una foto del álbum" | "Elegir portada" con la cuadrícula; tocar una la pone y vuelve |
| Tres puntos → "Portada" → "Quitar portada" | "Portada quitada."; en Inicio vuelve el color de la categoría |
| Con B | Ve "Subir fotos" y puede borrar solo las fotos que subió; no ve "Portada" (no tiene tres puntos) |
| Con C | No ve "Subir fotos" sino la tarjeta de lector; en "Foto" no hay "Borrar" ni "Usar como portada" |
| Con otra cuenta, abres en Chrome `/albums/<id>/photos/<idFoto>` | "Este álbum ya no está disponible." (RNF-02) |
| Apagas MinIO (`docker compose stop minio`) y subes | La foto queda marcada con "No se pudo subir." para reintentar |

**Lugar de las fotos y "Editar" (A4b).** Buscar lugares necesita tu propio
`GEOCODER_CONTACT` en el `.env` del backend (ver su README); sin él, buscar
dice "No pudimos buscar lugares ahora…". El mapa usa las teselas de
OpenStreetMap: necesita internet.

| Haces | Ves |
|---|---|
| En "Subir fotos", "Agregar lugar" | "Lugar de la foto": el campo "Buscar un lugar", el mapa del mundo y "Usar este lugar" gris |
| Escribes "machu picchu" y Enter (o la flecha) | Hasta 5 lugares con su detalle ("Aguas Calientes, Cusco, Perú"); no busca mientras escribes |
| Tocas un resultado y "Usar este lugar" | Vuelves con la tarjeta: mapa con el pin, "Machu Picchu, Cusco", "Cambiar" y la ✕ |
| Con un lugar ya elegido, buscas otro en el selector | Los resultados reemplazan el lugar anterior y "Usar este lugar" queda gris hasta marcar uno ("Volver" deja el anterior) |
| En el selector, tocas el mapa en el mar | "Buscando el nombre…" y luego "Lugar sin nombre"; "Usar este lugar" sigue gris |
| Buscas más de 10 veces en un minuto | "Espera un momento antes de buscar otra vez." |
| Subes con lugar | En la cuadrícula, la insignia del pin en esas fotos (sin leyenda junto a "FOTOS") |
| Abres una foto con lugar | La tarjeta con el mapa fijo, la atribución "© colaboradores de OpenStreetMap" y el nombre |
| Con A, "Editar" en cualquier foto | La hoja "Editar foto" con la fecha y el lugar; "Guardar cambios" gris hasta cambiar algo |
| Cambias la fecha o quitas el lugar y guardas | "Foto actualizada."; la foto cambia de lugar en la cuadrícula si cambió la fecha |
| Con B | "Editar" solo en las fotos que subió |
| Con C | Ve el mapa, pero no "Editar" |

**Fecha flexible y leída de la foto (A4d).** Primero recrea tu base local
(README del backend, "Fecha flexible…"): la `0001` cambió. Para fotos con
fecha usa las de la cámara del celular o del emulador (en Chrome, pásalas
a la PC sin editarlas: WhatsApp y las capturas no traen la fecha).

| Haces | Ves |
|---|---|
| Subes una foto de la cámara | Su fecha de toma y, debajo, el ícono de cámara con "Desde la foto" |
| Subes una captura de pantalla o un PNG | La fecha inicial y "El año es obligatorio; el mes y el día, opcionales." |
| Eliges varias y alguna trae fecha | "Usar esta fecha en las n fotos" desmarcada y "Usar este lugar en las n fotos" marcada |
| Cambias la fecha de una "Desde la foto" | Ya no dice "Desde la foto" |
| En la hoja de la fecha, "Sin mes" | El día queda en "Sin día" y gris; la fecha se ve como "2024" |
| Subes con solo el año | En "Foto" dice "2024"; el lector de pantalla lee "Foto de 2024" |
| "Editar" en una foto con solo el año | La hoja abre en "Sin mes" y "Sin día" |
| En Chrome, una foto del celular de más de 3840 px | Sube con su fecha y pesa menos de 5 MB |

**Orden de las fotos (A4e).** Primero recrea tu base local (README del
backend, "Orden de las fotos (A4e)"): la `0001` cambió. Sube al menos tres
fotos en un álbum de A, con B de editor y C de lector.

| Haces | Ves |
|---|---|
| Con A, abres el álbum | Las fotos en el orden en que las subiste; debajo de FOTOS, "Arrastra una foto para cambiarla de lugar…" |
| En el teléfono, mantienes apretada una foto y la arrastras | Las demás se corren; al soltar queda en su lugar nuevo y abajo salen "Guardar orden" y "Descartar" |
| En Chrome, la arrastras con el mouse | Igual, sin esperar |
| Tocas una foto (o un clic sin mover) | Se abre la foto |
| Con una foto enfocada (Tab), Ctrl + → | Se mueve un lugar; el lector dice "Ahora es la 2 de n" |
| "Guardar orden" | "Orden guardado."; B y C ven el mismo orden |
| Mueves algo y tocas "Descartar" | Vuelve el orden guardado |
| Mueves algo y tocas ← | "¿Descartar el orden nuevo?"; "Seguir ordenando" te deja donde estabas |
| Con B (editor) | Igual que A |
| Con C (lector) | La cuadrícula normal, sin texto ni arrastre |
| Subes una foto | Queda al final |
| B mueve fotos mientras A sube una, y B guarda | "Orden guardado."; la foto de A queda al final (al guardar se vuelven a pedir todas las fotos) |

**Orden de los textos sueltos (A5b).** Primero recrea tu base local (README
del backend, "Ordenar los textos sueltos (A5b)"): la `0001` cambió. Escribe
al menos tres textos sueltos en un álbum de A, con B de editor y C de lector.

| Haces | Ves |
|---|---|
| Con A, abres el álbum y eliges "Textos" | En TEXTOS SUELTOS, los textos del primero al último que escribiste, la ayuda "Arrastra un texto para cambiarlo de lugar…" y una agarradera a la derecha de cada tarjeta |
| En el teléfono, mantienes apretada una tarjeta y la arrastras | Las demás se corren; al soltar abajo salen "Guardar orden" y "Descartar" |
| En Chrome, la arrastras desde cualquier parte | Igual, sin esperar; un clic sin mover abre sus opciones |
| Tocas una tarjeta | Se abren "Corregir texto" y "Borrar texto", como antes |
| Con una tarjeta enfocada (Tab), Ctrl + ↓ | Baja un lugar |
| Mueves un texto, pasas a "Fotos", mueves una foto y "Guardar orden" | Cambiar de pestaña no pregunta; un solo "Orden guardado."; B y C ven los dos órdenes |
| Sin textos sueltos, eliges "Textos" | "Todavía no hay textos sueltos." y, para A y B, "Escribe el primero con «Escribir»." |
| Escribes un texto nuevo | Queda al final |
| Con C (lector) | Las tarjetas sin agarradera ni ayuda |

**Descargar fotos (A4c).** No cambia la base. En un álbum de A con fotos,
con B de editor y C de lector:

| Haces | Ves |
|---|---|
| Con A, B o C, abres una foto | "Descargar" arriba, a todo el ancho; debajo, los botones de tu rol |
| En Chrome, "Descargar" | El navegador baja `memories-<fecha>-<id>.jpg` (o `.png`/`.webp`) y sale "Foto descargada." |
| En el teléfono, "Descargar" | "Foto guardada en tu teléfono."; la foto está en la galería, álbum "Memories" |
| Mientras baja | El botón muestra un indicador y no acepta otro toque |
| Sin red (apaga el backend) y "Descargar" | "No se pudo descargar la foto. Revisa tu conexión…" |
| A borra la foto mientras B la tiene abierta, y B toca "Descargar" | "Esa foto ya no está en el álbum." y la lista se recarga |
| En Android 10 o anterior, niegas el permiso | "Para guardar fotos, Memories necesita permiso. Puedes darlo en Ajustes." |

**Textos del álbum (A5).** No cambia la base. En un álbum de A con fotos,
con B de editor y C de lector:

| Haces | Ves |
|---|---|
| Con A o B, abres el álbum | "Subir fotos" y "Escribir" lado a lado; C no ve ninguno |
| "Escribir" | "Un texto para el álbum", el contador "0 / 2000" y "Guardar en el álbum" gris hasta escribir algo |
| Escribes y guardas | Vuelves al álbum con "Texto guardado en el álbum."; arriba de FOTOS, "TEXTOS SUELTOS · 1" y la tarjeta "Escrito por ti · <fecha>" |
| Escribes algo y tocas la X | "¿Dejar el texto sin guardar?" con "Seguir escribiendo" y "Salir sin guardar" |
| Tocas tu tarjeta | "Corregir texto" y "Borrar texto" |
| Con A, tocas la tarjeta de B | Solo "Borrar texto" (el dueño no corrige lo que escribió otro, RN-90) |
| Con C, tocas una tarjeta | No pasa nada |
| Un texto muy largo | Se corta en 6 líneas y "Ver todo" lo abre |
| En "Foto" de una foto tuya, "Escribir un texto" | "Un texto para esta foto" con su miniatura; al guardar, el texto entre comillas con borde dorado y "Texto guardado en la foto." |
| Vuelves al álbum | La miniatura lleva el ícono de texto abajo a la izquierda y junto a FOTOS dice "texto" |
| Con B, en la foto de A | No ve "Escribir un texto" (RN-91) |
| Con A, en el texto que B le puso a su foto | "Reemplazar texto" y "Borrar texto" |
| Borras una foto con texto | Su texto también se va (RN-64) |

## Probar recuerdos contra el backend local

Necesita el backend con el módulo de recuerdos (M1, `memories-backend` en
`main`) y MinIO levantado (`docker compose up -d`). En un álbum de A con
fotos y textos, con B de editor y C de lector:

| Haces | Ves |
|---|---|
| Abres el álbum | Bajo el encabezado, la tarjeta "Recuerdos · N" (A y B: "Ver y generar recuerdos"; C: "Ver los recuerdos") y debajo "Fotos · Textos", que empieza en Fotos (D111) |
| Tocas la tarjeta sin ninguno | La página "Recuerdos" con el nombre del álbum y "Todavía no hay recuerdos en este álbum."; A y B ven "Generar recuerdo" abajo, C no; "Volver" regresa al álbum |
| "Generar recuerdo" | Paso 1 de 2: "Fotos · N" y "Textos sueltos · N"; cada foto que eliges lleva su número entre las fotos |
| Eliges 10 fotos e intentas una más | "Puedes elegir hasta 10 fotos." y la 11 no se marca |
| Tocas la X con algo elegido | "¿Salir sin generar?" con "Salir" y "Seguir eligiendo" |
| "Siguiente" | Paso 2 de 2: TÍTULO, la ayuda para ordenar, las listas FOTOS y TEXTOS SUELTOS ("va con la foto N") y "Quitar texto" en las fotos con texto |
| Solo fotos sin texto | El pie dice que será un collage; con algún texto, un libro y sus páginas |
| "Generar recuerdo" sin título | El botón no se puede tocar |
| "Generar recuerdo" | "Armando tu recuerdo" con la barra; a los pocos segundos se abre solo |
| "Volver a los recuerdos" mientras se arma | La tarjeta dice "Generándose…" y cambia sola al quedar listo |
| Abres un libro | Fondo oscuro, una barra por página, flechas y "Página 1 de N"; también se pasa deslizando. En Chrome ancho, las flechas a los lados |
| Abres un collage | La imagen entera, sin flechas |
| "Descargar" en un collage | En Chrome baja `<título>.jpg` y "Recuerdo descargado."; en el teléfono "Recuerdo guardado en tu teléfono." (galería, álbum "Memories") |
| "Descargar" en un libro | "Esta página" o "Todas las páginas (N)": `<título>-01.jpg`, `-02.jpg`… Chrome pregunta una vez si permite varias descargas |
| Con C, abres uno | Solo "Descargar"; con B, "Eliminar" solo en los que generó B |
| "Eliminar" | "¿Eliminar "<título>"?"; al confirmar vuelves a la página de recuerdos, el contador baja y sale "Recuerdo eliminado." |
| A saca a B mientras B tiene la hoja abierta, y B confirma | "Ya no puedes eliminar este recuerdo." |
| A borra uno que B tiene abierto, y B toca "Descargar" | "Este recuerdo ya no está disponible." |
| Una foto del recuerdo se borra mientras eliges | Al generar, "Algo de lo que elegiste cambió en el álbum…": se quita de lo elegido y lo demás se queda |

## Cliente de la API

El cliente vive en `packages/memories_api`. Se genera desde el OpenAPI del
backend con openapi-generator (generador `dart-dio`, imagen Docker fijada en el
script) y **no se edita a mano**. Va guardado en el repo, así que el CI no
necesita Docker ni el backend.

Regenéralo cuando el backend cambie un endpoint o un modelo:

1. Abre Docker Desktop y levanta el backend (`docker compose up -d` en
   `memories-backend`). Comprueba que http://localhost:8001/openapi.json abre.
2. Desde la raíz de este repo:

   ```powershell
   powershell -ExecutionPolicy Bypass -File packages/generate_memories_api.ps1
   ```

3. Corre `flutter pub get`, las pruebas de arriba y revisa el diff de
   `packages/memories_api`: muestra qué cambió en el contrato de la API.
4. Sube el resultado en el mismo PR que lo usa.

- El script borra `packages/memories_api` antes de generar. Si falla a la mitad
  (Docker cerrado, backend apagado), recupéralo con
  `git restore packages/memories_api`.
- `packages/memories_api/pubspec.lock` se sube **a propósito**, aunque el
  `.gitignore` generado lo ignore: fija las versiones de `build_runner` y
  `built_value_generator` para que regenerar otro día dé el mismo código.

## Cómo contribuir

1. Crea tu rama desde `main`: `feat/…`, `fix/…`, `chore/…` o `docs/…`.
2. Si es una funcionalidad nueva, primero el spec en `specs/<feature>/`.
3. Abre un Pull Request hacia `main` y completa la plantilla.
4. Revisa tu propio diff y, cuando el CI pase, fusiona tu PR.

`main` está protegido: no acepta push directo, force push ni borrado.

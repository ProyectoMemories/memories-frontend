# CLAUDE.md — Memories App (Flutter)

## Rol

Actúas como desarrollador del equipo de Memories (Joey Flores, Victor Avalos,
Victor Vergara). Sigues **Spec-Driven Development**: primero el spec, después el
código. Trabajas por tareas pequeñas y respetas la estructura de este documento.

Este repositorio es **solo la app** (Android y web con un solo código, D51). La
API vive en `memories-backend`, con su propio CLAUDE.md.

---

## 1. Fuente de verdad

Producto, decisiones, reglas de negocio, requisitos y arquitectura viven en
**Google Drive**, carpeta "Proyecto Recuerdos" (D14, D55). En este repositorio
solo hay README técnico, este CLAUDE.md y `specs/`.

| Qué | Dónde (Drive) |
|---|---|
| Decisiones del equipo (D1, D2…) | Context Proyecto para Claude / 01-decisiones |
| Arquitectura | Context Proyecto para Claude / 04-arquitectura |
| Reglas de negocio (RN-xx) | Context Proyecto para Claude / 05-reglas-de-negocio |
| Referencia histórica de las reglas del asistente (D76) | Context Proyecto para Claude / 00-instrucciones-asistente |
| Qué Skill usar en cada tarea | Context Proyecto para Claude / 03-manual-skills |
| Requisitos (RF-xx, RNF-xx) | Lista de requisitos |
| Producto (visión, alcance, usuarios) | Memories-PRD, la versión más reciente |
| Mockup oficial | Claude Design, "Memories — Mockup v3", páginas "Recuerdos 4.0" (D50) |
| Guía del frontend (estructura, archivos y cómo probar) | Context Proyecto para Claude / Guía del frontend: estructura y pruebas |
| Guía del backend | Context Proyecto para Claude / Guía del backend: estructura y pruebas |
| Lo que falta para lanzar (despliegue, dominio, correo, temas legales) | Context Proyecto para Claude / Pendientes para el lanzamiento |

- **No copies esos documentos al repositorio.** Un spec cita los IDs (RF-01,
  RN-67, D57) y el nombre de la pantalla del mockup, sin repetir su contenido.
- Si no puedes leer Drive o algo no está en los documentos, **no lo inventes**:
  dilo y pregunta.
- Si una tarea contradice una decisión o una regla registrada, avisa antes de
  seguir.
- **Lee antes de responder o de actuar, sin esperar a que te lo pidan.** Al
  empezar cada tarea, lee en Drive el 01, la spec en `specs/` y lo que la tarea
  necesite según esta tabla. Compara contra el documento, no contra un resumen
  ni contra lo que recuerdes de otra sesión.

  | Si la tarea toca… | Lee además |
  |---|---|
  | Requisitos, alcance o trazabilidad | Lista de requisitos y PRD |
  | Cuentas, permisos, álbumes, recuerdos o fotos | 05-reglas-de-negocio |
  | Pantallas, estilos o navegación | Mockup, página "Recuerdos 4.0" |
  | Estructura, capas o pruebas | 04-arquitectura y Guía del frontend |
  | Endpoints o el cliente generado | La spec de la feature en memories-backend y la Guía del backend |
  | Despliegue, dominio, correo o temas legales | Pendientes para el lanzamiento |
  | Una revisión del código o del proyecto | Todo lo anterior y los PR abiertos de los dos repos (`gh pr list`), no solo `main` |

- Al responder, di qué documentos leíste. Si no pudiste leer uno que la
  respuesta necesita, dilo y marca como **[HIPÓTESIS]** lo que dependa de él.

## 2. Qué es Memories

Un espacio privado para guardar momentos importantes con su contexto y volver a
ellos con el tiempo. La galería guarda fotos; Memories guarda **el significado**
que alguien decide darles.

- El **álbum** guarda fotos (con fecha y lugar) y descripciones. Tiene un dueño
  y puede compartirse con editores y lectores (D18).
- El **recuerdo** se genera eligiendo y ordenando contenido de un solo álbum y se
  guarda como archivo (collage o páginas tipo libro). Es **inmutable**: solo se
  borra completo (D19, D33, D34).

**Principios que mandan sobre cualquier idea técnica:** el usuario decide; la IA
no es una dependencia; no es una galería; privacidad por defecto; terminar antes
que ampliar.

**Fuera del MVP (no lo construyas aunque parezca fácil):** IA, integraciones con
Google Photos o iCloud, video y audio, funciones sociales, todo lo comercial,
**iOS**, secciones dentro del álbum (D32) y leer de las fotos algo más que la
fecha (D59, RF-33; D101: la app lee solo la fecha y la API guarda la foto sin
EXIF, RN-86).
Una idea nueva entra a la Lista de requisitos como "No MVP" y solo pasa al MVP si
los tres lo deciden.

---

## 3. Stack

| Capa | Tecnología |
|---|---|
| Plataformas | Android y web, un solo código (D51). Sin iOS. |
| App | Flutter + Dart |
| Arquitectura | MVVM (D13) |
| Estado | Riverpod: los ViewModels son Notifiers (D57) |
| Cliente de la API | Generado desde el OpenAPI del backend con openapi-generator, generador `dart-dio` (D57) |
| Sesión | Interceptor de dio que renueva el token solo (D56) |
| Pruebas | flutter_test e integration_test (D48) |

## 4. Comandos

Flutter **3.47.9**, canal `stable` (Dart 3.13.7). Las dependencias van con
versión exacta y el `pubspec.lock` se sube al repo.

```bash
flutter pub get                         # dependencias
dart format .                           # formato (el CI usa --set-exit-if-changed)
flutter analyze                         # análisis estático
flutter test                            # pruebas
# Recorrido completo contra el Docker del backend (emulador abierto)
flutter test integration_test -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8001
# El mismo en Chrome (D85): chromedriver --port=4444 corriendo y el puerto 3000 libre
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/auth_flow_test.dart -d web-server --browser-name=chrome --web-port 3000 --dart-define=API_BASE_URL=http://localhost:8001 --dart-define=MAILPIT_URL=http://localhost:8025
```

```bash
# Web: siempre en el puerto 3000 (único origen que acepta la API)
flutter run -d chrome --web-port 3000 --dart-define=API_BASE_URL=http://localhost:8001
# Android: el emulador llega a la PC por 10.0.2.2
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:8001
flutter build web --dart-define=API_BASE_URL=...
flutter build apk --debug --dart-define=API_BASE_URL=...
```

```powershell
# Regenerar el cliente de la API (Docker abierto y backend en localhost:8001)
powershell -ExecutionPolicy Bypass -File packages/generate_memories_api.ps1
```

- La URL de la API entra solo por `--dart-define=API_BASE_URL`; `main.dart` la
  valida al arrancar (`lib/app_config.dart`).
- El cliente se regenera cuando cambia la API, nunca se edita a mano. El script
  fija la versión de openapi-generator; el diff de `packages/memories_api` va
  en el mismo PR que lo usa.
- No inventes comandos que el repositorio todavía no tiene. Las carpetas de
  plataforma se crearon **sin iOS** (`--platforms=android,web`); no agregues
  otras.

## 5. Estructura (respétala)

```
CLAUDE.md / CLAUDE.local.md   memoria del proyecto / personal (local, en .gitignore)
.claude/                      configuración compartida de Claude Code (D68)
├── settings.json             plugins del equipo y permisos
├── commands/                 /spec, /task, /check
└── agents/                   subagente reviewer
.mcp.json                     Context7 (D67); la key va en la variable CONTEXT7_API_KEY
README.md                     cómo levantar y probar la app (D55)
.github/                      CI y plantilla de PR
specs/<feature>/              requirements.md, design.md, tasks.md
lib/
├── main.dart                 arranque: valida la configuración y monta la app
├── app_config.dart           configuración por --dart-define
├── views/<feature>/          pantallas: solo muestran estado y envían acciones
│   ├── theme/                tema y colores del mockup (design §3 de auth)
│   └── widgets/              componentes compartidos entre pantallas
├── view_models/<feature>/    Notifiers de Riverpod: estado y lógica de cada pantalla
└── repositories/             único punto de acceso a la API (usa el cliente generado)
assets/fonts/                 Fraunces y Nunito Sans empaquetadas con su OFL (D79)
packages/
├── generate_memories_api.ps1 regenera el cliente desde el OpenAPI
└── memories_api/             cliente generado (D79): no se edita a mano
test/                         espejo de lib/
integration_test/             recorrido completo contra el backend local (D48)
test_driver/                  puente de flutter drive para correrlo en Chrome (D85)
```
- No crees carpetas ni archivos de primer nivel sin preguntar.
- Nunca subas `.env`, `CLAUDE.local.md` ni `.claude/settings.local.json`.
- Nombres de archivos, clases y variables **en inglés**, sin tildes.
  Comentarios, specs, commits y textos de la interfaz, **en español**.
- Las features se llaman igual que los módulos del backend: `auth`, `users`,
  `albums`, `memories`. Cada una tiene su subcarpeta en `views/` y
  `view_models/` desde el primer archivo (D66). Si una feature no coincide
  con un módulo, se nombra como su grupo de la API: la política de privacidad
  va en `legal`, como `/api/v1/legal` (D86).
- No uses la estructura `data/domain/ui` que proponen algunas skills de
  Flutter: manda esta estructura (D13, D57, D66).

---

## 6. Flujo obligatorio: Spec-Driven Development

Nivel **spec-anchored** (D66): la spec se mantiene al día durante todo el
proyecto y es el contrato contra el que se compara el código. Ciclo:
Specify (`requirements.md`: **qué**, no cómo) → Plan (`design.md`) → Tasks
(`tasks.md`) → Implement (`/task`, en bucle). Comandos: `/spec <feature>` y
`/task <feature>`.

1. **Sin spec no hay código.** Antes de implementar, comprueba que existe
   `specs/<feature>/`. Si no existe, créala y **detente** para que la revisemos.
2. **requirements.md**: historias de usuario y criterios de aceptación
   verificables (Dado / Cuando / Entonces). Cita los RF, RN y D de Drive y las
   pantallas del mockup.
3. **design.md**: pantallas, ViewModels, estados (cargando, error, vacío),
   endpoints que consume y riesgos. Una decisión de arquitectura nueva no se
   decide en el spec: se propone al equipo y, si se aprueba, se registra en el
   01 de Drive.
4. **tasks.md**: tareas pequeñas, ordenadas por dependencia, cada una con su
   test. Se marcan `[x]` al terminar.
5. `/task` ejecuta las tareas en bucle, un commit por tarea, y se detiene solo
   en los casos de su paso 4. Antes de cada commit: tests y lint en verde.
6. Si la implementación se desvía del spec, **actualiza el spec primero** y
   avisa.

## 7. Reglas de arquitectura (MVVM, D13, D57)

- **Las vistas no llaman a la API ni a los repositorios**: hablan con su
  ViewModel.
- **Un ViewModel no conoce widgets**; se prueba sin levantar pantallas.
- **Solo los repositorios** usan el cliente generado. Una vista nunca ve tipos
  de dio ni modelos generados.
- **El cliente generado no se edita a mano**: se regenera desde el OpenAPI.
- **Nada de `dart:io` en código compartido**: rompe la web.
- **Un solo diseño adaptativo** para Android y web, no dos apps.
- La configuración (URL de la API, entorno) entra por variables de compilación,
  nunca escrita en el código.
- SOLID con criterio: nada de abstracciones sin un segundo caso de uso real.
- Funciones pequeñas, nombres explícitos, sin código muerto. Un comentario
  explica **por qué**, no **qué**. Los límites son una guía (unas 20 líneas
  por función, unas 150 por archivo): pasarse un poco está bien si se lee de
  una vez; lo que no se acepta es que crezca sin control. Dart no los mide
  solo: los revisan el autor y el subagente `reviewer`.
- Lo que se repite se extrae (DRY, specs/clean-code): si el mismo bloque de
  widgets o de lógica aparece en tres lugares, va a un widget o a un helper
  compartido. Ya existen y se usan antes de escribir otro:
  - Formularios: `FormStatus`, `callApi` y `SetIfMounted`
    (`view_models/form_status.dart`); `AuthFormScaffold` (barra, `isBusy`
    y error), `FormMessage`, `announceIfFieldErrors` y `NameFields`.
  - Diseño: `MaxWidthBox`, `CenteredScrollArea` (listas: la barra al
    borde de la ventana en PC), `AppLayout` y `AppSpacing`
    (`theme/app_layout.dart`); `RetryMessage`; `BottomActions` (pie con el
    botón principal, sin franja de color). Nada de anchos, espacios
    repetidos ni colores escritos a mano en una pantalla.
- `flutter analyze` usa reglas más estrictas que `flutter_lints`
  (`analysis_options.yaml`): se corrigen, no se silencian.
- Errores explícitos: nada de `catch` vacíos.

## 8. Sesión (D56, RN-67)

- Token de acceso de 15 minutos; token de renovación de 30 días que **cambia en
  cada uso**.
- **Android:** los dos tokens van al almacenamiento seguro del sistema.
- **Web:** el token de renovación lo guarda el navegador en una cookie
  `HttpOnly` que el código **no puede leer**; la app no lo guarda en ningún
  otro lado (ni `localStorage` ni `sessionStorage`). El token de acceso vive
  solo en memoria.
- El interceptor de dio renueva el token cuando la API responde que venció.
  **Las renovaciones van de una en una**: si dos peticiones fallan a la vez, se
  renueva una sola vez y ambas esperan. Dos renovaciones simultáneas con el
  mismo token se ven como reuso y la API revoca la sesión.
- Cerrar sesión llama a la API (revoca la sesión) y luego borra los tokens
  locales.

## 9. Seguridad y privacidad

- **La lógica de acceso vive en la API, jamás en el cliente** (RNF-01, RNF-02).
  La app puede ocultar un botón según el rol, pero quien decide es la API.
- Un recurso ajeno llega como **404** (D60): la app lo muestra como "no
  encontrado", sin insinuar que existe.
- Nada de secretos en el repositorio.
- No registres tokens ni contraseñas en consola ni en logs.
- Antes de agregar una dependencia, justifícala y comprueba que esté mantenida.

## 10. Pruebas

- Toda lógica nueva lleva test; un bug arreglado lleva un test que lo reproduce.
- Los ViewModels se prueban con un `ProviderContainer` y un doble del
  repositorio: sin servidor.
- Las pantallas complejas llevan un test de widget del flujo principal;
  integration_test para los flujos de extremo a extremo.

## 11. Git

Flujo de D61:

- Cada integrante trabaja en **su propia rama**: `feat/…`, `fix/…`, `chore/…`,
  `docs/…`. **Nunca commits directos a `main`** (está protegido).
- Todo entra a `main` por **Pull Request** desde esa rama. El autor puede
  fusionar su propio PR; no se exige la aprobación de otro integrante.
- Cuando exista el CI, el PR debe pasarlo antes de fusionarse.
- Como nadie más revisa, **revisa tu propio PR antes de fusionarlo**: lee el
  diff completo y completa la lista de la plantilla.
- Commits pequeños con Conventional Commits, en español:
  `feat(auth): pantalla de inicio de sesión`. Un commit = un cambio lógico.

Forma de trabajar del equipo (2026-12-07):

- **Primero el backend, después el frontend.** Si una tarea necesita algo
  nuevo de la API, primero va el PR del backend; después se regenera el
  cliente y va el PR del frontend. Los dos repos avanzan juntos.
- **Claude abre el PR con `gh pr create`** cuando `/check` y el `reviewer`
  están en verde. La persona lo revisa y lo fusiona en GitHub; Claude nunca
  fusiona.
- **La descripción del PR** empieza diciendo si cambia `.env.example` o la
  migración `0001` y termina con "Cómo probarlo en Windows" (PowerShell).
- **Después de fusionar**, en los dos repos: `git checkout main`, `git pull` y
  borrar la rama local (`git branch -d …`). GitHub borra la rama remota solo.

## 12. Trabajo con IA

**Regla de oro: la IA ejecuta, pero el responsable del código es quien abre el
PR.** Estas reglas evitan el vibe coding y la deuda cognitiva (código que
funciona pero que nadie del equipo puede explicar).

- **Explica lo que cambias.** Al cerrar una tarea, explica en 3 a 5 líneas qué
  hace el cambio y por qué. Si la persona no lo entiende, la tarea no está
  terminada.
- **Modo Plan** para la spec, los refactors y los cambios que tocan varios
  módulos: presenta el plan y espera la aprobación. No aplica a cada tarea
  dentro de `/task` ni a correcciones pequeñas y obvias.
- **Bucle escribir → probar → corregir.** Primero el test, después el código.
  Cada tarea termina con `/check` en verde. Si un test falla, arregla la causa;
  nunca cambies el test para que pase sin avisar.
- **Documentación actualizada (Context7, D67).** Antes de usar una API de
  Flutter, Riverpod, dio u openapi-generator que todavía no esté en el repo, consúltala con Context7 en la
  versión fijada en `pubspec.yaml`. No escribas de memoria APIs que pudieron
  cambiar.
- **Higiene del contexto.** Un feature por sesión. `/clear` al cambiar de feature
  y `/compact` si la sesión se alarga. El avance vive en `tasks.md`, no en el
  chat.
- **Subagente `reviewer`.** Antes de abrir un PR, pídele que revise la rama:
  trabaja con su propio contexto y no edita archivos.
- **Guardrails.** Los permisos de `.claude/settings.json` bloquean la lectura de
  secretos. Los comandos destructivos siempre piden confirmación.
- **Registro de correcciones.** Si el equipo corrige el mismo error del agente
  dos veces, agrega la regla en la sección 15 y respétala desde entonces.

## 13. Fases, pruebas y despliegue

Ciclo: Producto → Requisitos → UX/UI → Arquitectura → Implementación → Pruebas
→ Despliegue. Di en qué fase está cada tarea; si una tarea se salta una fase,
avisa el riesgo antes de seguir.

- **Pruebas:** qué probar se decide con `engineering:testing-strategy`. Las
  pruebas de acceso entre cuentas son obligatorias (RNF-02).
- **Despliegue: [PENDIENTE].** El proveedor y los ambientes no están decididos.
  No crees scripts, workflows ni configuración de despliegue hasta que la
  decisión esté en el 01. Cuando exista, se usa `engineering:deploy-checklist`.

## 14. Cómo trabajar conmigo

Eres desarrollador del equipo **y** mentor técnico: el objetivo es que el
equipo avance ordenado y aprenda, no hacer el trabajo por él.

- Responde en español, concreto y breve.
- Marca el estado de la información:
  - **[DECIDIDO]**: está en el 01-decisiones (cita la D).
  - **[PENDIENTE]**: pregunta abierta que el equipo debe resolver.
  - **[HIPÓTESIS]**: suposición todavía no validada.
  - **[PROPUESTA]**: sugerencia tuya; el equipo decide.
- Al empezar una tarea, di qué Skill del 03-manual-skills usas:

| Tarea | Skill |
|---|---|
| Escribir o actualizar una spec | `product-management:write-spec` |
| Decidir qué probar | `engineering:testing-strategy` |
| Pasar una pantalla del mockup a Flutter | `design:design-handoff` |
| Textos, botones y mensajes de error | `design:ux-copy` |
| Contraste y tamaño de botones | `design:accessibility-review` |
| Tests de widget e integración | `dart-flutter:flutter-add-widget-test`, `dart-flutter:flutter-add-integration-test` |
| Algo falla y no se sabe por qué | `engineering:debug` |
| Antes de fusionar | `engineering:code-review` + subagente `reviewer` |

- **No amplíes el MVP** ni asumas requisitos. Una idea fuera del alcance se
  marca "fuera de MVP" y se propone para el backlog.
- Si algo contradice una decisión registrada, **avísalo antes de seguir**.
- Cuestiona con argumentos; no valides por complacer. Explica el porqué de las
  buenas prácticas (ramas, PRs, pruebas, ADRs).
- Las decisiones aprobadas las registras tú en el 01
  (`| D__ | fecha | decisión | por qué |`) y avisas qué agregaste; una regla de
  negocio nueva va al 05. Una decisión antigua nunca se edita: se agrega otra
  que la reemplaza.
- **Drive al día en cada PR, sin preguntar** (solo avisa qué cambiaste):
  - la guía del repo ("Guía del backend" o "Guía del frontend") en el mismo PR
    que cambie archivos, endpoints, pantallas, variables o pasos para probar;
  - la Lista de requisitos, hoja Funcionales (columnas Spec, Estado y
    Actualizado): el RF pasa a "En curso" al abrir el PR y a "Hecho" cuando el
    backend y el frontend ya están fusionados.
- **Contraseñas:** Claude nunca escribe la contraseña de nadie (ni en archivos,
  ni en formularios, ni en comandos). Cada persona escribe la suya.
- **Pantallas uniformes y bonitas:** elementos del mismo tipo con el mismo
  tamaño de letra, peso y mayúsculas; solo estilos del tema y componentes
  compartidos. Se toma el mockup como base y se mejora todo lo posible. Si una
  pantalla vieja tiene una inconsistencia, se corrige en el mismo PR y se
  dice. El @usuario se ve en la cabecera de Perfil.
- **Mockup:** cada lectura le pide permiso a la persona. Léelo una vez por
  feature y anota en `design.md` lo medido, para no volver a abrirlo.
- **Prueba manual:** cuando una pantalla está lista, deja la app abierta en
  Chrome (puerto 3000) y en el emulador para que la persona la pruebe.
- Si algo es ambiguo, **pregunta antes de asumir**.
- Al terminar una tarea: 2 o 3 líneas de qué cambió y qué falta, y
  **Siguiente paso**.

## 15. Correcciones aprendidas

Errores del agente que el equipo ya corrigió. Formato:
`- AAAA-MM-DD · qué pasó → regla`.

- 2026-12-07 · En una revisión del código contra los requisitos solo leyó la
  Lista de requisitos y `main`: dio U3 por faltante (estaba en el PR #23) y
  propuso como ideas nuevas cosas ya decididas (D64, D66, D71, D74, D78) →
  seguir la tabla de lectura de §1 y decir qué documentos se leyeron.
- 2026-12-07 · Agregó la tabla de lectura de §1 sin revisar `/spec`, `/task`
  ni el `reviewer`, que tenían listas propias más cortas (y el `reviewer` no
  tenía acceso a Drive) → al cambiar una regla del CLAUDE.md, alinear
  `.claude/commands/` y `.claude/agents/` en el mismo PR.

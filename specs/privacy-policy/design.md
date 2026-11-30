# Política de privacidad en la app — diseño

MVVM con Riverpod (D13, D57). Tema de `specs/auth/design.md` §3. Sin
dependencias nuevas.

## Datos

- Cliente regenerado cuando el backend de la política esté en `main`.
- `lib/repositories/legal_repository.dart`: `LegalRepository.privacyPolicy()`
  → `PrivacyPolicy(version, text)`. Los errores pasan por `ApiError`.

## ViewModel

`lib/view_models/legal/privacy_policy_view_model.dart`:
`AsyncNotifierProvider.autoDispose`, sin reintentos automáticos;
`retry()` vuelve a pedir.

## Texto

`lib/views/legal/policy_markdown.dart` dibuja el subconjunto de Markdown que
entrega el backend:

- `#` y `##` → títulos (Fraunces) con semántica de encabezado;
- líneas con `- ` → viñetas;
- `**negrita**` → negrita;
- lo demás → párrafos.

Lo que no reconoce se muestra como texto tal cual. Así no se agrega un paquete
de Markdown para cuatro elementos.

## Pantalla

`lib/views/legal/privacy_policy_view.dart`, ruta `/privacy`:

- Pública, con o sin sesión, como los enlaces del correo en `app_router.dart`.
- Barra superior "Política de privacidad" con flecha atrás (`pop`, o Iniciar
  sesión si se abrió directo).
- Bajo el título: "Versión 2026-11-borrador".
- Texto con desplazamiento, ancho máximo de 420 px como auth.
- Cargando: la rueda. Error: "No pudimos cargar la política." y
  "Reintentar".

## Registro 2

- La casilla pasa a un `Text.rich`: "Acepto la " + enlace "política de
  privacidad" + " y el tratamiento de mis datos personales.".
- El enlace abre `/privacy` con `push`, así el registro queda debajo con lo
  escrito.
- Tocar el resto de la frase sigue marcando la casilla.

## Pruebas

- Renderizador:
  - títulos, viñetas y negritas;
  - texto sin Markdown;
  - semántica de encabezado.
- Repositorio con un dio falso.
- ViewModel: carga, error y `retry()`.
- Widget tests:
  - pantalla con datos, cargando y con error;
  - **el enlace de Registro 2 abre la política y al volver lo escrito sigue
    ahí**;
  - tocar la frase marca la casilla.
- Ruta pública en `app_router_test`.
- Manual en Chrome y en el emulador.

## Riesgos

- **Texto borrador:** dice "BORRADOR NO REVISADO POR UN ABOGADO" en su
  primera línea (D84).
- **Enlace dentro de la fila de la casilla:**
  - es un `WidgetSpan` con su propio `InkWell`, que gana sobre el toque de la
    fila: abrirlo no marca la casilla;
  - mide al menos 24 px de alto (WCAG 2.5.8); la fila mide 44 px;
  - se alcanza con Tab y se abre con Enter en web;
  - mientras se envía el registro no abre nada, como el resto de la fila.
- **Lector de pantalla:** la casilla lleva la frase completa como etiqueta y
  el texto de alrededor no se lee dos veces. El enlace queda como nodo propio
  de tipo enlace.
- **Ruta con `push`:** la ruta del router (y la URL en web) sigue siendo la
  del registro mientras la política está encima. No es un error; las pruebas
  miran la pantalla.
- **Límites de `PolicyMarkdown`:** una línea que sigue a una viñeta sin `- `
  es un párrafo aparte; `###`, `* ` y `1. ` se muestran tal cual. El texto del
  backend no usa nada de eso.
- **Carpeta `legal`:** CLAUDE.md §5 nombra las features como los módulos del
  backend, y allí la política vive en `auth`. Aquí va en
  `views/legal/` y `view_models/legal/`, como el grupo de la API
  (`/api/v1/legal`, `LegalApi`) y como se aprobó esta spec.
  **[PROPUESTA]** registrar en el 01 que una feature de la app puede seguir
  el grupo de la API cuando no coincide con el módulo.

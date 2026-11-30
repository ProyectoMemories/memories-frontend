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
- **Toque en el enlace dentro de la fila de la casilla:** el enlace es un
  `TextSpan` con su propio `TapGestureRecognizer`, que gana sobre el toque de
  la fila: abrirlo no marca la casilla. La fila mide 44 px de alto, pero el
  área del enlace es la de su línea de texto.
- **Lector de pantalla:** con el enlace, el texto se reparte en partes. La
  casilla lleva la frase completa como etiqueta, el texto de alrededor no se
  lee dos veces y el enlace queda como nodo de enlace propio.
- **Ruta con `push`:** la ruta del router sigue siendo la del registro
  mientras la política está encima; las pruebas miran la pantalla.

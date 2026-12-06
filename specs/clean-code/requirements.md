# Clean Code en la app — requisitos

Estado: **aprobada** (2026-12-06, Victor Vergara en el chat). Es un refactor:
la app se ve y funciona igual.

- Fuente: CLAUDE.md §7 (Clean Code, SOLID con criterio), D13 y D57 (MVVM).
- Motivo: en `lib/views/` se repiten bloques de widgets y cada formulario
  maneja su estado de una forma distinta.

## HU-01 · Lo repetido vive en un solo lugar

Como integrante del equipo, quiero que un cambio de estilo o de
comportamiento común se haga en un solo archivo.

- **Dado** el nombre y los apellidos, **cuando** se muestran en Registro 1 y
  en Editar perfil, **entonces** salen del mismo widget.
- **Dado** el error general de un formulario, el "atrás" desactivado mientras
  se envía o el aviso de campos con error al lector de pantalla, **cuando** una
  pantalla de formulario los usa, **entonces** los resuelve el componente
  común y no cada pantalla.
- **Dado** un mensaje de error con "Reintentar", **cuando** aparece en
  cualquier pantalla, **entonces** se ve igual en todas.
- **Dado** el ancho máximo de una pantalla, los espacios entre bloques o un
  tamaño de letra, **cuando** se escriben, **entonces** salen de constantes y
  del tema, no de números sueltos.

## HU-02 · Cada formulario guarda su estado igual

- **Dado** cualquier ViewModel de formulario, **cuando** guarda o falla,
  **entonces** su estado tiene la misma forma: si está enviando, los errores
  por campo y el error general.

## HU-03 · Funciones y archivos cortos

- **Dado** `login_view.dart` y `birth_date_sheet.dart`, **cuando** se leen,
  **entonces** están divididos en partes con un solo propósito, y el formato
  de fechas vive en su propio archivo.

## HU-04 · El analizador ayuda

- **Dado** el CI, **cuando** corre `flutter analyze`, **entonces** revisa
  reglas más estrictas que las de `flutter_lints` (ver design).

## Criterio de terminado

- Las pantallas se ven y se comportan igual: `flutter test` e
  `integration_test` (Chrome y emulador) pasan sin cambiar lo que comprueban.
- CLAUDE.md §7 dice las reglas nuevas.

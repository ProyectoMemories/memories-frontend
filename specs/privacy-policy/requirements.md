# Política de privacidad en la app — requisitos

Estado: **aprobada** (2026-11-29)

- Fuente: 05-reglas-de-negocio (RN-49, RN-50, RN-51), 01-decisiones (D65,
  D84).
- Backend: `memories-backend/specs/privacy-policy`:
  `GET /api/v1/legal/privacy-policy` → `{version, text}`.
- Texto: borrador de Drive "Política de privacidad — borrador 2026-11 (no
  revisado por un abogado)". No se usa con personas reales hasta tener la
  versión aprobada.

## HU-01 · Leer la política antes de aceptarla (RN-50)

Como persona que crea su cuenta, quiero leer la política de privacidad que
acepto.

- **Dado** "Registro 2", **cuando** veo la casilla, **entonces** "política de
  privacidad" es un enlace (subrayado, color de acento) y el resto de la frase
  marca o desmarca la casilla, como hoy.
- **Dado** que toco el enlace, **cuando** se abre "Política de privacidad",
  **entonces** veo su versión y su texto con títulos, párrafos, listas y
  negritas. Al volver, lo que escribí en el registro sigue ahí y la casilla
  sigue como estaba.
- **Dado** que la política todavía carga, **cuando** abro la pantalla,
  **entonces** veo que está cargando. Si falla, veo "No pudimos cargar la
  política." con "Reintentar".
- **Dado** que la página es pública, **cuando** la abro con o sin sesión (por
  ejemplo, `/privacy` en el navegador), **entonces** se ve igual.
- **Dado** un lector de pantalla, **cuando** recorre la página, **entonces**
  los títulos se leen como títulos y el enlace de la casilla como enlace.

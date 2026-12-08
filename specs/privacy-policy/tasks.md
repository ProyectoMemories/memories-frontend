# Política de privacidad en la app — tareas

Rama: `feat/privacy-page`. Una tarea por commit; `/check` en verde.

- [x] Cliente regenerado con `GET /legal/privacy-policy` (backend en `main`) · test: `flutter analyze` pasa
- [x] `LegalRepository` y `PrivacyPolicy` · tests con un dio falso
- [x] Renderizador `PolicyMarkdown` · tests de títulos, viñetas, negritas y semántica
- [x] `privacyPolicyProvider` y pantalla `/privacy` (pública) · tests del ViewModel, widget tests y ruta
- [x] Enlace en la casilla de Registro 2 · widget tests: abre la política y al volver lo escrito sigue
- [x] README, `specs/auth` (quita el [PENDIENTE] de la casilla) y guía del frontend en Drive
- [x] Prueba manual en Chrome (puerto 3000) y en el emulador (2026-12-07)

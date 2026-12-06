# Clean Code en la app — tareas

Rama `refactor/views-clean-code`. Una tarea por commit; `flutter analyze` y `flutter test` en verde en cada una.

- [x] Reglas nuevas en `analysis_options.yaml` y lo que marquen · test: `flutter analyze` limpio
- [ ] `AppLayout`, `AppSpacing` y `CenteredColumn` en las pantallas · tests de widgets existentes
- [ ] `FormStatus` y los estados de los ViewModels de formulario · tests de ViewModels
- [ ] `AuthFormScaffold` con `barTitle`, `isBusy` y `errorMessage`; `announceIfFieldErrors` · widget tests de cada formulario
- [ ] `NameFields` en Registro 1 y Editar perfil · widget tests de registro y de Editar perfil
- [ ] `RetryMessage` en Correo verificado, la política y la cabecera de Perfil · widget tests
- [ ] CLAUDE.md §7 con las reglas; `integration_test` en Chrome y en el emulador; guía del frontend en Drive

PR siguiente (`refactor/split-long-views`, HU-03):

- [ ] `login_view.dart` en partes; `birth_date_sheet.dart` en partes, con el formato de fechas en su propio archivo

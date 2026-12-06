# Clean Code en la app — tareas

Rama `refactor/views-clean-code`. Una tarea por commit; `flutter analyze` y `flutter test` en verde en cada una.

- [x] Reglas nuevas en `analysis_options.yaml` y lo que marquen · test: `flutter analyze` limpio
- [x] `AppLayout`, `AppSpacing` y `MaxWidthBox` en las pantallas · tests de widgets existentes
- [x] `FormStatus` y los estados de los ViewModels de formulario · tests de ViewModels
- [x] `AuthFormScaffold` con `barTitle`, `isBusy` y `errorMessage`; `announceIfFieldErrors` · widget tests de cada formulario
- [x] `NameFields` en Registro 1 y Editar perfil · widget tests de registro y de Editar perfil
- [x] `RetryMessage` en la política y la cabecera de Perfil · widget tests
- [x] CLAUDE.md §7 con las reglas; `integration_test` en Chrome y en el emulador; guía del frontend en Drive

PR siguiente (`refactor/split-long-views`, HU-03):

- [ ] `login_view.dart` en partes; `birth_date_sheet.dart` en partes, con el formato de fechas en su propio archivo
- [ ] `widgets/auth_layouts.dart` (369 líneas, 6 widgets públicos) en un archivo por pieza: `auth_top_bar.dart`, `auth_form_scaffold.dart`, `auth_message_scaffold.dart`, `auth_page_scaffold.dart`…
- [ ] Revisar `register_view_model.dart` (215) y `edit_profile_view_model.dart` (182): partir solo si hay una parte con otro propósito

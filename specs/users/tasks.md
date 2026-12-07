# Users en la app — tareas

Una tarea por commit; cada una con su test y `/check` en verde. Spec aprobada
el 2026-11-28.

## U1 · Nombre en Inicio y Perfil (`feat/profile-name`)

- [x] Cliente regenerado con `GET /users/me` (`packages/generate_memories_api.ps1`) · test: `flutter analyze` pasa
- [x] `UsersRepository.myProfile()` y `Profile` (`displayName`, `initials`) · tests con un doble de dio
- [x] `myProfileProvider` que sigue la sesión · tests: sin sesión no pide; cambiar de cuenta muestra la nueva; `retry()`
- [x] Saludo con el nombre en Inicio · widget tests: con nombre, cargando y con error
- [x] `ProfileHeader` en Perfil · widget tests: datos, cargando, error con "Reintentar" y semántica
- [x] README (cómo probarlo) y nota en `specs/auth` (HU-07 y riesgos ya no esperan a `users`)
- [x] Prueba manual en Chrome (puerto 3000) y en el emulador con las dos cuentas de prueba

## U2 · Editar perfil (`feat/profile-edit`, D83)

- [x] Cliente regenerado con `PATCH /users/me` y `PATCH /auth/username` (backend PR #28 en `main`) · test: `flutter analyze` pasa
- [x] `UsersRepository.updateMyProfile` y `AuthRepository.changeUsername` · tests con un dio falso
- [x] `EditProfileViewModel` y `profileNoticeProvider` · tests: sin cambios, orden, 409, falla a medias, recarga (el cambio de cuenta está en el widget test)
- [x] Pantalla "Editar perfil" y ruta `/profile/edit` · widget tests (incluye cambio de cuenta y atrás bloqueado mientras guarda)
- [x] Fila "Editar perfil" en Perfil y aviso "Perfil actualizado" · widget tests
- [x] `integration_test`: editar perfil en el recorrido; README y guía del frontend en Drive
- [ ] Prueba manual en Chrome (puerto 3000) y en el emulador

## U3 · Desactivar mi cuenta (`feat/users-deactivate`, RF-25, RN-68, D87)

- [ ] Cliente regenerado con `POST /api/v1/auth/account/deactivate` (backend PR #32 en `main`) · `flutter analyze` pasa
- [ ] `AuthRepository.deactivateAccount` y `SessionNotifier.deactivateAccount` · tests con un dio falso y del notifier
- [ ] `DeactivateAccountViewModel` · tests del ViewModel
- [ ] `showAppSheet` (hoja única) y `icon` en los botones; la hoja de la fecha la usa · widget tests existentes en verde
- [ ] Fila "Desactivar cuenta" con subtítulo y hoja "¿Desactivar tu cuenta?" · widget tests
- [ ] `integration_test` con desactivar y volver a entrar; README y guía del frontend en Drive
- [ ] Prueba manual en Chrome (puerto 3000) y en el emulador

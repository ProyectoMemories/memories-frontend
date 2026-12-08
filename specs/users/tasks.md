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
- [x] Prueba manual en Chrome (puerto 3000) y en el emulador

## U3 · Desactivar mi cuenta (`feat/users-deactivate`, RF-25, RN-68, D87)

- [x] Cliente regenerado con `POST /api/v1/auth/account/deactivate` (backend PR #32 en `main`) · `flutter analyze` pasa
- [x] `AuthRepository.deactivateAccount` y `SessionNotifier.deactivateAccount` · tests con un dio falso y del notifier
- [x] `DeactivateAccountViewModel` · tests del ViewModel
- [x] `showAppSheet` (hoja única) y `icon` en los botones; la hoja de la fecha la usa · widget tests existentes en verde
- [x] Fila "Desactivar cuenta" con subtítulo y hoja "¿Desactivar tu cuenta?" · widget tests
- [x] `integration_test` con desactivar y volver a entrar; README y guía del frontend en Drive
- [x] Prueba manual en Chrome (puerto 3000) y en el emulador

## U4 · Eliminar mi cuenta (`feat/users-delete`, RF-26, RN-14, RN-15, D88) y dos ajustes

- [x] Cliente regenerado con `POST /api/v1/auth/account/delete` (`CurrentPasswordRequest`) · `flutter analyze` pasa
- [x] `AuthRepository.deleteAccount` y `SessionNotifier.deleteAccount` · tests
- [x] `DeleteAccountViewModel` · tests
- [x] `CloseAccountSheet` y `CloseAccountViewModel` compartidos; `isDanger` en `PrimaryButton` y en la fila · widget tests de desactivar en verde
- [x] Fila "Eliminar cuenta" y hoja "¿Eliminar tu cuenta?" · widget tests
- [x] Enlace "¿No te llegó el correo de verificación?" y texto de "Revisa tu correo" sin correo · widget tests
- [x] Política a 720 px en PC · widget test
- [x] `integration_test` con eliminar y cancelar; README y guía del frontend en Drive
- [x] Prueba manual en Chrome (puerto 3000) y en el emulador (2026-12-07)

## U5 · Administración del superusuario (`feat/users-admin`, RF-15, RN-02, RN-16, RN-17, D91)

- [x] Cliente regenerado con `/api/v1/admin/accounts` e `is_superuser` (backend PR #38 en `main`) · `flutter analyze` pasa
- [x] `Profile.isSuperuser` y `AdminRepository` (`Account`, `AccountPage`) · tests con un dio falso
- [x] `AccountsViewModel` (búsqueda con espera, `loadMore`, `reload`) · tests
- [x] `AccountActionViewModel` y mensajes de error · tests
- [x] Fila "Administración" en Perfil, solo para el superusuario · widget tests
- [x] Pantalla "Administración" y ruta `/profile/admin` · widget tests (lista, vacía, error, "Cargar más", sin ser superusuario)
- [x] Hoja de la cuenta (suspender, levantar, superusuario, se eliminará) · widget tests
- [x] README y guía del frontend en Drive
- [x] U5c: cliente regenerado con `status` y `superuser` (backend PR #39) · fila de filtros · `AccountsFilter` en el ViewModel · tests del repositorio, del ViewModel y de la pantalla
- [x] U5c: confirmar la suspensión escribiendo el usuario (`confirmsUsername`) y sin "Le avisamos por correo" para una cuenta sin verificar (D92) · tests
- [x] Prueba manual en Chrome (puerto 3000) y en el emulador, con una cuenta de `superusers.json` (2026-12-07)


# Auth en la app — tareas

Una tarea por commit; cada una con su test y `/check` en verde. Un PR por paso
(F3 a F7). No se empieza hasta que el equipo apruebe la spec y las cuatro
decisiones de `design.md` §2.

## F3 · Cliente de la API (`feat/api-client`)

- [x] Script o comando documentado que genera `packages/memories_api` con la
      imagen fijada de openapi-generator (`dart-dio`) desde
      `http://localhost:8001/openapi.json` · test: el paquete compila y
      `flutter analyze` pasa
- [x] La app depende del paquete local · test: un test crea el cliente con la
      `API_BASE_URL` de `app_config.dart`
- [x] README y CLAUDE.md §4: cómo regenerar el cliente cuando cambia la API

## F4 · Sesión (`feat/auth-session`)

- [x] `TokenStore`: Android con `flutter_secure_storage`; web solo en memoria ·
      tests con un doble del almacenamiento
- [x] `AuthRepository`: login, refresh, logout, con errores propios por `code`
      (design §6) · tests con dio falso
- [x] Interceptor: renueva con `access_token_expired` y repite; una sola
      renovación a la vez · test: dos 401 simultáneos = un refresh
- [x] `SessionNotifier` (comprobando / con sesión / sin sesión) · test con
      `ProviderContainer`
- [x] Web: dio con `withCredentials: true` · test del adaptador configurado
- [x] `memoriesApiProvider` crea su propio `Dio` con timeouts explícitos (hoy
      usa los del generador: connect 5 s, receive 3 s) y solo el interceptor de
      sesión, sin los cuatro de autenticación que agrega el cliente generado ·
      test de las opciones y los interceptores configurados

## F5 · Iniciar sesión (`feat/auth-login`) · cierra P20

- [x] Tema (`lib/views/theme/`) con los tokens de design §3 y las fuentes
      confirmadas · test: el `ThemeData` usa los tokens
- [x] Componentes compartidos (campo, campo de contraseña, botones, aviso) ·
      widget tests
- [x] `go_router` con redirecciones según `SessionNotifier` · tests de rutas
- [x] Pantalla y `LoginViewModel` · tests del ViewModel y widget test del flujo
- [x] Inicio y Perfil provisionales; cerrar sesión · tests
- [x] Android: tráfico sin cifrar solo en `debug` · se comprueba con el
      emulador
- [x] Prueba manual en Chrome (puerto 3000) y en el emulador contra el Docker
      del backend; README actualizado

## F6 · Registro y verificación (`feat/auth-register`)

- [x] Botón "Crear cuenta" en Iniciar sesión (F5 no lo muestra porque la
      pantalla no existía) · widget test
- [x] Login con `email_not_verified` lleva a "Revisa tu correo" en vez del
      aviso de F5 · test del ViewModel
- [x] "Prueba en N segundos" descuenta en vivo y desaparece al llegar a
      cero (pedido en la prueba manual de F5) · test del ViewModel
- [x] `RegisterViewModel` (dos pasos, edad, usuario D40) · tests
- [x] Pantallas Registro 1, Registro 2 y Menor de 14 · widget tests
- [x] Revisa tu correo y reenviar · tests
- [x] `/verify-email?token=` · tests de verificado y vencido
- [x] Prueba manual: registro real y enlace desde Mailpit

## F7 · Contraseñas (`feat/auth-password`)

- [x] Enlace "¿Olvidaste tu contraseña?" en Iniciar sesión (F5 no lo
      muestra porque la pantalla no existía) · widget test
- [x] Recuperar contraseña y aviso de enlace enviado · tests
- [x] `/reset-password?token=` (no coinciden, vencido, listo) · tests
- [x] Fila "Cambiar contraseña" en Perfil (F5 no la muestra porque la
      pantalla no existía) y la pantalla (actual incorrecta, listo) · tests
- [x] `integration_test` del recorrido completo contra el backend local
      (emulador; en Chrome desde D85, con `chromedriver`)
- [x] Prueba manual de todo auth en Chrome y en el emulador (D78)

## F8 · Enlaces del correo en Android (`feat/android-links`, D65)

- [x] `intent-filter` de debug para `http://localhost:3000` (`/verify-email`, `/reset-password`) · se comprueba con `adb shell am start` en el emulador
- [x] Test de `redirectFor` para las dos rutas en un arranque en frío (el enlace llega completo); arreglo de `redirectFor`
- [x] README (cómo entregar el enlace con `adb`) y guía del frontend en Drive (fila de enlaces)
- [x] Prueba en el emulador con un enlace real de Mailpit, con la app abierta y cerrada: llega a "Correo verificado"

## F9 · Fecha de nacimiento con ruedas (design §4, Registro)

Pedido por Joey el 2026-12-02 (el calendario de Material no se veía
interactivo ni amigable). Falta que el equipo lo revise en el PR.

- [x] Hoja `showBirthDateSheet` con ruedas Día, Mes y Año, fecha en grande y
      edad · widget tests: arranca sin fecha y "Usar esta fecha" desactivado;
      al mover una rueda se activa y devuelve la fecha; 31 de febrero se
      ajusta; no pasa de hoy; menos de 14 lo avisa; lector de pantalla
- [x] `AppDateField` abre la hoja en vez del calendario de Material · tests
      del registro y del `integration_test` eligen la fecha con las ruedas
- [x] Revisión (reviewer): arrastre con mouse en web, flechas con foco,
      tocar el valor del centro elige, anuncio de la edad y `ageFor` en el
      ViewModel · tests: recorte de mes y bisiestos con hoy = 17/05/2026,
      teclado, mouse, centro, `ageFor` y `ageNote`
- [x] `integration_test` en Chrome y en el emulador (2026-12-06)
- [ ] Captura en Chrome a 390 × 844 (hecha) y prueba manual en el emulador


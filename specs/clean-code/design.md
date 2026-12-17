# Clean Code en la app — diseño

Refactor sin cambios visibles. Se hace en dos PR: este (`refactor/views-clean-code`, HU-01, HU-02 y HU-04) y otro para partir las pantallas largas (HU-03).

## Estado común de los formularios (HU-02)

`lib/view_models/form_status.dart`:

```dart
@immutable
class FormStatus<F extends Enum> {
  const FormStatus({this.isSending = false, this.errors = const {}, this.errorMessage});
  final bool isSending;            // enviando: campos, atrás y botón quietos
  final Map<F, String> errors;     // error de cada campo
  final String? errorMessage;      // error que no es de un campo
  bool get hasFieldErrors => errors.isNotEmpty;
}
```

- Sin datos extra, el estado es un alias: `typedef ChangePasswordState = FormStatus<ChangePasswordField>`. Lo mismo para Recupera tu contraseña, Revisa tu correo y Editar perfil.
- Con datos extra, el estado extiende `FormStatus`:
  - `LoginState`: cuenta sin verificar y anuncio de la cuenta regresiva;
  - `RegisterState`: los datos del paso 1;
  - `ResetPasswordState`: enlace inválido y cierre de la sesión abierta.
- Los campos de cada formulario son un `enum` (`ChangePasswordField.current`, …), como ya hacen Registro y Editar perfil.
- En el mismo archivo:
  - `callApi(request, when)` llama a la API y devuelve el `ApiError`, o null si salió bien. Un fallo que no es de la API se reporta y llega como `unknown`. Reemplaza el `try`/`on ApiError`/`catch` que repetía cada ViewModel; algunos además reescribían `reportUnexpected` a mano.
  - El mixin `SetIfMounted` reemplaza el `_set` (`if (ref.mounted) state = …`) que repetía cada uno.

## Componentes compartidos (HU-01)

| Pieza | Dónde | Reemplaza |
|---|---|---|
| `AuthFormScaffold` con `barTitle`, `onBack`, `isBusy` y `errorMessage` | `widgets/auth_form_scaffold.dart` (ver HU-03) | el `AuthTopBar` armado en cada pantalla, el `goBack = enabled ? … : null` y el `if (state.errorMessage case …)` al final |
| `announceIfFieldErrors(context, status)` | `widgets/form_error_text.dart` | las tres formas de "si hay errores, anunciarlos" |
| `FormMessage(errorMessage)` | `widgets/form_error_text.dart` | el `if (state.errorMessage case …) ...[SizedBox, FormErrorText]` de los formularios que no usan `AuthFormScaffold` (Recupera tu contraseña, Revisa tu correo). Iniciar sesión se queda con el suyo: va con otro espacio y con el anuncio de la cuenta regresiva |
| `NameFields` (nombre, apellido paterno, apellido materno · opcional) | `widgets/name_fields.dart` | los tres campos repetidos en Registro 1 y Editar perfil |
| `RetryMessage` (mensaje y "Reintentar"; `inline` para tarjetas) | `widgets/retry_message.dart` | los dos `_LoadError` de la política y de la cabecera de Perfil. "No pudimos verificar" se queda: es una pantalla de aviso con botón principal |
| `MaxWidthBox` y `AppLayout` (720 para todo; 420 solo Iniciar sesión) | `widgets/max_width_box.dart`, `theme/app_layout.dart` | los `ConstrainedBox(maxWidth: …)` sueltos |
| `CenteredScrollArea` y `centeredSide` (la lista ocupa la ventana y el contenido se centra en 720) | `widgets/max_width_box.dart` | envolver una lista en `MaxWidthBox`, que en PC deja la barra de desplazamiento pegada al contenido (albums design §13) |
| `AppSpacing.betweenFields` (12) y `AppSpacing.beforeMessage` (14) | `theme/app_layout.dart` | los espacios entre campos y antes del error general; con `FormMessage` y `NameFields` el segundo queda en un solo lugar. Los que salen una vez se quedan donde están |

Los tamaños de letra escritos a mano (10) son todos distintos y salen una sola vez, medidos del mockup en su contexto. No hay repetición que juntar: se quedan. Uno nuevo que se repita va al tema.

## Archivos largos (HU-03, PR `refactor/split-long-views`)

| Antes | Después |
|---|---|
| `widgets/auth_layouts.dart` (369 líneas, 6 widgets) | Un archivo por pieza: `auth_top_bar.dart` (barra y `StepProgress`), `auth_form_scaffold.dart`, `auth_message_scaffold.dart`, `auth_page_scaffold.dart`, `icon_tile.dart` y `system_back.dart` (`SystemBack`, antes privado). `auth_layouts.dart` queda como índice de `export`, así las pantallas no cambian sus imports. `SystemBack` no se exporta: solo lo usan los tres scaffolds |
| `widgets/birth_date_sheet.dart` (472) | La hoja con su estado (220, con `_wheels()` aparte); `date_wheels.dart` (`DateWheels` y `DateWheel`, antes privados); `birth_date_preview.dart` (`BirthDatePreview` y el `typedef DateNote`, que la hoja reexporta para no importarse en círculo) y `spanish_dates.dart` (`spanishMonths` y `longDate`) |
| `auth/login_view.dart` (280) | `build` con `_fields`, `_actions` y `_LoginTitle` (172); las polaroids en `auth/polaroid_header.dart` |

Se quedan enteros, con la razón en `tasks.md`: `register_view_model.dart` (215) y `edit_profile_view_model.dart` (182).

## Analizador (HU-04)

Además de `flutter_lints`, `analysis_options.yaml` activa:

- `prefer_final_locals` y `prefer_final_in_for_each`;
- `avoid_redundant_argument_values`;
- `unnecessary_lambdas`;
- `use_named_constants`;
- `prefer_single_quotes`;
- `directives_ordering`;
- `always_declare_return_types`;
- `avoid_dynamic_calls`;
- `cancel_subscriptions` y `close_sinks`.

Dart no trae un límite de largo de funciones gratuito. Esa regla queda en CLAUDE.md §7 y la revisa el subagente `reviewer`.

## Riesgos

- **Que algo se vea distinto.** Los widget tests y el `integration_test` buscan por texto y por etiqueta: si pasan sin cambiar lo que comprueban, el comportamiento es el mismo.
- **Tests que leen campos del estado** (por ejemplo `state.newPasswordError`): pasan a `state.errors[ChangePasswordField.newPassword]`. Cambia cómo se lee, no lo que se comprueba.

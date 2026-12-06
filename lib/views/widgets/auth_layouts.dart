import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'form_error_text.dart';
import 'max_width_box.dart';

/// Barra superior del registro: flecha atrás, título al centro.
class AuthTopBar extends StatelessWidget {
  const AuthTopBar({super.key, required this.title, required this.onBack});

  final String title;

  /// null mientras algo se envía: volver dejaría el envío sin respuesta.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Volver',
            iconSize: 22,
            constraints: const BoxConstraints.tightFor(width: 46, height: 46),
            icon: const Icon(Icons.chevron_left, color: AppColors.textPrimary),
            onPressed: onBack,
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(fontSize: 15, color: AppColors.textPrimary),
            ),
          ),
          // Mismo ancho que la flecha, para que el título quede centrado.
          const SizedBox(width: 46),
        ],
      ),
    );
  }
}

/// Barra de progreso de pasos con "PASO N DE M" debajo.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final label = 'Paso $current de $total';
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  for (var step = 1; step <= total; step++) ...[
                    if (step > 1) const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: step <= current
                              ? AppColors.primary
                              : AppColors.progressTrack,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Text(
                label.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Formulario de varios campos (Registro, contraseñas, Editar perfil): barra
/// superior, contenido con scroll y el botón principal fijo abajo, como en el
/// mockup. Resuelve lo que todos repetían: "atrás" quieto mientras se envía y
/// el error general al final.
class AuthFormScaffold extends StatelessWidget {
  const AuthFormScaffold({
    super.key,
    required this.barTitle,
    required this.onBack,
    this.isBusy = false,
    this.progress,
    required this.title,
    required this.children,
    this.errorMessage,
    required this.footer,
  });

  /// Texto de la barra superior.
  final String barTitle;

  /// Lo que hacen la flecha y el botón atrás de Android (ver [_SystemBack]).
  final VoidCallback onBack;

  /// Enviando: la flecha y el atrás no hacen nada, porque no se sabría si el
  /// cambio se guardó.
  final bool isBusy;
  final Widget? progress;
  final String title;
  final List<Widget> children;

  /// Error general del formulario, bajo los campos (ver [FormMessage]).
  final String? errorMessage;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final back = isBusy ? null : onBack;
    return _SystemBack(
      onBack: back,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              MaxWidthBox(
                child: Column(
                  children: [
                    AuthTopBar(title: barTitle, onBack: back),
                    ?progress,
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: MaxWidthBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        ...children,
                        FormMessage(errorMessage),
                      ],
                    ),
                  ),
                ),
              ),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.divider)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                    child: MaxWidthBox(child: footer),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pantalla de aviso (Revisa tu correo, Menor de 14, Correo verificado):
/// ícono, título, texto y botones al fondo.
class AuthMessageScaffold extends StatelessWidget {
  const AuthMessageScaffold({
    super.key,
    required this.onBack,
    this.topBar,
    required this.icon,
    required this.title,
    required this.body,
    this.extra,
    this.actions = const [],
  });

  /// Lo que hace el botón atrás de Android (ver [_SystemBack]).
  final VoidCallback? onBack;
  final Widget? topBar;
  final IconData icon;
  final String title;

  /// Texto bajo el título; puede traer partes en negrita.
  final Widget body;

  /// Algo más bajo el texto, como el campo de correo para reenviar.
  final Widget? extra;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    // Con barra superior el mockup deja menos espacio arriba.
    final top = topBar == null ? 64.0 : 40.0;
    return _SystemBack(
      onBack: onBack,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              ?topBar,
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    // Llena la pantalla para dejar los botones al fondo, y hace
                    // scroll si no entran.
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(24, top, 24, 28),
                        child: MaxWidthBox(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Center(child: IconTile(icon: icon)),
                              const SizedBox(height: 18),
                              Semantics(
                                header: true,
                                child: Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall,
                                ),
                              ),
                              const SizedBox(height: 18),
                              DefaultTextStyle.merge(
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                                child: body,
                              ),
                              if (extra case final extra?) ...[
                                const SizedBox(height: 18),
                                extra,
                              ],
                              const Spacer(),
                              for (final action in actions) ...[
                                const SizedBox(height: 18),
                                action,
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Formulario corto (Recupera tu contraseña): barra superior y el contenido
/// con scroll, con el botón dentro del contenido, como en el mockup.
class AuthPageScaffold extends StatelessWidget {
  const AuthPageScaffold({
    super.key,
    required this.onBack,
    required this.topBar,
    required this.children,
  });

  /// Lo que hace el botón atrás de Android (ver [_SystemBack]).
  final VoidCallback? onBack;
  final Widget topBar;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return _SystemBack(
      onBack: onBack,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              MaxWidthBox(child: topBar),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                  child: MaxWidthBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Las pantallas de auth se abren con `go`, así que la pila tiene una sola
/// página: sin esto, el botón atrás de Android cerraría la app. Hace lo mismo
/// que la flecha de la pantalla; con [onBack] null (enviando) no hace nada.
class _SystemBack extends StatelessWidget {
  const _SystemBack({required this.onBack, required this.child});

  final VoidCallback? onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack?.call();
      },
      child: child,
    );
  }
}

/// Cuadro del ícono de los avisos (correo, candado). Es decoración.
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, this.size = 80});

  final IconData icon;

  /// 80 px en los avisos; 64 px en Recupera tu contraseña.
  final double size;

  @override
  Widget build(BuildContext context) {
    // Mismas proporciones que el cuadro de 80 px del mockup.
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.iconTile,
          borderRadius: BorderRadius.circular(size * 22 / 80),
        ),
        child: Icon(icon, size: size * 38 / 80, color: AppColors.primary),
      ),
    );
  }
}

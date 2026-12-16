import 'package:flutter/material.dart';

import 'icon_tile.dart';
import 'max_width_box.dart';
import 'system_back.dart';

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

  /// Lo que hace el botón atrás de Android (ver [SystemBack]).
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
    return SystemBack(
      onBack: onBack,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              if (topBar case final bar?) MaxWidthBox(child: bar),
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

import 'package:flutter/material.dart';

import 'max_width_box.dart';
import 'system_back.dart';

/// Formulario corto (Recupera tu contraseña): barra superior y el contenido
/// con scroll, con el botón dentro del contenido, como en el mockup.
class AuthPageScaffold extends StatelessWidget {
  const AuthPageScaffold({
    super.key,
    required this.onBack,
    required this.topBar,
    required this.children,
  });

  /// Lo que hace el botón atrás de Android (ver [SystemBack]).
  final VoidCallback? onBack;
  final Widget topBar;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SystemBack(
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

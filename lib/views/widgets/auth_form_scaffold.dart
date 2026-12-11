import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'auth_top_bar.dart';
import 'form_error_text.dart';
import 'max_width_box.dart';
import 'system_back.dart';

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
    this.title,
    this.isClose = false,
    required this.children,
    this.errorMessage,
    required this.footer,
  });

  /// Texto de la barra superior.
  final String barTitle;

  /// Lo que hacen la flecha y el botón atrás de Android (ver [SystemBack]).
  final VoidCallback onBack;

  /// Enviando: la flecha y el atrás no hacen nada, porque no se sabría si el
  /// cambio se guardó.
  final bool isBusy;
  final Widget? progress;

  /// Título grande sobre los campos; "Nuevo álbum" no lo tiene.
  final String? title;

  /// X en vez de flecha (ver [AuthTopBar.isClose]).
  final bool isClose;
  final List<Widget> children;

  /// Error general del formulario, bajo los campos (ver [FormMessage]).
  final String? errorMessage;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final back = isBusy ? null : onBack;
    return SystemBack(
      onBack: back,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              MaxWidthBox(
                child: Column(
                  children: [
                    AuthTopBar(title: barTitle, onBack: back, isClose: isClose),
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
                        if (title case final title?) ...[
                          Text(
                            title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                        ],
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

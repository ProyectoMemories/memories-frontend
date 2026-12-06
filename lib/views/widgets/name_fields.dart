import 'package:flutter/material.dart';

import '../theme/app_layout.dart';
import 'app_text_field.dart';

/// Nombre, apellido paterno y apellido materno · opcional, como en Registro 1
/// y Editar perfil (RN-07). Las mismas etiquetas y el mismo autocompletado en
/// las dos pantallas.
class NameFields extends StatelessWidget {
  const NameFields({
    super.key,
    required this.firstName,
    required this.paternalSurname,
    required this.maternalSurname,
    this.firstNameError,
    this.paternalSurnameError,
    this.maternalSurnameError,
    this.enabled = true,
    this.lastAction = TextInputAction.next,
  });

  final TextEditingController firstName;
  final TextEditingController paternalSurname;
  final TextEditingController maternalSurname;
  final String? firstNameError;
  final String? paternalSurnameError;
  final String? maternalSurnameError;
  final bool enabled;

  /// La tecla del teclado en el apellido materno: "listo" si es el último
  /// campo de texto de la pantalla.
  final TextInputAction lastAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: 'Nombre',
          controller: firstName,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.givenName],
          errorText: firstNameError,
          enabled: enabled,
        ),
        const SizedBox(height: AppSpacing.betweenFields),
        AppTextField(
          label: 'Apellido paterno',
          controller: paternalSurname,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.familyName],
          errorText: paternalSurnameError,
          enabled: enabled,
        ),
        const SizedBox(height: AppSpacing.betweenFields),
        AppTextField(
          label: 'Apellido materno · opcional',
          controller: maternalSurname,
          textInputAction: lastAction,
          errorText: maternalSurnameError,
          enabled: enabled,
        ),
      ],
    );
  }
}

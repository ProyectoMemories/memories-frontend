import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../view_models/users/deactivate_account_view_model.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_password_field.dart';
import '../widgets/app_sheet.dart';
import '../widgets/form_error_text.dart';

/// Abre "¿Desactivar tu cuenta?" (HU-03, mockup "Desactivar cuenta"). Si sale
/// bien, la app queda sin sesión y el router lleva a Iniciar sesión.
Future<void> showDeactivateAccountSheet(BuildContext context) {
  return showAppSheet<void>(
    context,
    // Mientras espera a la API no se cierra arrastrando (ver PopScope).
    canDragToClose: false,
    builder: (context) => const DeactivateAccountSheet(),
  );
}

class DeactivateAccountSheet extends ConsumerStatefulWidget {
  const DeactivateAccountSheet({super.key});

  @override
  ConsumerState<DeactivateAccountSheet> createState() =>
      _DeactivateAccountSheetState();
}

class _DeactivateAccountSheetState
    extends ConsumerState<DeactivateAccountSheet> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _deactivate() async {
    // Si sale bien, la sesión se cierra y el router cambia de pantalla: la
    // hoja se va con ella.
    await ref
        .read(deactivateAccountViewModelProvider.notifier)
        .deactivate(_password.text);
    if (!mounted) return;
    announceIfFieldErrors(
      context,
      ref.read(deactivateAccountViewModelProvider),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(deactivateAccountViewModelProvider);
    final busy = state.isSending;
    final textTheme = Theme.of(context).textTheme;
    // Mientras desactiva, ni atrás ni tocar fuera cierran la hoja: no se
    // sabría si la cuenta quedó desactivada.
    return PopScope(
      canPop: !busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text('¿Desactivar tu cuenta?', style: textTheme.titleLarge),
          ),
          const SizedBox(height: 14),
          const _Consequences(),
          const SizedBox(height: 14),
          AppPasswordField(
            label: 'Contraseña actual',
            controller: _password,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _deactivate(),
            errorText: state.errors[DeactivateAccountField.currentPassword],
            enabled: !busy,
          ),
          FormMessage(state.errorMessage),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Desactivar cuenta',
            icon: Icons.dark_mode_outlined,
            onPressed: _deactivate,
            isLoading: busy,
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'Cancelar',
            onPressed: busy ? null : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

/// Qué pasa al desactivar (RN-68), como en el mockup.
class _Consequences extends StatelessWidget {
  const _Consequences();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(height: 1.45);
    return DefaultTextStyle.merge(
      style: style,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Point(
            TextSpan(
              text: 'No podrás usar la app hasta que vuelvas a iniciar sesión.',
            ),
          ),
          SizedBox(height: 6),
          _Point(
            TextSpan(
              children: [
                TextSpan(text: 'Tus fotos, textos y recuerdos '),
                TextSpan(
                  text: 'siguen visibles',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                TextSpan(text: ' para los miembros de tus álbumes.'),
              ],
            ),
          ),
          SizedBox(height: 6),
          _Point(TextSpan(text: 'Para reactivarla, solo inicia sesión.')),
        ],
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point(this.text);

  final TextSpan text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ExcludeSemantics(child: Text('•  ')),
        Expanded(child: Text.rich(text)),
      ],
    );
  }
}

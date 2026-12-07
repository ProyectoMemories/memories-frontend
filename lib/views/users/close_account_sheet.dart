import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../view_models/users/close_account_view_model.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_password_field.dart';
import '../widgets/app_sheet.dart';
import '../widgets/form_error_text.dart';

/// Abre una hoja que cierra la cuenta con la contraseña actual (desactivar o
/// eliminar). Si sale bien, la app queda sin sesión y el router lleva a
/// Iniciar sesión: la hoja se va con la pantalla.
Future<void> showCloseAccountSheet(
  BuildContext context,
  CloseAccountSheet sheet,
) {
  return showAppSheet<void>(
    context,
    // Mientras espera a la API no se cierra arrastrando (ver PopScope).
    canDragToClose: false,
    builder: (context) => sheet,
  );
}

/// La forma común de "¿Desactivar tu cuenta?" y "¿Eliminar tu cuenta?":
/// título, qué pasa, contraseña actual, el botón principal y Cancelar.
class CloseAccountSheet extends ConsumerStatefulWidget {
  const CloseAccountSheet({
    super.key,
    required this.provider,
    required this.title,
    required this.points,
    required this.buttonLabel,
    required this.buttonIcon,
    this.isDanger = false,
  });

  final NotifierProvider<CloseAccountViewModel, CloseAccountState> provider;
  final String title;

  /// Qué pasa, en puntos; un tramo en negrita marca lo importante.
  final List<TextSpan> points;
  final String buttonLabel;
  final IconData buttonIcon;
  final bool isDanger;

  @override
  ConsumerState<CloseAccountSheet> createState() => _CloseAccountSheetState();
}

class _CloseAccountSheetState extends ConsumerState<CloseAccountSheet> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await ref.read(widget.provider.notifier).submit(_password.text);
    if (!mounted) return;
    announceIfFieldErrors(context, ref.read(widget.provider));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(widget.provider);
    final busy = state.isSending;
    // Mientras espera, ni atrás ni tocar fuera cierran la hoja: no se sabría
    // si la API alcanzó a hacerlo.
    return PopScope(
      canPop: !busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              widget.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 14),
          _Points(widget.points),
          const SizedBox(height: 14),
          AppPasswordField(
            label: 'Contraseña actual',
            controller: _password,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            errorText: state.errors[CloseAccountField.currentPassword],
            enabled: !busy,
          ),
          FormMessage(state.errorMessage),
          const SizedBox(height: 18),
          PrimaryButton(
            label: widget.buttonLabel,
            icon: widget.buttonIcon,
            onPressed: _submit,
            isLoading: busy,
            isDanger: widget.isDanger,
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

class _Points extends StatelessWidget {
  const _Points(this.points);

  final List<TextSpan> points;

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle.merge(
      style: Theme.of(context).textTheme.bodyMedium,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          for (final point in points)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ExcludeSemantics(child: Text('•  ')),
                Expanded(child: Text.rich(point)),
              ],
            ),
        ],
      ),
    );
  }
}

/// Tramo en negrita dentro de un punto.
TextSpan boldSpan(String text) => TextSpan(
  text: text,
  style: const TextStyle(fontWeight: FontWeight.w800),
);

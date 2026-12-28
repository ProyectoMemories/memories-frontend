import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../view_models/albums/text_length.dart';
import '../../view_models/albums/write_text_view_model.dart';
import '../app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_form_scaffold.dart';
import 'leave_text_sheet.dart';
import 'photo_grid.dart' show PhotoThumbnail;

/// "Un texto para el álbum" (HU-40, HU-42, HU-43, V4Descripcion, design.md
/// §18.5): la misma pantalla para un texto suelto, el de una foto y para
/// corregir (P4).
class WriteTextView extends ConsumerStatefulWidget {
  const WriteTextView({super.key, required this.target});

  final WriteTextTarget target;

  @override
  ConsumerState<WriteTextView> createState() => _WriteTextViewState();
}

class _WriteTextViewState extends ConsumerState<WriteTextView> {
  late final _text = TextEditingController(text: widget.target.original);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  WriteTextViewModel get _viewModel =>
      ref.read(writeTextProvider(widget.target).notifier);

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(_backRoute(widget.target));
    }
  }

  Future<void> _leave() async {
    final dirty = ref.read(writeTextProvider(widget.target)).isDirty;
    if (dirty && !await confirmLeaveText(context)) return;
    if (mounted) _close();
  }

  Future<void> _save() async {
    if (await _viewModel.save() && mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(writeTextProvider(widget.target));
    // Con lo que había al abrir: al guardar, la ruta se arma con la foto ya
    // con texto y el título no debe cambiar mientras se cierra.
    final copy = _WriteTextCopy.of(widget.target, state.original);
    final length = textLength(state.text);
    return AuthFormScaffold(
      barTitle: 'Escribir',
      isClose: true,
      onBack: _leave,
      isBusy: state.status.isSending,
      title: copy.title,
      errorMessage: state.status.errorMessage,
      footer: PrimaryButton(
        label: copy.button,
        icon: Icons.check,
        onPressed: state.canSave ? _save : null,
        isLoading: state.status.isSending,
      ),
      children: [
        Text(
          'Cuenta algo que las fotos no muestran. Después podrás usarlo al '
          'generar un recuerdo.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 18),
        if (widget.target case TextOnPhoto(:final albumId, :final photo)) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox.square(
              dimension: 72,
              child: Semantics(
                label: 'Foto a la que le escribes',
                image: true,
                child: PhotoThumbnail(
                  albumId: albumId,
                  photo: photo,
                  placeholder: AppColors.iconTile,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
        ],
        AppTextField(
          label: 'Texto',
          controller: _text,
          onChanged: _viewModel.setText,
          enabled: !state.status.isSending,
          errorText: state.status.errors[WriteTextField.text],
          keyboardType: TextInputType.multiline,
          // Unos 260 px, como el mockup.
          minLines: 9,
          maxLines: 16,
          style: quoteStyle(16),
          inputFormatters: const [TextLengthFormatter()],
          counterText: '$length / $maxTextLength',
          counterSemantics: '$length de $maxTextLength caracteres',
        ),
      ],
    );
  }
}

/// Título y botón según qué se escribe (design.md §18.6).
class _WriteTextCopy {
  const _WriteTextCopy(this.title, this.button);

  factory _WriteTextCopy.of(WriteTextTarget target, String original) =>
      switch (target) {
        NewStandaloneText() => const _WriteTextCopy(
          'Un texto para el álbum',
          'Guardar en el álbum',
        ),
        EditStandaloneText() => const _WriteTextCopy(
          'Corregir el texto',
          'Guardar cambios',
        ),
        TextOnPhoto() when original.isNotEmpty => const _WriteTextCopy(
          'Corregir el texto',
          'Guardar cambios',
        ),
        TextOnPhoto() => const _WriteTextCopy(
          'Un texto para esta foto',
          'Guardar en la foto',
        ),
      };

  final String title;
  final String button;
}

String _backRoute(WriteTextTarget target) => switch (target) {
  TextOnPhoto(:final albumId, :final photo) => AppRoutes.albumPhoto(
    albumId,
    photo.id,
  ),
  _ => AppRoutes.album(target.albumId),
};

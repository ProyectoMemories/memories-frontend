import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/albums_repository.dart';
import '../../view_models/albums/album_form_view_model.dart';
import '../../view_models/albums/album_view_model.dart';
import '../app_router.dart';
import '../theme/app_layout.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_form_scaffold.dart';
import '../widgets/form_error_text.dart';
import 'album_form_fields.dart';

/// "Nuevo álbum" (sin [albumId], HU-02) y "Editar álbum" (HU-04): el mismo
/// formulario. Editar espera al álbum y arranca con sus datos.
class AlbumFormView extends ConsumerWidget {
  const AlbumFormView({super.key, this.albumId});

  final String? albumId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = albumId;
    if (id == null) return const _AlbumForm(original: null);
    // Al guardar, el álbum se vuelve a pedir: mientras tanto sigue el que ya
    // estaba, para no cerrar el formulario a medio guardar.
    return switch (ref.watch(albumProvider(id))) {
      AsyncValue(:final value?) => _AlbumForm(original: value),
      AsyncLoading() => const _Loading(),
      // 404: ajeno o borrado (D60).
      AsyncData() => _Unavailable(albumId: id, isGone: true),
      _ => _Unavailable(albumId: id, isGone: false),
    };
  }
}

class _AlbumForm extends ConsumerStatefulWidget {
  const _AlbumForm({required this.original});

  /// El álbum que se edita; null al crear.
  final Album? original;

  @override
  ConsumerState<_AlbumForm> createState() => _AlbumFormState();
}

class _AlbumFormState extends ConsumerState<_AlbumForm> {
  late final AlbumInput _start = switch (widget.original) {
    final album? => AlbumInput.fromAlbum(album),
    null => const AlbumInput(),
  };
  late AlbumInput _choices = _start;
  late final _name = TextEditingController(text: _start.name);
  late final _custom = TextEditingController(text: _start.customCategory);
  late final _description = TextEditingController(text: _start.description);

  bool get _isNew => widget.original == null;

  @override
  void dispose() {
    _name.dispose();
    _custom.dispose();
    _description.dispose();
    super.dispose();
  }

  AlbumInput get _input => _choices.copyWith(
    name: _name.text,
    customCategory: _custom.text,
    description: _description.text,
  );

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      final original = widget.original;
      context.go(
        original == null ? AppRoutes.home : AppRoutes.album(original.id),
      );
    }
  }

  Future<void> _submit() async {
    final viewModel = ref.read(albumFormViewModelProvider.notifier);
    final original = widget.original;
    if (original == null) {
      final album = await viewModel.create(_input);
      if (!mounted) return;
      if (album != null) {
        context.pushReplacement(AppRoutes.album(album.id));
        return;
      }
    } else {
      final result = await viewModel.save(original, _input);
      if (!mounted) return;
      if (result != EditAlbumResult.failed) return _close();
    }
    announceIfFieldErrors(context, ref.read(albumFormViewModelProvider));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(albumFormViewModelProvider);
    final enabled = !state.isSending;
    final errors = state.errors;
    return AuthFormScaffold(
      barTitle: _isNew ? 'Nuevo álbum' : 'Editar álbum',
      isClose: true,
      onBack: _close,
      isBusy: state.isSending,
      errorMessage: state.errorMessage,
      footer: PrimaryButton(
        label: _isNew ? 'Crear álbum' : 'Guardar cambios',
        icon: Icons.check,
        onPressed: _submit,
        isLoading: state.isSending,
      ),
      children: [
        AppTextField(
          label: 'Nombre del álbum',
          controller: _name,
          maxLength: AlbumLimits.name,
          errorText: errors[AlbumField.name],
          enabled: enabled,
        ),
        const SizedBox(height: AppSpacing.betweenSections),
        AlbumCategoryField(
          input: _choices,
          customController: _custom,
          errors: errors,
          enabled: enabled,
          onChanged: (input) => setState(() => _choices = input),
        ),
        const SizedBox(height: AppSpacing.betweenSections),
        AlbumDateField(
          input: _choices,
          errors: errors,
          enabled: enabled,
          today: DateTime.now(),
          onChanged: (input) => setState(() => _choices = input),
        ),
        const SizedBox(height: AppSpacing.betweenSections),
        AppTextField(
          label: 'Descripción · opcional',
          hint: '¿De qué trata este álbum?',
          controller: _description,
          maxLength: AlbumLimits.description,
          showCounter: true,
          minLines: 4,
          maxLines: 8,
          keyboardType: TextInputType.multiline,
          enabled: enabled,
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: CircularProgressIndicator(semanticsLabel: 'Cargando el álbum'),
    ),
  );
}

/// El álbum no se pudo cargar. Si ya no existe (o es ajeno) se vuelve a
/// Inicio; si fue un error, al álbum, que deja reintentar.
class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.albumId, required this.isGone});

  final String albumId;
  final bool isGone;

  @override
  Widget build(BuildContext context) {
    void goBack() =>
        context.go(isGone ? AppRoutes.home : AppRoutes.album(albumId));
    return AuthFormScaffold(
      barTitle: 'Editar álbum',
      isClose: true,
      onBack: goBack,
      footer: PrimaryButton(
        label: isGone ? 'Volver a Inicio' : 'Volver al álbum',
        onPressed: goBack,
      ),
      children: [
        FormErrorText(
          isGone
              ? 'Este álbum ya no está disponible.'
              : 'No pudimos cargar el álbum.',
        ),
      ],
    );
  }
}

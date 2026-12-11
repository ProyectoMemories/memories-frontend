import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/albums_repository.dart';
import '../../view_models/albums/album_tags_view_model.dart';
import '../../view_models/albums/album_view_model.dart';
import '../../view_models/albums/tag_name.dart';
import '../theme/app_colors.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_sheet.dart';
import '../widgets/app_text_field.dart';
import '../widgets/form_error_text.dart';

/// La hoja "Etiquetas" de un álbum (HU-07, HU-08, design.md §8.3).
Future<void> showAlbumTagsSheet(BuildContext context, String albumId) =>
    showAppSheet<void>(
      context,
      builder: (_) => AlbumTagsSheet(albumId: albumId),
    );

class AlbumTagsSheet extends ConsumerStatefulWidget {
  const AlbumTagsSheet({super.key, required this.albumId});

  final String albumId;

  @override
  ConsumerState<AlbumTagsSheet> createState() => _AlbumTagsSheetState();
}

class _AlbumTagsSheetState extends ConsumerState<AlbumTagsSheet> {
  final _name = TextEditingController();

  AlbumTagsViewModel get _viewModel =>
      ref.read(albumTagsViewModelProvider(widget.albumId).notifier);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final change = await _viewModel.add(_name.text);
    if (change == TagChange.done) _name.clear();
    _after(change, 'Etiqueta agregada');
  }

  Future<void> _remove(String name) async =>
      _after(await _viewModel.remove(name), 'Etiqueta quitada');

  void _after(TagChange change, String announcement) {
    if (!mounted) return;
    switch (change) {
      case TagChange.done:
        SemanticsService.sendAnnouncement(
          View.of(context),
          announcement,
          Directionality.of(context),
        );
      case TagChange.gone:
        // La cierra el listener de build cuando el álbum queda no disponible.
        break;
      case TagChange.failed:
        announceIfFieldErrors(
          context,
          ref.read(albumTagsViewModelProvider(widget.albumId)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Si al recargar el álbum ya no está disponible (un 404, o un 403 y
    // además se perdió el acceso), la hoja se cierra y queda el aviso del
    // álbum. Es el único lugar que la cierra por eso.
    ref.listen(albumProvider(widget.albumId), (_, next) {
      if (next case AsyncData(value: null)) Navigator.of(context).pop();
    });
    final state = ref.watch(albumTagsViewModelProvider(widget.albumId));
    final tags =
        ref.watch(albumProvider(widget.albumId)).value?.tags ?? const [];
    final busy = state.isSending || state.removing != null;
    // RN-75: con 10 no se ofrece agregar; quitar una lo vuelve a activar.
    final full = isTagLimitReached(tags);
    // El texto se lee al usarlo: Enter puede llegar antes de redibujar.
    bool canAdd() => _name.text.trim().isNotEmpty && !busy && !full;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Etiquetas',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 14),
        _TagList(
          tags: tags,
          // Una a la vez: mientras guarda, ninguna × responde.
          onRemove: busy ? null : _remove,
        ),
        const SizedBox(height: 18),
        AppTextField(
          label: 'Nueva etiqueta',
          controller: _name,
          // Centrado en el cuadro del ícono, como la lupa de Administración.
          prefix: Center(
            widthFactor: 1,
            child: ExcludeSemantics(
              child: Text(
                '#',
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: AppColors.textSecondary),
              ),
            ),
          ),
          helperText: full
              ? 'Ya tiene $maxTagsPerAlbum etiquetas, el máximo. '
                    'Quita una para poner otra.'
              : 'Letras, números y _, sin espacios. Hasta $maxTagLength.',
          errorText: state.errors[AlbumTagsField.name],
          enabled: !state.isSending,
          // Bloqueado como el correo en Editar perfil: se nota que es una
          // regla, no que la app no responde.
          readOnly: full,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) {
            if (canAdd()) _add();
          },
        ),
        FormMessage(state.errorMessage),
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'Agregar',
          icon: Icons.add,
          onPressed: canAdd() ? _add : null,
          isLoading: state.isSending,
        ),
      ],
    );
  }
}

class _TagList extends StatelessWidget {
  const _TagList({required this.tags, required this.onRemove});

  final List<AlbumTag> tags;
  final ValueChanged<String>? onRemove;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) {
      return Text(
        'Todavía no tiene etiquetas.',
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }
    final onRemove = this.onRemove;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final tag in tags)
          _TagPill(
            tag.name,
            onRemove: tag.removable && onRemove != null
                ? () => onRemove(tag.name)
                : null,
            removable: tag.removable,
          ),
      ],
    );
  }
}

/// `#cusco` con su × si se puede quitar. La × mide 44 px (accesibilidad).
class _TagPill extends StatelessWidget {
  const _TagPill(this.name, {required this.removable, required this.onRemove});

  final String name;
  final bool removable;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: EdgeInsets.only(left: 14, right: removable ? 0 : 14),
      decoration: BoxDecoration(
        color: AppColors.iconTile,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '#$name',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.chipText,
            ),
          ),
          if (removable)
            IconButton(
              tooltip: 'Quitar #$name',
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              padding: EdgeInsets.zero,
              iconSize: 18,
              icon: const Icon(Icons.close, color: AppColors.chipText),
              onPressed: onRemove,
            ),
        ],
      ),
    );
  }
}

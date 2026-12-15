import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/albums_repository.dart';
import '../../view_models/albums/album_notice.dart';
import '../../view_models/albums/album_view_model.dart';
import '../app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../widgets/app_buttons.dart';
import '../widgets/max_width_box.dart';
import '../widgets/retry_message.dart';
import 'album_dates_text.dart';
import 'album_notice_listener.dart';
import 'album_options_sheet.dart';
import 'album_tags_sheet.dart';

/// "Álbum: contenido" en A1 (HU-03, design.md §4): categoría, nombre, mi rol,
/// fecha y descripción. Las fotos llegan con A4.
class AlbumView extends ConsumerWidget {
  const AlbumView({super.key, required this.albumId});

  final String albumId;

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.home);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(albumProvider(albumId));
    // Al recargar (después de editar) se sigue viendo el de antes.
    final album = state.value;
    final Widget body;
    if (album != null) {
      body = _AlbumContent(album);
    } else if (state.isLoading) {
      body = const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Cargando el álbum'),
      );
    } else if (state.hasError) {
      body = RetryMessage(
        message: 'No pudimos cargar el álbum.',
        onRetry: ref.read(albumProvider(albumId).notifier).reload,
      );
    } else {
      body = const _Unavailable();
    }
    return AlbumNoticeListener(
      place: AlbumNoticePlace.album,
      child: Scaffold(
        body: SafeArea(
          child: MaxWidthBox(
            maxWidth: AppLayout.wideWidth,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(
                  onBack: () => _back(context),
                  // Miembros los ve todo el que tiene acceso (RN-78, P1 de
                  // A3b); las opciones son solo del dueño (RN-05).
                  onMembers: album == null
                      ? null
                      : () => context.push(AppRoutes.albumMembers(album.id)),
                  onOptions: album != null && album.isOwner
                      ? () => showAlbumOptionsSheet(context, album)
                      : null,
                ),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.onBack,
    required this.onMembers,
    required this.onOptions,
  });

  final VoidCallback onBack;
  final VoidCallback? onMembers;
  final VoidCallback? onOptions;

  static const _button = BoxConstraints.tightFor(width: 46, height: 46);

  @override
  Widget build(BuildContext context) {
    final onMembers = this.onMembers;
    final onOptions = this.onOptions;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Volver',
            constraints: _button,
            icon: const Icon(Icons.chevron_left, color: AppColors.textPrimary),
            onPressed: onBack,
          ),
          const Spacer(),
          if (onMembers != null)
            IconButton(
              tooltip: 'Miembros del álbum',
              constraints: _button,
              icon: const Icon(
                Icons.group_outlined,
                color: AppColors.textPrimary,
              ),
              onPressed: onMembers,
            ),
          if (onOptions != null)
            IconButton(
              tooltip: 'Más opciones del álbum',
              constraints: _button,
              icon: const Icon(Icons.more_horiz, color: AppColors.textPrimary),
              onPressed: onOptions,
            ),
        ],
      ),
    );
  }
}

class _AlbumContent extends StatelessWidget {
  const _AlbumContent(this.album);

  final Album album;

  String get _meta {
    final role = switch (album.role) {
      AlbumRole.owner => 'Eres dueño',
      AlbumRole.editor => 'Eres editor',
      AlbumRole.viewer => 'Eres lector',
    };
    final dates = album.dates;
    return dates == null ? role : '$role · ${albumDatesText(dates)}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final description = album.description;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        _CategoryAndTags(album),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(album.name, style: textTheme.headlineMedium),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: album.dates == null
              ? null
              : _meta.replaceFirst(
                  albumDatesText(album.dates!),
                  albumDatesSpoken(album.dates!),
                ),
          excludeSemantics: album.dates != null,
          child: Text(_meta, style: textTheme.bodySmall),
        ),
        if (description != null) ...[
          const SizedBox(height: 14),
          _DescriptionCard(description),
        ],
        const SizedBox(height: 24),
        Text(
          'Pronto podrás subir fotos aquí.',
          style: textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// La categoría, las etiquetas `#cusco` y "+ Etiqueta" en una fila
/// (HU-06, HU-07, design.md §8.3).
class _CategoryAndTags extends StatelessWidget {
  const _CategoryAndTags(this.album);

  final Album album;

  @override
  Widget build(BuildContext context) {
    final tags = album.tags;
    // La categoría a lo ancho (como en A1); debajo, centradas, las etiquetas
    // en una sola línea (que salta si no caben) y "+ Etiqueta".
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CategoryChip(album.category.label),
        if (tags.isNotEmpty) ...[
          const SizedBox(height: 6),
          Semantics(
            container: true,
            label: 'Etiquetas: ${tags.map((tag) => tag.name).join(', ')}',
            excludeSemantics: true,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [for (final tag in tags) _TagText(tag.name)],
            ),
          ),
        ],
        if (album.canTag) ...[
          const SizedBox(height: 6),
          Center(
            child: _AddTagButton(
              onPressed: () => showAlbumTagsSheet(context, album.id),
            ),
          ),
        ],
      ],
    );
  }
}

class _TagText extends StatelessWidget {
  const _TagText(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Center(
        widthFactor: 1,
        child: Text(
          '#$name',
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary),
        ),
      ),
    );
  }
}

/// Se ve de 28 px como la categoría; se toca en 44 px (accesibilidad).
class _AddTagButton extends StatelessWidget {
  const _AddTagButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // El lector de pantalla oye "Agregar etiqueta", no "más, Etiqueta".
    return Semantics(
      container: true,
      button: true,
      label: 'Agregar etiqueta',
      onTap: onPressed,
      excludeSemantics: true,
      child: InkWell(
        onTap: onPressed,
        customBorder: const StadiumBorder(),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          child: Container(
            constraints: const BoxConstraints(minHeight: 28),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: ShapeDecoration(
              shape: const StadiumBorder(
                side: BorderSide(color: AppColors.chipDashed, width: 1.5),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add, size: 14, color: AppColors.chipText),
                const SizedBox(width: 4),
                Text(
                  'Etiqueta',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.chipText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 28),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.toastIcon,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _DescriptionCard extends StatelessWidget {
  const _DescriptionCard(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontFamily: AppFonts.titles,
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

/// No existe o ya no tengo acceso: no se dice cuál de las dos (D60).
class _Unavailable extends StatelessWidget {
  const _Unavailable();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Este álbum ya no está disponible.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Volver a Inicio',
            onPressed: () => context.go(AppRoutes.home),
          ),
        ],
      ),
    );
  }
}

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
                  // Las opciones de A1 son solo del dueño (RN-05).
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
  const _TopBar({required this.onBack, required this.onOptions});

  final VoidCallback onBack;
  final VoidCallback? onOptions;

  static const _button = BoxConstraints.tightFor(width: 46, height: 46);

  @override
  Widget build(BuildContext context) {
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
        Align(
          alignment: Alignment.centerLeft,
          child: _CategoryChip(album.category.label),
        ),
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

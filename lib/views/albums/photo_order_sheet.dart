import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/album.dart';
import '../../view_models/albums/photo_order_view_model.dart';
import '../../view_models/albums/photo_rules.dart';
import '../app_router.dart';
import '../widgets/app_sheet.dart';
import '../widgets/form_error_text.dart';
import '../widgets/option_row.dart';

/// "Ordenar fotos" (HU-29, P1): el dueño elige el modo; quien puede ordenar
/// a mano ve además "Ordenar a mano" (P5). El aviso del cambio sale en el
/// álbum.
Future<void> showPhotoOrderSheet(BuildContext context, Album album) async {
  final arrange = await showAppSheet<bool>(
    context,
    canDragToClose: false,
    builder: (_) => PhotoOrderSheet(album: album),
  );
  if (arrange == true && context.mounted) {
    await context.push(AppRoutes.arrangePhotos(album.id));
  }
}

IconData _icon(PhotoOrder order) => switch (order) {
  PhotoOrder.takenDesc => Icons.arrow_downward,
  PhotoOrder.takenAsc => Icons.arrow_upward,
  PhotoOrder.uploadedDesc => Icons.schedule,
  PhotoOrder.custom => Icons.tune,
};

class PhotoOrderSheet extends ConsumerStatefulWidget {
  const PhotoOrderSheet({super.key, required this.album});

  final Album album;

  @override
  ConsumerState<PhotoOrderSheet> createState() => _PhotoOrderSheetState();
}

class _PhotoOrderSheetState extends ConsumerState<PhotoOrderSheet> {
  /// La fila que espera, para mostrar su indicador.
  PhotoOrder? _running;

  Future<void> _choose(PhotoOrder order) async {
    final viewModel = ref.read(photoOrderProvider(widget.album.id).notifier);
    final navigator = Navigator.of(context);
    setState(() => _running = order);
    final done = await viewModel.choose(
      order,
      current: widget.album.photoOrder,
    );
    if (!mounted) return;
    if (done) {
      navigator.pop(false);
    } else {
      setState(() => _running = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final album = widget.album;
    final state = ref.watch(photoOrderProvider(album.id));
    final busy = _running != null || state.isSending;
    return PopScope(
      canPop: !busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Ordenar fotos',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 8),
          if (album.isOwner)
            for (final order in PhotoOrder.values) ...[
              OptionRow(
                icon: _icon(order),
                label: order.label,
                selected: order == album.photoOrder,
                isLoading: _running == order,
                loadingLabel: 'Cambiando el orden',
                onTap: busy ? null : () => _choose(order),
              ),
              const Divider(height: 1, indent: 52),
            ]
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'El dueño eligió el orden «${album.photoOrder.label}».',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          if (canArrange(album))
            OptionRow(
              icon: Icons.drag_indicator,
              label: 'Ordenar a mano',
              subtitle: album.isOwner
                  ? 'Arrastra las fotos; el álbum queda en «Personalizado»'
                  : 'Arrastra las fotos a su lugar',
              onTap: busy ? null : () => Navigator.of(context).pop(true),
            ),
          FormMessage(state.errorMessage),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/memories_repository.dart';
import '../../view_models/memories/memory_images.dart';
import '../theme/app_colors.dart';

/// Una página entera (4:5), ajustada al espacio que hay.
class MemoryPageImage extends ConsumerStatefulWidget {
  const MemoryPageImage({
    super.key,
    required this.albumId,
    required this.memory,
    required this.position,
  });

  final String albumId;
  final Memory memory;
  final int position;

  @override
  ConsumerState<MemoryPageImage> createState() => _MemoryPageImageState();
}

class _MemoryPageImageState extends ConsumerState<MemoryPageImage> {
  /// Sube con "Reintentar": la imagen fallida no queda en el imageCache.
  int _attempt = 0;

  @override
  Widget build(BuildContext context) {
    final image = ref
        .watch(memoryImagesProvider)
        .page(widget.albumId, widget.memory.id, widget.position);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
      child: LayoutBuilder(
        builder: (context, constraints) => Center(
          child: AspectRatio(
            aspectRatio: 4 / 5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(6),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x59000000),
                    blurRadius: 20,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image(
                  key: ValueKey(_attempt),
                  // Se decodifica al ancho que se ve, no a 1440 px (§10).
                  image: ResizeImage.resizeIfNeeded(
                    (constraints.maxWidth * dpr).round(),
                    null,
                    image,
                  ),
                  fit: BoxFit.cover,
                  semanticLabel:
                      'Página ${widget.position} de ${widget.memory.pageCount}',
                  frameBuilder: (context, child, frame, sync) =>
                      frame == null && !sync
                      ? const Center(
                          child: CircularProgressIndicator(
                            semanticsLabel: 'Cargando la página',
                          ),
                        )
                      : child,
                  errorBuilder: (context, _, _) =>
                      _PageError(onRetry: () => setState(() => _attempt++)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PageError extends StatelessWidget {
  const _PageError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'No pudimos cargar esta página.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          TextButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      ),
    );
  }
}

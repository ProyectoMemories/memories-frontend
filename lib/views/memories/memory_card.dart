import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/memories_repository.dart';
import '../../view_models/memories/memory_images.dart';
import '../theme/app_colors.dart';
import '../widgets/polaroid_frame.dart';
import 'memory_texts.dart';

/// La polaroid de un recuerdo en la página de recuerdos (HU-01, V4AlbumRecuerdos).
class MemoryCard extends StatelessWidget {
  const MemoryCard({
    super.key,
    required this.albumId,
    required this.memory,
    required this.index,
    required this.me,
    required this.onTap,
  });

  final String albumId;
  final Memory memory;
  final int index;

  /// Mi usuario, para decir "Tú".
  final String? me;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final kind = memoryKindText(memory);
    final byline = memoryAuthorAndDate(memory, me);
    return PolaroidFrame(
      index: index,
      label: '${memory.title}, $kind, $byline',
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Cover(albumId: albumId, memory: memory),
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 8, 2, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  memory.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  // Igual que el nombre en la tarjeta del álbum.
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(kind, style: textTheme.labelSmall),
                Text(
                  byline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// La primera página con su proporción (4:5, mejora del mockup: no recorta
/// el collage), o el aviso de que se genera o falló.
class _Cover extends ConsumerWidget {
  const _Cover({required this.albumId, required this.memory});

  final String albumId;
  final Memory memory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notice = switch (memory.status) {
      MemoryStatus.generating => 'Generándose…',
      MemoryStatus.failed => 'No se pudo generar',
      MemoryStatus.ready => null,
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: AppColors.coverEarth),
            if (memory.isReady)
              Image(
                image: ref
                    .watch(memoryImagesProvider)
                    .cover(albumId, memory.id),
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            if (notice != null)
              ColoredBox(
                color: AppColors.coverShade,
                child: Center(
                  child: Text(
                    notice,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

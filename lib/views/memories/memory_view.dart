import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/memories_repository.dart';
import '../../view_models/memories/download_memory_view_model.dart';
import '../../view_models/memories/memory_view_model.dart';
import '../app_router.dart';
import '../widgets/app_buttons.dart';
import '../widgets/max_width_box.dart';
import '../widgets/retry_message.dart';
import '../widgets/system_back.dart';
import 'delete_memory_sheet.dart';
import 'download_memory_sheet.dart';
import 'memory_reader.dart';
import 'memory_status_views.dart';

/// Un recuerdo (HU-04 y HU-05, design.md §4 y §7): según su estado, "Armando
/// tu recuerdo", "no se pudo armar" o el recuerdo listo.
class MemoryView extends ConsumerWidget {
  const MemoryView({super.key, required this.albumId, required this.memoryId});

  final String albumId;
  final String memoryId;

  /// A los recuerdos del álbum. Normalmente está debajo; si se entró por un
  /// enlace, se abre.
  void _backToAlbum(BuildContext context) => context.canPop()
      ? context.pop()
      : context.go(AppRoutes.albumMemories(albumId));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = (albumId: albumId, memoryId: memoryId);
    final state = ref.watch(memoryProvider(args));
    void back() => _backToAlbum(context);
    // Null si no puedo borrarlo (RN-33): no se ve "Eliminar".
    VoidCallback? deleteOf(Memory memory) => memory.canDelete
        ? () async {
            final deleted = await showDeleteMemorySheet(
              context,
              args: args,
              memory: memory,
            );
            if (deleted && context.mounted) back();
          }
        : null;
    final Widget page = switch (state) {
      AsyncValue(value: final memory?) => switch (memory.status) {
        MemoryStatus.generating => GeneratingMemoryView(
          memory: memory,
          onBackToAlbum: back,
        ),
        MemoryStatus.failed => FailedMemoryView(
          onBackToAlbum: back,
          onDelete: deleteOf(memory),
        ),
        MemoryStatus.ready => MemoryReader(
          albumId: albumId,
          memory: memory,
          onBack: back,
          isDownloading: ref.watch(downloadMemoryProvider(args)),
          onDownload: (page) =>
              downloadMemory(context, ref, args, memory, page),
          onDelete: deleteOf(memory),
        ),
      },
      AsyncValue(hasError: true, isLoading: false) => Scaffold(
        body: SafeArea(
          child: MaxWidthBox(
            child: RetryMessage(
              message: 'No pudimos cargar el recuerdo.',
              onRetry: ref.read(memoryProvider(args).notifier).reload,
            ),
          ),
        ),
      ),
      AsyncValue(isLoading: true) => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            semanticsLabel: 'Cargando el recuerdo',
          ),
        ),
      ),
      _ => _Unavailable(onBack: back),
    };
    return SystemBack(onBack: back, child: page);
  }
}

/// No existe o ya no tengo acceso: no se dice cuál (D60).
class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: MaxWidthBox(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Este recuerdo ya no está disponible.',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Volver a los recuerdos',
                    onPressed: onBack,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

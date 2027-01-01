import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/memories_repository.dart';
import '../../view_models/memories/delete_memory_view_model.dart';
import '../../view_models/memories/memory_images.dart';
import '../../view_models/memories/memory_view_model.dart';
import '../theme/app_colors.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_sheet.dart';
import '../widgets/form_error_text.dart';
import '../widgets/sheet_points.dart';

/// "¿Eliminar "`<título>`"?" (HU-07, V4EliminarRecuerdo). true si se eliminó.
Future<bool> showDeleteMemorySheet(
  BuildContext context, {
  required MemoryArgs args,
  required Memory memory,
}) async =>
    await showAppSheet<bool>(
      context,
      canDragToClose: false,
      builder: (_) => DeleteMemorySheet(args: args, memory: memory),
    ) ??
    false;

class DeleteMemorySheet extends ConsumerWidget {
  const DeleteMemorySheet({
    super.key,
    required this.args,
    required this.memory,
  });

  final MemoryArgs args;
  final Memory memory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(deleteMemoryProvider(args));
    final busy = state.isSending;
    Future<void> delete() async {
      final navigator = Navigator.of(context);
      final deleted = await ref
          .read(deleteMemoryProvider(args).notifier)
          .delete();
      if (deleted) navigator.pop(true);
    }

    return PopScope(
      canPop: !busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // Uno que falló no tiene páginas: va sin miniatura.
              if (memory.isReady) ...[
                _Cover(args: args),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    '¿Eliminar "${memory.title}"?',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const SheetPoints([
            TextSpan(text: 'Las fotos y los textos siguen en el álbum.'),
            TextSpan(text: 'No se puede deshacer.'),
          ]),
          FormMessage(state.errorMessage),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Eliminar recuerdo',
            icon: Icons.delete_outline,
            onPressed: delete,
            isLoading: busy,
            isDanger: true,
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'Cancelar',
            onPressed: busy ? null : () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}

/// La miniatura de la primera página, como la foto en "¿Borrar esta foto?".
class _Cover extends ConsumerWidget {
  const _Cover({required this.args});

  final MemoryArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 52,
        height: 64,
        child: ColoredBox(
          color: AppColors.iconTile,
          child: Image(
            image: ref
                .watch(memoryImagesProvider)
                .cover(args.albumId, args.memoryId),
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

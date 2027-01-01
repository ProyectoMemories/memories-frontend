import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/memories_repository.dart';
import '../../view_models/memories/download_memory_view_model.dart';
import '../../view_models/memories/memory_view_model.dart';
import '../widgets/app_sheet.dart';
import '../widgets/app_toast.dart';
import '../widgets/option_row.dart';

/// "Descargar" del visor (HU-06): un collage baja directo; un libro pregunta
/// antes si la página que se ve o todas (P7).
Future<void> downloadMemory(
  BuildContext context,
  WidgetRef ref,
  MemoryArgs args,
  Memory memory,
  int page,
) async {
  int? only = page;
  if (memory.pageCount > 1) {
    final all = await showAppSheet<bool>(
      context,
      builder: (sheet) => _DownloadChoice(memory, page),
    );
    if (all == null || !context.mounted) return;
    if (all) only = null;
  }
  final message = await ref
      .read(downloadMemoryProvider(args).notifier)
      .download(memory, page: only);
  if (message != null && context.mounted) showAppToast(context, message);
}

class _DownloadChoice extends StatelessWidget {
  const _DownloadChoice(this.memory, this.page);

  final Memory memory;
  final int page;

  @override
  Widget build(BuildContext context) {
    void choose({required bool all}) => Navigator.of(context).pop(all);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Descargar',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 8),
        OptionRow(
          icon: Icons.insert_drive_file_outlined,
          label: 'Esta página',
          subtitle: 'Página $page de ${memory.pageCount}',
          onTap: () => choose(all: false),
        ),
        const Divider(height: 1, indent: 52),
        OptionRow(
          icon: Icons.library_books_outlined,
          label: 'Todas las páginas (${memory.pageCount})',
          subtitle: 'Se guardan una por una',
          onTap: () => choose(all: true),
        ),
      ],
    );
  }
}

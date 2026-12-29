import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../view_models/albums/album_view_model.dart';
import '../../view_models/memories/memory_draft_view_model.dart';
import '../app_router.dart';
import '../widgets/auth_top_bar.dart';
import '../widgets/bottom_actions.dart';
import '../widgets/max_width_box.dart';
import '../widgets/retry_message.dart';
import '../widgets/system_back.dart';
import 'choose_items_step.dart';
import 'leave_memory_sheet.dart';
import 'order_items_step.dart';

/// "Generar recuerdo" (HU-02 a HU-04, design.md §4 y §7): paso 1 (elegir) y
/// paso 2 (ordenar y poner título) en la misma ruta, para que volver no
/// pierda nada.
class GenerateMemoryView extends ConsumerWidget {
  const GenerateMemoryView({super.key, required this.albumId});

  final String albumId;

  void _close(BuildContext context) => context.canPop()
      ? context.pop()
      : context.go(AppRoutes.album(albumId, memories: true));

  /// Paso 2: vuelve al 1. Paso 1 con algo elegido: pregunta (P8).
  Future<void> _back(BuildContext context, WidgetRef ref) async {
    final draft = ref.read(memoryDraftProvider(albumId));
    final viewModel = ref.read(memoryDraftProvider(albumId).notifier);
    if (draft.step == DraftStep.order) return viewModel.back();
    if (!draft.isEmpty && !await confirmLeaveMemory(context)) return;
    if (context.mounted) _close(context);
  }

  /// Generado: "Armando tu recuerdo" toma el lugar del formulario, para que
  /// atrás no vuelva a algo ya enviado (design.md §4).
  Future<void> _generate(BuildContext context, WidgetRef ref) async {
    final memory = await ref
        .read(memoryDraftProvider(albumId).notifier)
        .generate();
    if (memory == null || !context.mounted) return;
    context.pushReplacement(AppRoutes.memory(albumId, memory.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final album = ref.watch(albumProvider(albumId));
    final draft = ref.watch(memoryDraftProvider(albumId));
    final onBack = draft.isSending ? null : () => _back(context, ref);
    final isFirst = draft.step == DraftStep.choose;
    final Widget body;
    Widget? footer;
    if (album.value case final album?) {
      body = isFirst
          ? ChooseItemsStep(album: album)
          : OrderItemsStep(album: album);
      footer = isFirst
          ? ChooseItemsFooter(albumId: albumId)
          : OrderItemsFooter(
              albumId: albumId,
              onGenerate: () => _generate(context, ref),
            );
    } else if (album.hasError && !album.isLoading) {
      body = MaxWidthBox(
        child: RetryMessage(
          message: 'No pudimos cargar el álbum.',
          onRetry: ref.read(albumProvider(albumId).notifier).reload,
        ),
      );
    } else if (album.isLoading) {
      body = const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Cargando el álbum'),
      );
    } else {
      // No existe o ya no tengo acceso: no se dice cuál (D60).
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            albumGoneMessage,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return SystemBack(
      onBack: onBack,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              MaxWidthBox(
                child: Column(
                  children: [
                    AuthTopBar(
                      title: 'Generar recuerdo',
                      isClose: isFirst,
                      onBack: onBack,
                    ),
                    StepProgress(current: isFirst ? 1 : 2, total: 2),
                  ],
                ),
              ),
              Expanded(child: body),
              if (footer != null) BottomActions(child: footer),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../view_models/albums/photo_arrangement_view_model.dart';
import '../../view_models/albums/text_arrangement_view_model.dart';
import '../theme/app_layout.dart';
import '../widgets/app_buttons.dart';
import '../widgets/bottom_actions.dart';
import '../widgets/form_error_text.dart';

/// "Guardar orden" y "Descartar" al pie del álbum, solo si se movió alguna
/// foto o algún texto suelto (HU-30, HU-48, D104, design.md §16.3). Uno solo
/// para las dos secciones (Pt6 de A5b): guarda las fotos y después los
/// textos; si falla lo segundo, lo primero queda guardado.
class ArrangeFooter extends ConsumerWidget {
  const ArrangeFooter({super.key, required this.albumId});

  final String albumId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(photoArrangementProvider(albumId));
    final texts = ref.watch(textArrangementProvider(albumId));
    if (!photos.isDirty && !texts.isDirty) return const SizedBox.shrink();
    final isSaving = photos.isSaving || texts.isSaving;
    return BottomActions(
      child: Column(
        // En la barra de abajo: solo lo que mide, no toda la pantalla.
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: 'Guardar orden',
            isLoading: isSaving,
            loadingLabel: 'Guardando el orden',
            onPressed: () => saveArrangement(ref, albumId),
          ),
          const SizedBox(height: AppSpacing.betweenFields),
          SecondaryButton(
            label: 'Descartar',
            onPressed: isSaving ? null : () => discardArrangement(ref, albumId),
          ),
          FormMessage(photos.errorMessage ?? texts.errorMessage),
        ],
      ),
    );
  }
}

/// Guarda lo movido: las fotos y después los textos, con un solo "Orden
/// guardado." al final.
Future<void> saveArrangement(WidgetRef ref, String albumId) async {
  final photos = ref.read(photoArrangementProvider(albumId).notifier);
  final texts = ref.read(textArrangementProvider(albumId).notifier);
  final textsDirty = ref.read(textArrangementProvider(albumId)).isDirty;
  final photosDirty = ref.read(photoArrangementProvider(albumId)).isDirty;
  if (!await photos.save(announce: !textsDirty)) return;
  // Si fallan los textos, el mensaje dice que las fotos sí quedaron (Pt6).
  await texts.save(afterPhotos: photosDirty);
}

/// "Descartar": las fotos y los textos vuelven a su orden guardado.
void discardArrangement(WidgetRef ref, String albumId) {
  ref.read(photoArrangementProvider(albumId).notifier).discard();
  ref.read(textArrangementProvider(albumId).notifier).discard();
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../view_models/albums/photo_arrangement_view_model.dart';
import '../widgets/app_buttons.dart';
import '../widgets/bottom_actions.dart';
import '../widgets/form_error_text.dart';
import 'leave_arrange_sheet.dart';

/// "Guardar orden" y "Descartar" al pie del álbum, solo si se movió alguna
/// foto (HU-30, D104, design.md §16.3).
class ArrangeFooter extends ConsumerWidget {
  const ArrangeFooter({super.key, required this.albumId});

  final String albumId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(photoArrangementProvider(albumId));
    if (!state.isDirty) return const SizedBox.shrink();
    final viewModel = ref.read(photoArrangementProvider(albumId).notifier);
    return BottomActions(
      child: Column(
        // En la barra de abajo: solo lo que mide, no toda la pantalla.
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: 'Guardar orden',
            isLoading: state.isSaving,
            loadingLabel: 'Guardando el orden',
            onPressed: viewModel.save,
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'Descartar',
            onPressed: state.isSaving ? null : viewModel.discard,
          ),
          FormMessage(state.errorMessage),
        ],
      ),
    );
  }
}

/// Salir del álbum con un orden sin guardar pide confirmar. true si se
/// puede salir (y el borrador ya se descartó).
Future<bool> confirmLeaveWithArrangement(
  BuildContext context,
  WidgetRef ref,
  String albumId,
) async {
  final provider = photoArrangementProvider(albumId);
  final state = ref.read(provider);
  if (state.isSaving) return false;
  if (!state.isDirty) return true;
  if (!await confirmLeaveArrange(context)) return false;
  if (context.mounted) ref.read(provider.notifier).discard();
  return context.mounted;
}

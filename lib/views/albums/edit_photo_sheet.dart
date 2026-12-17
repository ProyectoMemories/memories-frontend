import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/photo.dart';
import '../../view_models/albums/edit_photo_view_model.dart';
import '../../view_models/auth/register_view_model.dart' show todayProvider;
import '../theme/app_layout.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_picker_field.dart';
import '../widgets/app_sheet.dart';
import '../widgets/form_error_text.dart';
import 'photo_date_sheet.dart';
import 'photo_date_text.dart';
import 'photo_place_field.dart';

/// Abre "Editar foto" (HU-24, P3): la fecha y el lugar de una foto subida.
Future<void> showEditPhotoSheet(
  BuildContext context, {
  required String albumId,
  required Photo photo,
}) => showAppSheet<void>(
  context,
  canDragToClose: false,
  builder: (_) => EditPhotoSheet(albumId: albumId, photo: photo),
);

class EditPhotoSheet extends ConsumerWidget {
  const EditPhotoSheet({super.key, required this.albumId, required this.photo});

  final String albumId;
  final Photo photo;

  EditPhotoArgs get _args => (albumId: albumId, photo: photo);

  Future<void> _pickDate(BuildContext context, WidgetRef ref) async {
    final date = await showPhotoDateSheet(
      context,
      initial: ref.read(editPhotoProvider(_args)).date,
      today: ref.read(todayProvider)(),
    );
    if (date != null) ref.read(editPhotoProvider(_args).notifier).setDate(date);
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final close = await ref.read(editPhotoProvider(_args).notifier).save();
    if (close && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(editPhotoProvider(_args));
    final viewModel = ref.read(editPhotoProvider(_args).notifier);
    final saving = state.isSaving;
    return PopScope(
      canPop: !saving,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Editar foto',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
          AppPickerField(
            label: 'Fecha de la foto',
            valueText: photoDateText(state.date),
            placeholder: '',
            icon: Icons.calendar_today_outlined,
            onTap: saving ? null : () => _pickDate(context, ref),
          ),
          const SizedBox(height: AppSpacing.betweenSections),
          PhotoPlaceField(
            location: state.location,
            onChanged: viewModel.setLocation,
            enabled: !saving,
          ),
          FormMessage(state.errorMessage),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Guardar cambios',
            isLoading: saving,
            onPressed: state.hasChanges ? () => _save(context, ref) : null,
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'Cancelar',
            onPressed: saving ? null : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

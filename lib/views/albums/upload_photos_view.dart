import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../view_models/albums/upload_photos_view_model.dart';
import '../../view_models/auth/register_view_model.dart' show todayProvider;
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_checkbox_row.dart';
import '../widgets/app_picker_field.dart';
import '../widgets/app_toast.dart';
import '../widgets/auth_top_bar.dart';
import '../widgets/bottom_actions.dart';
import '../widgets/max_width_box.dart';
import 'leave_upload_sheet.dart';
import 'photo_date_sheet.dart';
import 'photo_date_text.dart';
import 'photo_place_field.dart';
import 'picked_photo_strip.dart';

/// Bajo la fecha: de dónde salió o qué se puede dejar sin elegir (HU-25,
/// HU-26).
const fromPhotoHint = 'Desde la foto';
const dateHint = 'El año es obligatorio; el mes y el día, opcionales.';

/// Se quitaron todas las fotos elegidas: se puede elegir otras o cerrar.
const noPhotosPickedText = 'No hay fotos elegidas.';

/// "Subir fotos" (HU-17, V4SubirFotos, design.md §12.4). Al entrar abre la
/// galería; si se cancela sin elegir, vuelve al álbum.
class UploadPhotosView extends ConsumerStatefulWidget {
  const UploadPhotosView({super.key, required this.albumId});

  final String albumId;

  @override
  ConsumerState<UploadPhotosView> createState() => _UploadPhotosViewState();
}

class _UploadPhotosViewState extends ConsumerState<UploadPhotosView> {
  UploadPhotosViewModel get _viewModel =>
      ref.read(uploadPhotosProvider(widget.albumId).notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _pickFirst());
  }

  Future<void> _pickFirst() async {
    await _viewModel.pick();
    if (!mounted) return;
    if (ref.read(uploadPhotosProvider(widget.albumId)).items.isEmpty) {
      context.pop();
    }
  }

  /// Terminó mientras "¿Dejar de subir?" estaba abierta: se sale al
  /// cerrarla, elija lo que elija.
  bool _finished = false;

  Future<void> _upload() async {
    final result = await _viewModel.upload();
    if (!mounted) return;
    switch (result.outcome) {
      case UploadOutcome.allUploaded || UploadOutcome.stopped:
        // Con la hoja encima, pop la cerraría a ella y no a la pantalla.
        if (ModalRoute.of(context)?.isCurrent ?? true) {
          context.pop();
        } else {
          _finished = true;
        }
      case UploadOutcome.someFailed:
        showAppToast(context, result.notice!);
      case UploadOutcome.ignored:
        break;
    }
  }

  /// Mientras sube, salir pide confirmar; las que ya subieron se quedan.
  Future<void> _close() async {
    final state = ref.read(uploadPhotosProvider(widget.albumId));
    if (state.isUploading) {
      final leave = await confirmLeaveUpload(context);
      if (!leave && !_finished) return;
    }
    if (mounted) context.pop();
  }

  Future<void> _pickDate(UploadItem item) async {
    final date = await showPhotoDateSheet(
      context,
      initial: item.date,
      today: ref.read(todayProvider)(),
    );
    if (date != null) _viewModel.setDate(date);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(uploadPhotosProvider(widget.albumId));
    final item = state.selectedItem;
    return PopScope(
      canPop: !state.isUploading,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        body: SafeArea(
          // La lista ocupa todo el ancho (su barra va al borde en PC).
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MaxWidthBox(
                child: AuthTopBar(
                  title: 'Subir fotos',
                  isClose: true,
                  onBack: _close,
                ),
              ),
              Expanded(
                child: item == null
                    ? _NoPhotos(onPick: _viewModel.pick)
                    : _Form(
                        state: state,
                        item: item,
                        viewModel: _viewModel,
                        onPickDate: () => _pickDate(item),
                      ),
              ),
              if (state.items.isNotEmpty)
                BottomActions(
                  child: _Footer(
                    state: state,
                    viewModel: _viewModel,
                    onUpload: _upload,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sin fotos elegidas (se quitaron todas): en vez de una pantalla vacía.
class _NoPhotos extends StatelessWidget {
  const _NoPhotos({required this.onPick});

  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return MaxWidthBox(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              noPhotosPickedText,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Elegir fotos',
              icon: Icons.photo_library_outlined,
              onPressed: onPick,
            ),
          ],
        ),
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({
    required this.state,
    required this.item,
    required this.viewModel,
    required this.onPickDate,
  });

  final UploadPhotosState state;
  final UploadItem item;
  final UploadPhotosViewModel viewModel;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final busy = state.isUploading;
    final canAdd = !busy && state.items.length < maxPhotosPerUpload;
    final placeProblem = item.problem == UploadProblem.invalidLocation;
    return CenteredScrollArea(
      builder: (context, side, _) => ListView(
        padding: EdgeInsets.fromLTRB(20 + side, 8, 20 + side, 24),
        children: [
          PickedPhotoStrip(
            items: state.items,
            selected: state.selected,
            onSelect: viewModel.select,
            onRemove: busy ? null : viewModel.remove,
            onAdd: canAdd ? viewModel.pick : null,
          ),
          if (state.rejected.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              rejectedPhotosNotice(state.rejected),
              style: textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.danger,
              ),
            ),
          ],
          if (state.tooManyPicked) ...[
            const SizedBox(height: 6),
            Text(
              maxPhotosNotice,
              style: textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              'FOTO ${state.selected + 1} DE ${state.items.length}',
              style: textTheme.labelMedium,
            ),
          ),
          const SizedBox(height: 12),
          AppPickerField(
            label: 'Fecha de la foto',
            valueText: photoDateText(item.date),
            placeholder: '',
            icon: Icons.calendar_today_outlined,
            onTap: busy ? null : onPickDate,
            helperText: item.fromPhoto ? fromPhotoHint : dateHint,
            helperIcon: item.fromPhoto ? Icons.photo_camera_outlined : null,
            errorText: placeProblem ? null : item.problem?.message,
          ),
          const SizedBox(height: AppSpacing.betweenSections),
          PhotoPlaceField(
            location: item.location,
            onChanged: viewModel.setLocation,
            enabled: !busy,
            errorText: placeProblem ? item.problem?.message : null,
          ),
        ],
      ),
    );
  }
}

/// Abajo, en `BottomActions`: "Usar esta fecha en las N fotos", "Usar este
/// lugar en las N fotos" y el botón (P5 de A4d).
class _Footer extends StatelessWidget {
  const _Footer({
    required this.state,
    required this.viewModel,
    required this.onUpload,
  });

  final UploadPhotosState state;
  final UploadPhotosViewModel viewModel;
  final VoidCallback onUpload;

  String get _label {
    final count = state.items.length;
    final photos = count == 1 ? '1 foto' : '$count fotos';
    return state.isRetry ? 'Reintentar $photos' : 'Subir $photos';
  }

  @override
  Widget build(BuildContext context) {
    final uploading = state.uploading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.items.length > 1) ...[
          AppCheckboxRow(
            value: state.sameDate,
            onChanged: viewModel.setSameDate,
            enabled: uploading == null,
            label: 'Usar esta fecha en las ${state.items.length} fotos',
          ),
          const SizedBox(height: 4),
          AppCheckboxRow(
            value: state.samePlace,
            onChanged: viewModel.setSamePlace,
            enabled: uploading == null,
            label: 'Usar este lugar en las ${state.items.length} fotos',
          ),
          const SizedBox(height: 12),
        ],
        PrimaryButton(
          label: _label,
          icon: Icons.upload,
          isLoading: uploading != null,
          loadingLabel: uploading == null
              ? null
              : 'Subiendo ${uploading.current} de ${uploading.total}…',
          onPressed: onUpload,
        ),
      ],
    );
  }
}

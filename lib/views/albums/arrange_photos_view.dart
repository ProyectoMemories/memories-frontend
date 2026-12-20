import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/api_error.dart';
import '../../view_models/albums/album_view_model.dart';
import '../../view_models/albums/arrange_photos_view_model.dart';
import '../app_router.dart';
import '../theme/app_colors.dart';
import '../widgets/app_buttons.dart';
import '../widgets/auth_top_bar.dart';
import '../widgets/bottom_actions.dart';
import '../widgets/form_error_text.dart';
import '../widgets/max_width_box.dart';
import '../widgets/retry_message.dart';
import 'album_card.dart' show albumCoverColor;
import 'leave_arrange_sheet.dart';
import 'reorderable_photo_grid.dart';

/// "Ordenar fotos" (HU-30, design.md §16.3): todas las fotos del álbum para
/// arrastrarlas a su lugar y "Guardar orden" una sola vez.
class ArrangePhotosView extends ConsumerStatefulWidget {
  const ArrangePhotosView({super.key, required this.albumId});

  final String albumId;

  @override
  ConsumerState<ArrangePhotosView> createState() => _ArrangePhotosViewState();
}

class _ArrangePhotosViewState extends ConsumerState<ArrangePhotosView> {
  /// Ya se decidió salir: el PopScope deja pasar el pop.
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    // Un aviso del álbum ("Orden de las fotos cambiado.") pasaría a esta
    // pantalla y taparía "Guardar orden" hasta irse solo.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    });
  }

  void _back() {
    setState(() => _leaving = true);
    // Si se abrió directo por la ruta, no hay a dónde volver.
    context.canPop()
        ? context.pop()
        : context.go(AppRoutes.album(widget.albumId));
  }

  /// Con cambios sin guardar, salir pide confirmar.
  Future<void> _close() async {
    final async = ref.read(arrangePhotosProvider(widget.albumId));
    // Lo mismo que muestra la pantalla: recargando o con error no hay
    // cambios que perder.
    final state = async.isLoading || async.hasError ? null : async.value;
    if (state != null && state.isSaving) return;
    if (state != null && state.isDirty) {
      final leave = await confirmLeaveArrange(context);
      if (!leave || !mounted) return;
    }
    _back();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      arrangePhotosProvider(widget.albumId).select((s) => s.value?.outcome),
      (_, outcome) {
        // El aviso ("Orden guardado", "El dueño cambió…") sale en el álbum;
        // si ya no está, el álbum dice "no disponible".
        if (outcome != null) _back();
      },
    );
    final async = ref.watch(arrangePhotosProvider(widget.albumId));
    // Mientras recarga (por ejemplo, después de un 409) o si falló, no hay
    // nada que guardar y la ✕ funciona.
    final state = async.isLoading || async.hasError ? null : async.value;
    final saving = state?.isSaving ?? false;
    return PopScope(
      canPop: _leaving || !(state?.isDirty ?? false),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        body: SafeArea(
          // La cuadrícula ocupa todo el ancho (su barra va al borde en PC).
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MaxWidthBox(
                child: AuthTopBar(
                  title: 'Ordenar fotos',
                  isClose: true,
                  onBack: saving ? null : _close,
                ),
              ),
              if (saving)
                const LinearProgressIndicator(
                  semanticsLabel: 'Guardando el orden',
                ),
              Expanded(child: _Body(albumId: widget.albumId)),
              if (state != null && state.photos.length > 1)
                BottomActions(
                  child: _Footer(albumId: widget.albumId, state: state),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Mover antes" y "Mover después" (con una foto elegida) y "Guardar orden".
class _Footer extends ConsumerWidget {
  const _Footer({required this.albumId, required this.state});

  final String albumId;
  final ArrangeState state;

  void _step(BuildContext context, WidgetRef ref, int delta) {
    final viewModel = ref.read(arrangePhotosProvider(albumId).notifier);
    final index = viewModel.moveSelected(delta);
    if (index == null) return;
    SemanticsService.sendAnnouncement(
      View.of(context),
      'Ahora es la ${index + 1} de ${state.photos.length}',
      Directionality.of(context),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(arrangePhotosProvider(albumId).notifier);
    final index = state.selectedIndex;
    final enabled = !state.isSaving;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (index != null) ...[
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: 'Mover antes',
                  icon: Icons.arrow_back,
                  onPressed: enabled && index > 0
                      ? () => _step(context, ref, -1)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SecondaryButton(
                  label: 'Mover después',
                  icon: Icons.arrow_forward,
                  onPressed: enabled && index < state.photos.length - 1
                      ? () => _step(context, ref, 1)
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        PrimaryButton(
          label: 'Guardar orden',
          isLoading: state.isSaving,
          loadingLabel: 'Guardando el orden',
          onPressed: state.isDirty ? viewModel.save : null,
        ),
        FormMessage(state.errorMessage),
      ],
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.albumId});

  final String albumId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(arrangePhotosProvider(albumId));
    final album = ref.watch(albumProvider(albumId)).value;
    final viewModel = ref.read(arrangePhotosProvider(albumId).notifier);
    final state = async.isLoading ? null : async.value;
    final textTheme = Theme.of(context).textTheme;
    if (async.hasError && !async.isLoading) {
      final gone =
          async.error is ApiError &&
          (async.error! as ApiError).code == ApiErrorCode.notFound;
      return MaxWidthBox(
        child: gone
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: FormErrorText('Este álbum ya no está disponible.'),
              )
            : RetryMessage(
                message: 'No pudimos cargar las fotos.',
                onRetry: () => ref.invalidate(arrangePhotosProvider(albumId)),
              ),
      );
    }
    if (state == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(semanticsLabel: 'Cargando las fotos'),
            SizedBox(height: 12),
            ExcludeSemantics(child: Text('Cargando las fotos…')),
          ],
        ),
      );
    }
    if (state.photos.length < 2) {
      return MaxWidthBox(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            state.photos.isEmpty
                ? 'Todavía no hay fotos.'
                : 'Con una sola foto no hay nada que ordenar.',
            style: textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return CenteredScrollArea(
      builder: (context, side, _) => CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20 + side, 8, 20 + side, 24),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Arrastra cada foto a su lugar (en el teléfono, '
                      'mantenla apretada primero) o tócala y usa «Mover '
                      'antes» y «Mover después».',
                      style: textTheme.bodyMedium,
                    ),
                  ),
                ),
                SliverReorderablePhotoGrid(
                  albumId: albumId,
                  photos: state.photos,
                  placeholder: album == null
                      ? AppColors.iconTile
                      : albumCoverColor(album.category),
                  enabled: !state.isSaving,
                  selectedId: state.selectedId,
                  onSelect: viewModel.select,
                  onMove: viewModel.move,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

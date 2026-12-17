import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/photo.dart';
import '../../view_models/albums/place_picker_view_model.dart';
import '../theme/app_colors.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_top_bar.dart';
import '../widgets/max_width_box.dart';
import 'photo_map.dart';
import 'place_result_row.dart';

/// Abre "Lugar de la foto" encima (P4: sin ruta propia) y devuelve el lugar
/// elegido, o null si se vuelve sin elegir.
Future<PhotoLocation?> showPlacePicker(
  BuildContext context, {
  PhotoLocation? initial,
}) => Navigator.of(context).push(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => PlacePickerView(initial: initial),
  ),
);

/// "Lugar de la foto" (HU-23, V4CambiarLugar, design.md §14.4): buscar o
/// tocar el mapa, y "Usar este lugar".
class PlacePickerView extends ConsumerStatefulWidget {
  const PlacePickerView({super.key, this.initial});

  final PhotoLocation? initial;

  static const note =
      'Resultados de OpenStreetMap. También puedes tocar el mapa para marcar '
      'el punto.';

  @override
  ConsumerState<PlacePickerView> createState() => _PlacePickerViewState();
}

class _PlacePickerViewState extends ConsumerState<PlacePickerView> {
  final _query = TextEditingController();

  PlacePickerViewModel get _viewModel =>
      ref.read(placePickerProvider(widget.initial).notifier);

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    FocusScope.of(context).unfocus();
    await _viewModel.search(_query.text);
    if (!mounted) return;
    final state = ref.read(placePickerProvider(widget.initial));
    if (state.results.isNotEmpty) {
      final count = state.results.length;
      SemanticsService.sendAnnouncement(
        View.of(context),
        count == 1 ? '1 lugar encontrado' : '$count lugares encontrados',
        Directionality.of(context),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(placePickerProvider(widget.initial));
    final chosen = state.chosen;
    return Scaffold(
      body: SafeArea(
        // La lista ocupa todo el ancho (su barra va al borde en PC).
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MaxWidthBox(
              child: AuthTopBar(
                title: 'Lugar de la foto',
                onBack: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final side = centeredSide(constraints.maxWidth);
                  return ListView(
                    padding: EdgeInsets.fromLTRB(20 + side, 8, 20 + side, 24),
                    children: [
                      AppTextField(
                        label: 'Buscar un lugar',
                        controller: _query,
                        hint: 'Machu Picchu, Cusco',
                        prefix: const Icon(Icons.search, size: 22),
                        suffix: IconButton(
                          tooltip: 'Buscar',
                          icon: const Icon(Icons.arrow_forward),
                          onPressed: _search,
                        ),
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _search(),
                      ),
                      const SizedBox(height: 12),
                      PhotoMap(
                        point: state.pin,
                        // En PC sobra pantalla: el mapa más alto.
                        height: constraints.maxWidth >= 600 ? 240 : 150,
                        semanticLabel:
                            'Mapa. Toca un punto para marcar el lugar.',
                        onTap: _viewModel.pickPoint,
                      ),
                      const SizedBox(height: 8),
                      _Results(state: state, onSelect: _viewModel.select),
                      const SizedBox(height: 12),
                      Text(
                        PlacePickerView.note,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            MaxWidthBox(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.divider)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: PrimaryButton(
                    label: 'Usar este lugar',
                    icon: Icons.check,
                    onPressed: chosen == null
                        ? null
                        : () => Navigator.of(context).pop(chosen),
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

/// Lo que va bajo el mapa: buscando, los resultados, el lugar elegido de
/// antes, "Lugar sin nombre" o el mensaje.
class _Results extends StatelessWidget {
  const _Results({required this.state, required this.onSelect});

  final PlacePickerState state;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final chosen = state.chosen;
    final message = state.message;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        switch (state.status) {
          PlacePickerStatus.searching => const _Busy('Buscando…'),
          PlacePickerStatus.naming => const _Busy('Buscando el nombre…'),
          PlacePickerStatus.noName => const PlaceResultRow(
            name: 'Lugar sin nombre',
            detail: null,
            selected: false,
            muted: true,
          ),
          PlacePickerStatus.idle when state.results.isNotEmpty => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, place) in state.results.indexed)
                PlaceResultRow(
                  name: place.name,
                  detail: place.detail,
                  selected: index == state.selectedIndex,
                  onTap: () => onSelect(index),
                ),
            ],
          ),
          // El lugar que la foto ya tenía, marcado.
          PlacePickerStatus.idle when chosen != null => PlaceResultRow(
            name: chosen.name,
            detail: null,
            selected: true,
          ),
          PlacePickerStatus.idle => const SizedBox.shrink(),
        },
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: message == noResultsMessage || message == noNameMessage
                      ? AppColors.textSecondary
                      : AppColors.danger,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Busy extends StatelessWidget {
  const _Busy(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: text,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Row(
            children: [
              const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 10),
              Text(
                text,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

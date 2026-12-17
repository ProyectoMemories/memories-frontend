import 'package:flutter/material.dart';

import '../../repositories/photo.dart';
import '../theme/app_colors.dart';
import '../widgets/app_picker_field.dart';
import 'photo_place_card.dart';
import 'place_picker_view.dart';

/// "LUGAR · OPCIONAL" en "Subir fotos" y "Editar foto" (HU-21, HU-24): sin
/// lugar, la caja "Agregar lugar"; con lugar, la tarjeta con el mapa,
/// "Cambiar" y "Quitar lugar". Abre "Lugar de la foto".
class PhotoPlaceField extends StatelessWidget {
  const PhotoPlaceField({
    super.key,
    required this.location,
    required this.onChanged,
    this.enabled = true,
    this.errorText,
  });

  final PhotoLocation? location;

  /// Con el lugar elegido, o null al quitarlo.
  final ValueChanged<PhotoLocation?> onChanged;
  final bool enabled;
  final String? errorText;

  static const label = 'Lugar · opcional';

  Future<void> _pick(BuildContext context) async {
    final picked = await showPlacePicker(context, initial: location);
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final location = this.location;
    final errorText = this.errorText;
    if (location == null) {
      return AppPickerField(
        label: label,
        valueText: null,
        placeholder: 'Agregar lugar',
        icon: Icons.location_on_outlined,
        onTap: enabled ? () => _pick(context) : null,
        errorText: errorText,
      );
    }
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(label.toUpperCase(), style: textTheme.labelMedium),
        ),
        const SizedBox(height: 6),
        PhotoPlaceCard(
          location: location,
          mapHeight: 120,
          onChange: enabled ? () => _pick(context) : null,
          onRemove: enabled ? () => onChanged(null) : null,
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Text(
            errorText,
            style: textTheme.labelSmall?.copyWith(color: AppColors.danger),
          ),
        ],
      ],
    );
  }
}

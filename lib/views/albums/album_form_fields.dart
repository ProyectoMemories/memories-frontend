import 'package:flutter/material.dart';

import '../../repositories/albums_repository.dart';
import '../../view_models/albums/album_form_view_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../widgets/app_choice_chip.dart';
import '../widgets/app_date_field.dart';
import '../widgets/app_segmented.dart';
import '../widgets/app_text_field.dart';

/// "CATEGORÍA": las ocho base y "+ Personalizada", que abre su campo (HU-02).
class AlbumCategoryField extends StatelessWidget {
  const AlbumCategoryField({
    super.key,
    required this.input,
    required this.customController,
    required this.onChanged,
    required this.errors,
    required this.enabled,
  });

  final AlbumInput input;
  final TextEditingController customController;
  final ValueChanged<AlbumInput> onChanged;
  final Map<AlbumField, String> errors;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final error = errors[AlbumField.category];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel('Categoría'),
        const SizedBox(height: 4),
        Wrap(
          spacing: 7,
          children: [
            for (final base in AlbumBaseCategory.values)
              AppChoiceChip(
                label: base.label,
                selected: !input.isCustomCategory && input.baseCategory == base,
                onSelected: enabled
                    ? () => onChanged(
                        input.copyWith(
                          baseCategory: base,
                          isCustomCategory: false,
                        ),
                      )
                    : null,
              ),
            AppChoiceChip(
              label: 'Personalizada',
              icon: Icons.add,
              outlined: true,
              selected: input.isCustomCategory,
              onSelected: enabled
                  ? () => onChanged(input.copyWith(isCustomCategory: true))
                  : null,
            ),
          ],
        ),
        if (error != null)
          Text(
            error,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.danger),
          ),
        if (input.isCustomCategory) ...[
          const SizedBox(height: AppSpacing.betweenFields),
          AppTextField(
            label: 'Nombre de la categoría',
            controller: customController,
            maxLength: AlbumLimits.custom,
            errorText: errors[AlbumField.customCategory],
            enabled: enabled,
          ),
        ],
      ],
    );
  }
}

/// Largos de RN-36 y RN-63 que el formulario no deja pasar.
abstract final class AlbumLimits {
  static const name = 100;
  static const custom = 50;
  static const description = 500;
}

/// "FECHA · opcional": "Sin fecha · Un día · Rango" y sus campos (HU-02).
class AlbumDateField extends StatelessWidget {
  const AlbumDateField({
    super.key,
    required this.input,
    required this.onChanged,
    required this.errors,
    required this.enabled,
    required this.today,
  });

  final AlbumInput input;
  final ValueChanged<AlbumInput> onChanged;
  final Map<AlbumField, String> errors;
  final bool enabled;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final mode = input.dateMode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel('Fecha · opcional'),
        const SizedBox(height: 8),
        AppSegmented<AlbumDateMode>(
          values: AlbumDateMode.values,
          selected: mode,
          labelOf: (mode) => mode.label,
          onSelected: enabled
              ? (mode) => onChanged(input.copyWith(dateMode: mode))
              : null,
        ),
        if (mode == AlbumDateMode.day) ...[
          const SizedBox(height: 8),
          _date('Día', '¿Qué día fue?', input.dateStart, AlbumField.dateStart),
        ],
        if (mode == AlbumDateMode.range) ...[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Expanded(
                child: _date(
                  'Desde',
                  '¿Desde cuándo?',
                  input.dateStart,
                  AlbumField.dateStart,
                ),
              ),
              Expanded(
                child: _date(
                  'Hasta',
                  '¿Hasta cuándo?',
                  input.dateEnd,
                  AlbumField.dateEnd,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _date(String label, String title, DateTime? value, AlbumField field) {
    return AppDateField(
      label: label,
      sheetTitle: title,
      value: value,
      // Propuesta aprobada: de 1900 al 31 de diciembre del año siguiente.
      firstDate: DateTime(1900),
      lastDate: DateTime(today.year + 1, 12, 31),
      startAt: value ?? input.dateStart ?? today,
      errorText: errors[field],
      enabled: enabled,
      onChanged: (date) => onChanged(
        field == AlbumField.dateEnd
            ? input.copyWith(dateEnd: date)
            : input.copyWith(dateStart: date),
      ),
    );
  }
}

/// Etiqueta de un grupo de opciones, igual que la de los campos.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelMedium,
    ),
  );
}

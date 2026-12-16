import 'package:flutter/material.dart';

import '../../view_models/albums/upload_photos_view_model.dart';
import '../theme/app_colors.dart';

/// Tira de las fotos elegidas en "Subir fotos" (V4SubirFotos): miniaturas
/// de 64 px, la elegida con contorno, un punto rojo en las que fallaron, ✕
/// para quitar la elegida y "+" para agregar más.
class PickedPhotoStrip extends StatelessWidget {
  const PickedPhotoStrip({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
    required this.onRemove,
    required this.onAdd,
  });

  final List<UploadItem> items;
  final int selected;
  final ValueChanged<int> onSelect;

  /// null mientras sube: no se quita ni se agrega nada.
  final ValueChanged<int>? onRemove;
  final VoidCallback? onAdd;

  static const _size = 64.0;

  @override
  Widget build(BuildContext context) {
    final onAdd = this.onAdd;
    return SizedBox(
      // Lugar para el contorno de la elegida y su ✕.
      height: _size + 16,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(8),
        itemCount: items.length + (onAdd == null ? 0 : 1),
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) => index == items.length
            ? _AddTile(onTap: onAdd!)
            : _Thumb(
                item: items[index],
                number: index + 1,
                total: items.length,
                isSelected: index == selected,
                onTap: () => onSelect(index),
                onRemove: onRemove == null ? null : () => onRemove!(index),
              ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.item,
    required this.number,
    required this.total,
    required this.isSelected,
    required this.onTap,
    required this.onRemove,
  });

  final UploadItem item;
  final int number;
  final int total;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  static const _size = PickedPhotoStrip._size;

  String get _label => [
    'Foto $number de $total',
    if (isSelected) 'elegida',
    if (item.problem case final problem?) 'no se subió: ${problem.message}',
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    final onRemove = this.onRemove;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Semantics(
          button: true,
          selected: isSelected,
          label: _label,
          excludeSemantics: true,
          onTap: onTap,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: _size,
              height: _size,
              foregroundDecoration: isSelected
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.primary,
                        width: 3,
                        strokeAlign: BorderSide.strokeAlignOutside,
                      ),
                    )
                  : null,
              child: Opacity(
                opacity: isSelected ? 1 : .75,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    item.photo.bytes,
                    fit: BoxFit.cover,
                    // Solo se necesita chica: no se decodifica la foto
                    // entera para la tira.
                    cacheWidth: 192,
                    errorBuilder: (_, _, _) => const ColoredBox(
                      color: AppColors.coverSand,
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.surface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (item.problem != null)
          const Positioned(left: -3, top: -3, child: _ErrorDot()),
        if (isSelected && onRemove != null)
          Positioned(right: -8, top: -8, child: _RemoveButton(onRemove)),
      ],
    );
  }
}

class _ErrorDot extends StatelessWidget {
  const _ErrorDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: AppColors.danger,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.surface, width: 2),
      ),
    );
  }
}

class _RemoveButton extends StatelessWidget {
  const _RemoveButton(this.onPressed);

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Quitar esta foto',
      excludeSemantics: true,
      onTap: onPressed,
      child: GestureDetector(
        onTap: onPressed,
        // 28 px que se tocan; el círculo se ve de 22.
        child: Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          color: Colors.transparent,
          child: Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: AppColors.textPrimary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.close, size: 14, color: AppColors.surface),
          ),
        ),
      ),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Agregar más fotos',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: PickedPhotoStrip._size,
          height: PickedPhotoStrip._size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            // El mockup lo dibuja punteado; Flutter no tiene borde
            // punteado propio y uno continuo del mismo color se lee igual.
            border: Border.all(color: AppColors.chipDashed, width: 2),
          ),
          child: const Icon(Icons.add, color: AppColors.chipText),
        ),
      ),
    );
  }
}

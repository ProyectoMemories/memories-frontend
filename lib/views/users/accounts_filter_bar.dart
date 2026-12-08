import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../view_models/users/accounts_view_model.dart';
import '../theme/app_colors.dart';

/// Filtros de Administración (U5c), uno a la vez. En pantallas anchas pasan a
/// otra línea si no caben; en el teléfono la fila se desliza de lado.
class AccountsFilterBar extends StatelessWidget {
  const AccountsFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  /// Desde este ancho los filtros se acomodan en líneas en vez de deslizarse.
  static const wrapFrom = 600.0;

  final AccountsFilter selected;
  final ValueChanged<AccountsFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final chips = [
      for (final filter in AccountsFilter.values) _chip(context, filter),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= wrapFrom) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(spacing: 8, runSpacing: 4, children: chips),
          );
        }
        // En web también se arrastra con el mouse, como las ruedas de fecha.
        return ScrollConfiguration(
          behavior: ScrollConfiguration.of(context)
              .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                for (final (index, chip) in chips.indexed) ...[
                  if (index > 0) const SizedBox(width: 8),
                  chip,
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _chip(BuildContext context, AccountsFilter filter) {
    final isSelected = filter == selected;
    return ChoiceChip(
      label: Text(filter.label),
      selected: isSelected,
      onSelected: (_) => onSelected(filter),
      showCheckmark: false,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      // Igual que las etiquetas de la tarjeta de cuenta (12 px, 700).
      labelStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: isSelected ? AppColors.onPrimary : AppColors.textPrimary,
      ),
      color: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.primary
            : AppColors.surface,
      ),
      side: BorderSide(
        color: isSelected ? AppColors.primary : AppColors.border,
      ),
      shape: const StadiumBorder(),
    );
  }
}

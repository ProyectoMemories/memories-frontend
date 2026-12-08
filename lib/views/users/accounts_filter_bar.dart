import 'package:flutter/material.dart';

import '../../view_models/users/accounts_view_model.dart';
import '../theme/app_colors.dart';

/// Filtros de Administración (U5c): uno a la vez, en una fila que se desliza
/// de lado si no cabe.
class AccountsFilterBar extends StatelessWidget {
  const AccountsFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final AccountsFilter selected;
  final ValueChanged<AccountsFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (final filter in AccountsFilter.values) ...[
            if (filter != AccountsFilter.values.first) const SizedBox(width: 8),
            ChoiceChip(
              label: Text(filter.label),
              selected: filter == selected,
              onSelected: (_) => onSelected(filter),
              showCheckmark: false,
              materialTapTargetSize: MaterialTapTargetSize.padded,
              labelStyle: textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: filter == selected
                    ? AppColors.onPrimary
                    : AppColors.textPrimary,
              ),
              color: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? AppColors.primary
                    : AppColors.surface,
              ),
              side: BorderSide(
                color: filter == selected
                    ? AppColors.primary
                    : AppColors.border,
              ),
              shape: const StadiumBorder(),
            ),
          ],
        ],
      ),
    );
  }
}

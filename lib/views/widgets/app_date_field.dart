import 'package:flutter/material.dart';

import 'app_picker_field.dart';
import 'date_wheel_sheet.dart';

/// Campo de fecha con el estilo de los campos del mockup ("Fecha de
/// nacimiento"): muestra DD/MM/AAAA y abre la hoja de ruedas
/// ([showDateWheelSheet], design de auth §4).
class AppDateField extends StatelessWidget {
  const AppDateField({
    super.key,
    required this.label,
    required this.sheetTitle,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    required this.startAt,
    this.describe,
    this.helperText,
    this.errorText,
    this.enabled = true,
  });

  final String label;
  final String sheetTitle;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final DateTime firstDate;
  final DateTime lastDate;

  /// Dónde empiezan las ruedas mientras no hay fecha.
  final DateTime startAt;

  /// Línea bajo la fecha elegida en la hoja (por ejemplo, la edad).
  final DateNote Function(DateTime date)? describe;
  final String? helperText;
  final String? errorText;
  final bool enabled;

  static String format(DateTime date) =>
      '${_twoDigits(date.day)}/${_twoDigits(date.month)}/${date.year}';

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');

  Future<void> _pick(BuildContext context) async {
    final picked = await showDateWheelSheet(
      context,
      title: sheetTitle,
      initialDate: value,
      startAt: startAt,
      firstDate: firstDate,
      lastDate: lastDate,
      describe: describe,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final current = value;
    return AppPickerField(
      label: label,
      valueText: current == null ? null : format(current),
      placeholder: 'DD/MM/AAAA',
      icon: Icons.calendar_today_outlined,
      onTap: enabled ? () => _pick(context) : null,
      helperText: helperText,
      errorText: errorText,
    );
  }
}

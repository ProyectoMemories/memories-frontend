import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import 'app_buttons.dart';
import 'date_wheels.dart';
import 'spanish_dates.dart';

/// Línea bajo la fecha elegida; [warning] la pinta como aviso.
typedef DateNote = ({String text, bool warning});

/// Hoja inferior para elegir la fecha de nacimiento con tres ruedas (design
/// de auth §4). Devuelve la fecha o null si se cancela. [describe] da la línea
/// bajo la fecha, por ejemplo la edad. [firstDate] es un 1 de enero.
Future<DateTime?> showBirthDateSheet(
  BuildContext context, {
  required DateTime? initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  required DateNote Function(DateTime date) describe,
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    // Un solo diseño: en pantallas anchas, del ancho de la columna de auth.
    constraints: const BoxConstraints(maxWidth: AppLayout.narrowWidth),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => BirthDateSheet(
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      describe: describe,
    ),
  );
}

class BirthDateSheet extends StatefulWidget {
  const BirthDateSheet({
    super.key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.describe,
  });

  final DateTime? initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final DateNote Function(DateTime date) describe;

  /// Claves de las ruedas, para las pruebas.
  static const dayKey = ValueKey('birth-date-day');
  static const monthKey = ValueKey('birth-date-month');
  static const yearKey = ValueKey('birth-date-year');

  @override
  State<BirthDateSheet> createState() => _BirthDateSheetState();
}

class _BirthDateSheetState extends State<BirthDateSheet> {
  late int _year;
  late int _month;
  late int _day;

  /// La fecha no se cambia después (RN-71): solo se confirma una que la
  /// persona eligió, ya sea moviendo una rueda o porque ya la tenía.
  late bool _chosen;

  late final FixedExtentScrollController _days;
  late final FixedExtentScrollController _monthsWheel;
  late final FixedExtentScrollController _years;

  @override
  void initState() {
    super.initState();
    final start = widget.initialDate ?? DateTime(widget.lastDate.year - 18);
    _year = start.year;
    _month = start.month;
    _day = start.day;
    _chosen = widget.initialDate != null;
    _days = FixedExtentScrollController(initialItem: _day - 1);
    _monthsWheel = FixedExtentScrollController(initialItem: _month - 1);
    _years = FixedExtentScrollController(
      initialItem: _year - widget.firstDate.year,
    );
  }

  @override
  void dispose() {
    _days.dispose();
    _monthsWheel.dispose();
    _years.dispose();
    super.dispose();
  }

  DateTime get _date => DateTime(_year, _month, _day);

  /// Último mes que se puede elegir en [year]: no se pasa de hoy.
  int _lastMonth(int year) =>
      year == widget.lastDate.year ? widget.lastDate.month : 12;

  /// Último día que se puede elegir: el del mes y, este mes, el de hoy.
  int _lastDay(int year, int month) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final isCurrentMonth =
        year == widget.lastDate.year && month == widget.lastDate.month;
    return isCurrentMonth ? widget.lastDate.day : daysInMonth;
  }

  /// Aplica un cambio y ajusta mes y día si ya no caben (31 de febrero pasa
  /// a 28 o 29; no se pasa de hoy).
  void _update({int? year, int? month, int? day}) {
    setState(() {
      _chosen = true;
      _year = year ?? _year;
      _month = (month ?? _month).clamp(1, _lastMonth(_year));
      _day = (day ?? _day).clamp(1, _lastDay(_year, _month));
    });
    // Después del cuadro, para no mover una rueda mientras se dibuja. Ojo:
    // onSelectedItemChanged llega con cada valor que pasa en un arrastre, así
    // que el recorte se aplica también a los valores intermedios.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _settle(_monthsWheel, _month - 1);
      _settle(_days, _day - 1);
    });
  }

  void _settle(FixedExtentScrollController wheel, int index) {
    if (wheel.hasClients && wheel.selectedItem != index) {
      wheel.jumpToItem(index);
    }
  }

  /// Día, mes y año. Los días y los meses que se pueden elegir dependen de
  /// lo ya elegido (no se pasa de hoy).
  DateWheels _wheels() {
    return DateWheels(
      children: [
        DateWheel(
          key: BirthDateSheet.dayKey,
          label: 'Día',
          flex: 2,
          controller: _days,
          itemCount: _lastDay(_year, _month),
          selected: _day - 1,
          itemLabel: (index) => '${index + 1}',
          onSelected: (index) => _update(day: index + 1),
        ),
        DateWheel(
          key: BirthDateSheet.monthKey,
          label: 'Mes',
          flex: 4,
          controller: _monthsWheel,
          itemCount: _lastMonth(_year),
          selected: _month - 1,
          itemLabel: (index) => spanishMonths[index],
          onSelected: (index) => _update(month: index + 1),
        ),
        DateWheel(
          key: BirthDateSheet.yearKey,
          label: 'Año',
          flex: 3,
          controller: _years,
          itemCount: widget.lastDate.year - widget.firstDate.year + 1,
          selected: _year - widget.firstDate.year,
          itemLabel: (index) => '${widget.firstDate.year + index}',
          onSelected: (index) => _update(year: widget.firstDate.year + index),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final note = widget.describe(_date);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                '¿Cuándo naciste?',
                style: textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            _Preview(
              text: _chosen ? longDate(_date) : null,
              note: _chosen ? note : null,
            ),
            const SizedBox(height: 20),
            _wheels(),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Usar esta fecha',
              onPressed: _chosen
                  ? () => Navigator.of(context).pop(_date)
                  : null,
            ),
            const SizedBox(height: 12),
            SecondaryButton(
              label: 'Cancelar',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// La fecha en grande y su nota; antes de elegir, cómo hacerlo.
class _Preview extends StatelessWidget {
  const _Preview({required this.text, required this.note});

  final String? text;
  final DateNote? note;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final text = this.text;
    final note = this.note;
    return ConstrainedBox(
      // Mismo alto con y sin fecha: las ruedas no saltan al elegir.
      constraints: const BoxConstraints(minHeight: 76),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (text == null)
            Text(
              'Mueve las ruedas para elegir tu fecha.',
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            )
          else ...[
            Text(
              text,
              style: textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (note != null) ...[
              const SizedBox(height: 6),
              // Se anuncia al cambiar: el aviso de menor de 14 no pasa
              // desapercibido para el lector de pantalla.
              Semantics(
                liveRegion: true,
                child: Text(
                  note.text,
                  style: textTheme.labelLarge?.copyWith(
                    fontSize: 14,
                    color: note.warning ? AppColors.danger : AppColors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

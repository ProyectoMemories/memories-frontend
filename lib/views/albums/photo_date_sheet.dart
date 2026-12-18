import 'package:flutter/material.dart';

import '../../repositories/photo.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_sheet.dart';
import '../widgets/birth_date_preview.dart';
import '../widgets/date_wheels.dart';
import '../widgets/spanish_dates.dart';
import 'photo_date_text.dart';

/// Hoja con las ruedas de día, mes y año de una foto (HU-17, HU-26, RN-85),
/// igual que la del álbum, pero el mes empieza con "Sin mes" y el día con
/// "Sin día": basta con el año. No deja elegir una fecha futura. Devuelve la
/// fecha o null si se cancela.
Future<PhotoDate?> showPhotoDateSheet(
  BuildContext context, {
  required PhotoDate initial,
  required DateTime today,
}) => showAppSheet<PhotoDate>(
  context,
  builder: (context) => PhotoDateSheet(initial: initial, today: today),
);

class PhotoDateSheet extends StatefulWidget {
  const PhotoDateSheet({super.key, required this.initial, required this.today});

  final PhotoDate initial;
  final DateTime today;

  static const firstYear = 1900;

  /// Claves de las ruedas, para las pruebas.
  static const dayKey = ValueKey('photo-date-day');
  static const monthKey = ValueKey('photo-date-month');
  static const yearKey = ValueKey('photo-date-year');

  @override
  State<PhotoDateSheet> createState() => _PhotoDateSheetState();
}

class _PhotoDateSheetState extends State<PhotoDateSheet> {
  late int _year = widget.initial.year;

  /// 0 es "Sin mes".
  late int _month = widget.initial.month ?? 0;

  /// 0 es "Sin día".
  late int _day = widget.initial.day ?? 0;

  // Se cambia al volver de "Sin mes": la rueda del día se vuelve a armar y
  // debe nacer en "Sin día", no en el día con que se abrió la hoja.
  late var _days = FixedExtentScrollController(initialItem: _day);
  late final _months = FixedExtentScrollController(initialItem: _month);
  late final _years = FixedExtentScrollController(
    initialItem: _year - PhotoDateSheet.firstYear,
  );

  DateTime get _today => widget.today;

  @override
  void dispose() {
    _days.dispose();
    _months.dispose();
    _years.dispose();
    super.dispose();
  }

  PhotoDate get _date =>
      PhotoDate(_year, _month == 0 ? null : _month, _day == 0 ? null : _day);

  int _lastMonth(int year) => year == _today.year ? _today.month : 12;

  /// Sin mes no hay día: la rueda queda en "Sin día".
  int _lastDay(int year, int month) => month == 0
      ? 0
      : year == _today.year && month == _today.month
      ? _today.day
      : DateTime(year, month + 1, 0).day;

  /// Ajusta mes y día si ya no caben (31 de febrero, o un día futuro).
  void _update({int? year, int? month, int? day}) {
    setState(() {
      final wasWithoutMonth = _month == 0;
      _year = year ?? _year;
      _month = (month ?? _month).clamp(0, _lastMonth(_year));
      if (wasWithoutMonth && _month != 0) {
        _days.dispose();
        _days = FixedExtentScrollController();
      }
      _day = (day ?? _day).clamp(0, _lastDay(_year, _month));
    });
    // Después del cuadro, para no mover una rueda mientras se dibuja.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _settle(_months, _month);
      _settle(_days, _day);
    });
  }

  void _settle(FixedExtentScrollController wheel, int index) {
    if (wheel.hasClients && wheel.selectedItem != index) {
      wheel.jumpToItem(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Fecha de la foto',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16),
        BirthDatePreview(text: photoDateText(_date), note: null),
        const SizedBox(height: 20),
        DateWheels(
          children: [
            DateWheel(
              key: PhotoDateSheet.dayKey,
              label: 'Día',
              flex: 3,
              controller: _days,
              itemCount: _lastDay(_year, _month) + 1,
              selected: _day,
              itemLabel: (index) => index == 0 ? 'Sin día' : '$index',
              onSelected: (index) => _update(day: index),
              enabled: _month != 0,
            ),
            DateWheel(
              key: PhotoDateSheet.monthKey,
              label: 'Mes',
              flex: 4,
              controller: _months,
              itemCount: _lastMonth(_year) + 1,
              selected: _month,
              itemLabel: (index) =>
                  index == 0 ? 'Sin mes' : spanishMonths[index - 1],
              onSelected: (index) => _update(month: index),
            ),
            DateWheel(
              key: PhotoDateSheet.yearKey,
              label: 'Año',
              flex: 3,
              controller: _years,
              itemCount: _today.year - PhotoDateSheet.firstYear + 1,
              selected: _year - PhotoDateSheet.firstYear,
              itemLabel: (index) => '${PhotoDateSheet.firstYear + index}',
              onSelected: (index) =>
                  _update(year: PhotoDateSheet.firstYear + index),
            ),
          ],
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'Usar esta fecha',
          onPressed: () => Navigator.of(context).pop(_date),
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          label: 'Cancelar',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

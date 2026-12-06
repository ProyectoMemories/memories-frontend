import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../view_models/auth/auth_validators.dart' show AuthValidators;
import '../../view_models/auth/register_view_model.dart';
import '../app_router.dart';
import '../theme/app_layout.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_date_field.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_layouts.dart';
import '../widgets/birth_date_sheet.dart' show DateNote;
import '../widgets/form_error_text.dart';

/// Texto bajo la fecha en la hoja (design §4). La regla (RN-08) la decide
/// el ViewModel con `ageFor`; aquí solo se arma la frase. Con menos de 14 lo
/// avisa sin bloquear: el registro sigue a "Menor de 14".
DateNote ageNote(({int age, bool underage}) check) {
  final age = check.age;
  final years = age == 1 ? '1 año' : '$age años';
  if (!check.underage) {
    return (text: 'Tienes $years.', warning: false);
  }
  return (
    text:
        'Con esta fecha tendrías $years. Memories es para personas de '
        '${AuthValidators.minimumAge} años o más.',
    warning: true,
  );
}

/// Crear cuenta, paso 1 (HU-02): pantalla "Registro 1: datos" del mockup.
class RegisterView extends ConsumerStatefulWidget {
  const RegisterView({super.key});

  @override
  ConsumerState<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends ConsumerState<RegisterView> {
  final _firstName = TextEditingController();
  final _paternalSurname = TextEditingController();
  final _maternalSurname = TextEditingController();
  DateTime? _birthDate;

  @override
  void dispose() {
    _firstName.dispose();
    _paternalSurname.dispose();
    _maternalSurname.dispose();
    super.dispose();
  }

  void _next() {
    final result = ref
        .read(registerViewModelProvider.notifier)
        .next(
          firstName: _firstName.text,
          paternalSurname: _paternalSurname.text,
          maternalSurname: _maternalSurname.text,
          birthDate: _birthDate,
        );
    switch (result) {
      case NextStepResult.ready:
        context.go(AppRoutes.registerAccess);
      case NextStepResult.underage:
        context.go(AppRoutes.registerUnderage);
      case NextStepResult.incomplete:
        announceFieldErrors(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final errors = ref.watch(registerViewModelProvider).errors;
    final today = ref.watch(todayProvider)();

    void goBack() => context.go(AppRoutes.login);

    return AuthFormScaffold(
      onBack: goBack,
      topBar: AuthTopBar(title: 'Crear cuenta', onBack: goBack),
      progress: const StepProgress(current: 1, total: 2),
      title: 'Cuéntanos quién eres',
      footer: PrimaryButton(label: 'Siguiente', onPressed: _next),
      children: [
        AppTextField(
          label: 'Nombre',
          controller: _firstName,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.givenName],
          errorText: errors[RegisterField.firstName],
        ),
        const SizedBox(height: AppSpacing.betweenFields),
        AppTextField(
          label: 'Apellido paterno',
          controller: _paternalSurname,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.familyName],
          errorText: errors[RegisterField.paternalSurname],
        ),
        const SizedBox(height: AppSpacing.betweenFields),
        AppTextField(
          label: 'Apellido materno · opcional',
          controller: _maternalSurname,
          textInputAction: TextInputAction.done,
          errorText: errors[RegisterField.maternalSurname],
        ),
        const SizedBox(height: AppSpacing.betweenFields),
        AppDateField(
          label: 'Fecha de nacimiento',
          value: _birthDate,
          firstDate: DateTime(today.year - 120),
          lastDate: DateTime(today.year, today.month, today.day),
          // La fecha no se cambia después (propuesta de RN, design §7): se
          // avisa antes de crear la cuenta.
          helperText:
              'Debes tener al menos 14 años para usar Memories. Revísala '
              'bien: después no podrás cambiarla.',
          errorText: errors[RegisterField.birthDate],
          describe: (date) => ageNote(
            ref.read(registerViewModelProvider.notifier).ageFor(date),
          ),
          onChanged: (date) => setState(() => _birthDate = date),
        ),
      ],
    );
  }
}

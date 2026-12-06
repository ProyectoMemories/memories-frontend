import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../repositories/users_repository.dart';
import '../../view_models/users/edit_profile_view_model.dart';
import '../../view_models/users/my_profile_view_model.dart';
import '../app_router.dart';
import '../theme/app_layout.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_layouts.dart';
import '../widgets/form_error_text.dart';

/// "Editar perfil" (HU-02, D83): nombres, apellidos y usuario. El correo se
/// ve pero no se cambia, y la fecha de nacimiento no aparece (RN-71).
class EditProfileView extends ConsumerStatefulWidget {
  const EditProfileView({super.key});

  @override
  ConsumerState<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends ConsumerState<EditProfileView> {
  final _firstName = TextEditingController();
  final _paternalSurname = TextEditingController();
  final _maternalSurname = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();

  /// Perfil contra el que se comparan los cambios. Se llena una vez, con el
  /// primer perfil cargado; si se recarga, solo se actualiza la comparación.
  Profile? _original;

  @override
  void dispose() {
    _firstName.dispose();
    _paternalSurname.dispose();
    _maternalSurname.dispose();
    _username.dispose();
    _email.dispose();
    super.dispose();
  }

  void _fill(Profile profile) {
    _firstName.text = profile.firstName;
    _paternalSurname.text = profile.paternalSurname;
    _maternalSurname.text = profile.maternalSurname ?? '';
    _username.text = profile.username;
    _email.text = profile.email;
  }

  Future<void> _save() async {
    final original = _original;
    if (original == null) return;
    final result = await ref
        .read(editProfileViewModelProvider.notifier)
        .save(
          original: original,
          firstName: _firstName.text,
          paternalSurname: _paternalSurname.text,
          maternalSurname: _maternalSurname.text,
          username: _username.text,
        );
    if (!mounted) return;
    if (result != EditProfileResult.failed) {
      context.go(AppRoutes.profile);
      return;
    }
    if (ref.read(editProfileViewModelProvider).errors.isNotEmpty) {
      announceFieldErrors(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Solo un AsyncData cuenta: mientras carga puede guardar el perfil de la
    // cuenta anterior (RNF-02, ver MyProfileViewModel).
    final loaded = switch (ref.watch(myProfileProvider)) {
      AsyncData(:final value?) => value,
      _ => null,
    };
    if (loaded != null) {
      if (_original == null) _fill(loaded);
      _original = loaded;
    }
    if (_original == null) return const _LoadingProfile();

    final state = ref.watch(editProfileViewModelProvider);
    final enabled = !state.isSending;
    // Mientras se guarda no se puede volver: no se sabría qué cambió.
    final goBack = enabled ? () => context.go(AppRoutes.profile) : null;
    final errors = state.errors;

    return AuthFormScaffold(
      onBack: goBack,
      topBar: AuthTopBar(title: 'Editar perfil', onBack: goBack),
      title: 'Tus datos',
      footer: PrimaryButton(
        label: 'Guardar cambios',
        onPressed: _save,
        isLoading: state.isSending,
      ),
      children: [
        AppTextField(
          label: 'Nombre',
          controller: _firstName,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.givenName],
          errorText: errors[EditProfileField.firstName],
          enabled: enabled,
        ),
        const SizedBox(height: AppSpacing.betweenFields),
        AppTextField(
          label: 'Apellido paterno',
          controller: _paternalSurname,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.familyName],
          errorText: errors[EditProfileField.paternalSurname],
          enabled: enabled,
        ),
        const SizedBox(height: AppSpacing.betweenFields),
        AppTextField(
          label: 'Apellido materno · opcional',
          controller: _maternalSurname,
          textInputAction: TextInputAction.next,
          errorText: errors[EditProfileField.maternalSurname],
          enabled: enabled,
        ),
        const SizedBox(height: AppSpacing.betweenFields),
        AppTextField(
          label: 'Nombre de usuario',
          controller: _username,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.username],
          helperText: 'Puedes cambiarlo; debe ser único.',
          errorText: errors[EditProfileField.username],
          onSubmitted: (_) => _save(),
          enabled: enabled,
        ),
        const SizedBox(height: AppSpacing.betweenFields),
        // D83: el correo queda fijo por ahora; el mockup lo deja editar.
        AppTextField(
          label: 'Correo',
          controller: _email,
          helperText: 'El correo no se puede cambiar por ahora.',
          enabled: false,
        ),
        if (state.errorMessage case final message?) ...[
          const SizedBox(height: AppSpacing.beforeMessage),
          FormErrorText(message),
        ],
      ],
    );
  }
}

/// Mientras llega el perfil (o si falló): Perfil ya muestra el error y su
/// botón "Reintentar"; aquí solo se espera o se vuelve.
class _LoadingProfile extends ConsumerWidget {
  const _LoadingProfile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failed = ref.watch(myProfileProvider).hasError;
    void goBack() => context.go(AppRoutes.profile);
    return AuthFormScaffold(
      onBack: goBack,
      topBar: AuthTopBar(title: 'Editar perfil', onBack: goBack),
      title: 'Tus datos',
      footer: PrimaryButton(
        label: failed ? 'Volver a Perfil' : 'Guardar cambios',
        onPressed: failed ? goBack : null,
      ),
      children: [
        if (failed)
          const FormErrorText('No pudimos cargar tus datos.')
        else
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(semanticsLabel: 'Cargando'),
            ),
          ),
      ],
    );
  }
}

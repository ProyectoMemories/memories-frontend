import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/api_error.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/users_repository.dart';
import '../auth/auth_messages.dart';
import '../auth/auth_validators.dart';
import '../form_status.dart';
import 'my_profile_view_model.dart';
import 'profile_notice.dart';

enum EditProfileField { firstName, paternalSurname, maternalSurname, username }

enum EditProfileResult { failed, unchanged, saved }

/// Estado de "Editar perfil" (HU-02, D83).
typedef EditProfileState = FormStatus<EditProfileField>;

class EditProfileViewModel extends Notifier<EditProfileState>
    with SetIfMounted {
  @override
  EditProfileState build() => const EditProfileState();

  /// Guarda lo que cambió respecto de [original]. Primero el usuario, que es
  /// lo que más puede fallar (otra cuenta lo usa); después los nombres.
  Future<EditProfileResult> save({
    required Profile original,
    required String firstName,
    required String paternalSurname,
    required String maternalSurname,
    required String username,
  }) async {
    if (state.isSending) return EditProfileResult.failed;
    final cleanUsername = username.trim();
    final errors = _validate(
      firstName,
      paternalSurname,
      maternalSurname,
      cleanUsername,
    );
    if (errors.isNotEmpty) {
      state = EditProfileState(errors: errors);
      return EditProfileResult.failed;
    }
    final changes = _changesFrom(
      original,
      firstName,
      paternalSurname,
      maternalSurname,
    );
    final usernameChanged = cleanUsername != original.username;
    if (!usernameChanged && changes.isEmpty) {
      state = const EditProfileState();
      return EditProfileResult.unchanged;
    }
    state = const EditProfileState.sending();
    // Se leen antes del await: después el notifier podría ya no existir.
    final auth = ref.read(authRepositoryProvider);
    final users = ref.read(usersRepositoryProvider);
    final profile = ref.read(myProfileProvider.notifier);
    final notice = ref.read(profileNoticeProvider.notifier);

    if (usernameChanged) {
      final error = await callApi(
        () => auth.changeUsername(cleanUsername),
        'al cambiar el nombre de usuario',
      );
      if (error != null) {
        setIfMounted(_usernameErrorState(error));
        return EditProfileResult.failed;
      }
    }
    if (!changes.isEmpty) {
      final error = await callApi(
        () => users.updateMyProfile(changes),
        'al guardar el perfil',
      );
      if (error != null) {
        // El usuario ya se guardó: el perfil se recarga para que Perfil e
        // Inicio lo muestren y un nuevo intento mande solo los nombres.
        if (usernameChanged) profile.reload();
        setIfMounted(_namesErrorState(error, usernameSaved: usernameChanged));
        return EditProfileResult.failed;
      }
    }
    profile.reload();
    notice.show(profileUpdatedNotice);
    setIfMounted(const EditProfileState());
    return EditProfileResult.saved;
  }

  /// Mismos mensajes que el registro (HU-02).
  static Map<EditProfileField, String> _validate(
    String firstName,
    String paternalSurname,
    String maternalSurname,
    String username,
  ) => {
    EditProfileField.firstName: ?AuthValidators.name(
      firstName,
      emptyMessage: 'Escribe tu nombre.',
    ),
    EditProfileField.paternalSurname: ?AuthValidators.name(
      paternalSurname,
      emptyMessage: 'Escribe tu apellido paterno.',
    ),
    EditProfileField.maternalSurname: ?AuthValidators.name(maternalSurname),
    EditProfileField.username: ?AuthValidators.username(username),
  };

  static ProfileChanges _changesFrom(
    Profile original,
    String firstName,
    String paternalSurname,
    String maternalSurname,
  ) {
    final first = firstName.trim();
    final paternal = paternalSurname.trim();
    final maternalText = maternalSurname.trim();
    final maternal = maternalText.isEmpty ? null : maternalText;
    return ProfileChanges(
      firstName: first == original.firstName ? null : first,
      paternalSurname: paternal == original.paternalSurname ? null : paternal,
      maternalSurname: maternal == original.maternalSurname
          ? null
          : (value: maternal),
    );
  }

  static EditProfileState _usernameErrorState(ApiError error) =>
      switch (error.code) {
        ApiErrorCode.usernameTaken => const EditProfileState(
          errors: {
            EditProfileField.username: 'Ese nombre de usuario ya está en uso.',
          },
        ),
        // La app revisa lo mismo antes de enviar: llega solo si las reglas
        // cambiaron en la API.
        ApiErrorCode.validationError => const EditProfileState(
          errors: {EditProfileField.username: 'Revisa el nombre de usuario.'},
        ),
        _ => EditProfileState(errorMessage: AuthMessages.general(error)),
      };

  static const _nameFields = {
    'first_name': (EditProfileField.firstName, 'Revisa tu nombre.'),
    'paternal_surname': (
      EditProfileField.paternalSurname,
      'Revisa tu apellido paterno.',
    ),
    'maternal_surname': (
      EditProfileField.maternalSurname,
      'Revisa tu apellido materno.',
    ),
  };

  static EditProfileState _namesErrorState(
    ApiError error, {
    required bool usernameSaved,
  }) {
    final fieldErrors = error.code == ApiErrorCode.validationError
        ? {
            for (final field in error.fields)
              if (_nameFields[field] case (final key, final message))
                key: message,
          }
        : const <EditProfileField, String>{};
    final general = fieldErrors.isEmpty ? AuthMessages.general(error) : null;
    return EditProfileState(
      errors: fieldErrors,
      errorMessage: usernameSaved
          ? 'Tu nombre de usuario se guardó, pero tus nombres no. '
                '${general ?? 'Revisa los campos marcados.'}'
          : general,
    );
  }
}

final editProfileViewModelProvider =
    NotifierProvider.autoDispose<EditProfileViewModel, EditProfileState>(
      EditProfileViewModel.new,
    );

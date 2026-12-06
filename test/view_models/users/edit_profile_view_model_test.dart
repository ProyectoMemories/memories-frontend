import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/auth_repository.dart';
import 'package:memories/repositories/users_repository.dart';
import 'package:memories/view_models/auth/session_notifier.dart';
import 'package:memories/view_models/users/edit_profile_view_model.dart';
import 'package:memories/view_models/users/my_profile_view_model.dart';
import 'package:memories/view_models/users/profile_notice.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import '../auth/session_notifier_test.dart' show FakeAuthRepository;
import 'users_fakes.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeUsersRepository users;
  late ProviderContainer container;
  late List<String> calls;

  setUp(() {
    calls = [];
    auth = FakeAuthRepository()
      ..onChangeUsername = (username) async => calls.add('username');
    users = FakeUsersRepository(luis)
      ..onUpdateMyProfile = (changes) async {
        calls.add('names');
        return luis;
      };
    container = ProviderContainer.test(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        usersRepositoryProvider.overrideWithValue(users),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container.listen(editProfileViewModelProvider, (_, _) {});
    container.listen(myProfileProvider, (_, _) {});
  });

  EditProfileViewModel viewModel() =>
      container.read(editProfileViewModelProvider.notifier);

  EditProfileState state() => container.read(editProfileViewModelProvider);

  Future<EditProfileResult> save({
    String firstName = 'Luis',
    String paternalSurname = 'Ríos',
    String maternalSurname = 'Soto',
    String username = 'luis.rios',
  }) => viewModel().save(
    original: luis,
    firstName: firstName,
    paternalSurname: paternalSurname,
    maternalSurname: maternalSurname,
    username: username,
  );

  test('sin cambios no llama a la API ni deja aviso', () async {
    // Los espacios alrededor no cuentan como cambio.
    final result = await save(firstName: ' Luis ', username: ' luis.rios ');

    expect(result, EditProfileResult.unchanged);
    expect(calls, isEmpty);
    expect(container.read(profileNoticeProvider), isNull);
  });

  test('manda solo lo que cambió, sin espacios', () async {
    final result = await save(firstName: '  Luciano ');

    expect(result, EditProfileResult.saved);
    expect(calls, ['names']);
    final changes = users.updates.single;
    expect(changes.firstName, 'Luciano');
    expect(changes.paternalSurname, isNull);
    expect(changes.maternalSurname, isNull);
  });

  test('vaciar el apellido materno lo quita', () async {
    await save(maternalSurname: '  ');

    expect(users.updates.single.maternalSurname, (value: null));
  });

  test('si cambia todo: primero el usuario, después los nombres', () async {
    final result = await save(firstName: 'Lucho', username: 'lucho');

    expect(result, EditProfileResult.saved);
    expect(calls, ['username', 'names']);
    expect(auth.usernameChanges, ['lucho']);
  });

  test('solo el usuario: no llama a users', () async {
    await save(username: 'lucho');

    expect(calls, ['username']);
    expect(users.updates, isEmpty);
  });

  test('al guardar recarga el perfil y deja "Perfil actualizado"', () async {
    await container.read(myProfileProvider.future);
    final before = users.calls;

    await save(firstName: 'Lucho');
    await container.read(myProfileProvider.future);

    expect(users.calls, before + 1);
    expect(container.read(profileNoticeProvider), 'Perfil actualizado');
  });

  test('datos inválidos: mensajes del registro y no envía nada', () async {
    final result = await save(
      firstName: ' ',
      paternalSurname: '',
      username: 'a',
    );

    expect(result, EditProfileResult.failed);
    expect(calls, isEmpty);
    expect(state().errors, {
      EditProfileField.firstName: 'Escribe tu nombre.',
      EditProfileField.paternalSurname: 'Escribe tu apellido paterno.',
      EditProfileField.username: 'Debe tener entre 3 y 30 caracteres.',
    });
  });

  test(
    'usuario de otra cuenta: error en el campo y no guarda nombres',
    () async {
      auth.onChangeUsername = (_) async =>
          throw const ApiError(ApiErrorCode.usernameTaken);

      final result = await save(firstName: 'Lucho', username: 'ana.paz');

      expect(result, EditProfileResult.failed);
      expect(users.updates, isEmpty);
      expect(state().isSending, isFalse);
      expect(
        state().errors[EditProfileField.username],
        'Ese nombre de usuario ya está en uso.',
      );
      expect(container.read(profileNoticeProvider), isNull);
    },
  );

  test('falla a medias: recarga el perfil y dice qué faltó', () async {
    await container.read(myProfileProvider.future);
    final before = users.calls;
    users.onUpdateMyProfile = (_) async =>
        throw const ApiError(ApiErrorCode.network);

    final result = await save(firstName: 'Lucho', username: 'lucho');
    await container.read(myProfileProvider.future);

    expect(result, EditProfileResult.failed);
    expect(users.calls, before + 1);
    expect(
      state().errorMessage,
      startsWith('Tu nombre de usuario se guardó, pero tus nombres no.'),
    );
    expect(container.read(profileNoticeProvider), isNull);
  });

  test('422 de un nombre: error en su campo', () async {
    users.onUpdateMyProfile = (_) async => throw const ApiError(
      ApiErrorCode.validationError,
      fields: {'paternal_surname'},
    );

    await save(paternalSurname: 'Otro');

    expect(state().errors, {
      EditProfileField.paternalSurname: 'Revisa tu apellido paterno.',
    });
    expect(state().errorMessage, isNull);
  });

  test('demasiados intentos: mensaje general con la espera', () async {
    auth.onChangeUsername = (_) async => throw const ApiError(
      ApiErrorCode.tooManyRequests,
      retryAfter: Duration(seconds: 30),
    );

    await save(username: 'lucho');

    expect(state().errorMessage, 'Demasiados intentos. Prueba en 30 segundos.');
  });

  test('el aviso avisa otra vez aunque el anterior no se tomó', () async {
    final notices = <String?>[];
    container.listen(profileNoticeProvider, (_, next) => notices.add(next));

    await save(firstName: 'Lucho');
    await save(firstName: 'Luchito');

    expect(notices, ['Perfil actualizado', 'Perfil actualizado']);
  });

  test('al cambiar la sesión el aviso pendiente se borra', () async {
    await save(firstName: 'Lucho');
    expect(container.read(profileNoticeProvider), 'Perfil actualizado');

    (container.read(sessionProvider.notifier) as FakeSessionNotifier).emit(
      SessionStatus.signedOut,
    );

    expect(container.read(profileNoticeProvider), isNull);
  });

  test('un segundo toque mientras guarda no hace nada', () async {
    final first = save(firstName: 'Lucho');
    final second = await save(firstName: 'Lucho');

    expect(second, EditProfileResult.failed);
    expect(await first, EditProfileResult.saved);
    expect(calls, ['names']);
  });
}

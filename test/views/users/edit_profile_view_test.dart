import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/users_repository.dart';
import 'package:memories/view_models/auth/session_notifier.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/users/users_fakes.dart';
import '../signed_in_app.dart';
import '../signed_out_app.dart' show textFieldLabeled;

void main() {
  /// Perfil que guarda lo que se edita, para ver la recarga.
  late Profile current;

  FakeUsersRepository editableUsers() {
    current = ana;
    final users = FakeUsersRepository()..onMyProfile = () async => current;
    users.onUpdateMyProfile = (changes) async {
      current = Profile(
        firstName: changes.firstName ?? current.firstName,
        paternalSurname: changes.paternalSurname ?? current.paternalSurname,
        maternalSurname: changes.maternalSurname == null
            ? current.maternalSurname
            : changes.maternalSurname!.value,
        username: current.username,
        email: current.email,
      );
      return current;
    };
    return users;
  }

  Future<SignedInApp> openEditProfile(
    WidgetTester tester, {
    FakeUsersRepository? users,
  }) async {
    final app = await SignedInApp.pump(tester, users: users ?? editableUsers());
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar perfil'));
    await tester.pumpAndSettle();
    return app;
  }

  Future<void> save(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Guardar cambios'));
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
  }

  testWidgets('Editar perfil es la primera fila, sobre Cambiar contraseña', (
    tester,
  ) async {
    await SignedInApp.pump(tester);
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    final edit = tester.getTopLeft(find.text('Editar perfil'));
    final password = tester.getTopLeft(find.text('Cambiar contraseña'));
    expect(edit.dy, lessThan(password.dy));
    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
  });

  testWidgets('abre con mis datos y el correo sin poder editarlo', (
    tester,
  ) async {
    final app = await openEditProfile(tester);

    expect(app.location, AppRoutes.editProfile);
    TextField field(String label) =>
        tester.widget<TextField>(textFieldLabeled(label));
    expect(field('Nombre').controller!.text, 'Ana');
    expect(field('Apellido paterno').controller!.text, 'Paz');
    expect(field('Apellido materno · opcional').controller!.text, '');
    expect(field('Nombre de usuario').controller!.text, 'ana.paz');
    expect(find.text('Puedes cambiarlo; debe ser único.'), findsOneWidget);
    expect(field('Correo').controller!.text, 'ana@ejemplo.pe');
    // Solo lectura: se ve con el mismo borde que los demás, con un candado,
    // y no recibe el foco.
    expect(field('Correo').readOnly, isTrue);
    expect(field('Correo').canRequestFocus, isFalse);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(
      find.text('El correo no se puede cambiar por ahora.'),
      findsOneWidget,
    );
    // RN-71: la fecha de nacimiento no se cambia.
    expect(find.textContaining('NACIMIENTO'), findsNothing);
  });

  testWidgets('al guardar vuelve a Perfil con el aviso y los datos nuevos', (
    tester,
  ) async {
    final app = await openEditProfile(tester);

    await tester.enterText(textFieldLabeled('Nombre'), 'Anita');
    await save(tester);

    expect(app.location, AppRoutes.profile);
    expect(find.text('Perfil actualizado'), findsOneWidget);
    expect(find.text('Anita Paz'), findsOneWidget);
    expect(app.users.updates.single.firstName, 'Anita');

    // El saludo de Inicio también cambia.
    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Anita'), findsOneWidget);
  });

  testWidgets('sin cambios vuelve a Perfil sin llamar a la API', (
    tester,
  ) async {
    final app = await openEditProfile(tester);

    await save(tester);

    expect(app.location, AppRoutes.profile);
    expect(app.users.updates, isEmpty);
    expect(app.repository.usernameChanges, isEmpty);
    expect(find.text('Perfil actualizado'), findsNothing);
  });

  testWidgets('campos vacíos: los mensajes del registro', (tester) async {
    final app = await openEditProfile(tester);

    await tester.enterText(textFieldLabeled('Nombre'), '');
    await tester.enterText(textFieldLabeled('Apellido paterno'), ' ');
    await tester.enterText(textFieldLabeled('Nombre de usuario'), 'a..b');
    await save(tester);

    expect(app.location, AppRoutes.editProfile);
    expect(find.text('Escribe tu nombre.'), findsOneWidget);
    expect(find.text('Escribe tu apellido paterno.'), findsOneWidget);
    expect(find.text("No puede tener dos '.' seguidos."), findsOneWidget);
    expect(app.users.updates, isEmpty);
  });

  testWidgets('usuario en uso: error en el campo y sigue en la pantalla', (
    tester,
  ) async {
    final app = await SignedInApp.pump(tester, users: editableUsers());
    app.repository.onChangeUsername = (_) async =>
        throw const ApiError(ApiErrorCode.usernameTaken);
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar perfil'));
    await tester.pumpAndSettle();

    await tester.enterText(textFieldLabeled('Nombre de usuario'), 'luis.rios');
    await save(tester);

    expect(app.location, AppRoutes.editProfile);
    expect(find.text('Ese nombre de usuario ya está en uso.'), findsOneWidget);
  });

  testWidgets('mientras guarda no se puede volver ni guardar otra vez', (
    tester,
  ) async {
    final pending = Completer<Profile>();
    final users = editableUsers()..onUpdateMyProfile = (_) => pending.future;
    final app = await openEditProfile(tester, users: users);

    await tester.enterText(textFieldLabeled('Nombre'), 'Anita');
    await tester.ensureVisible(find.text('Guardar cambios'));
    await tester.tap(find.text('Guardar cambios'));
    await tester.pump();

    final back = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_left),
    );
    expect(back.onPressed, isNull);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(app.location, AppRoutes.editProfile);
    expect(tester.widget<TextField>(textFieldLabeled('Nombre')).enabled, false);

    pending.complete(ana);
    await tester.pumpAndSettle();
    expect(app.location, AppRoutes.profile);
    expect(users.updates, hasLength(1));
  });

  testWidgets('al entrar con otra cuenta se ven sus datos (RNF-02)', (
    tester,
  ) async {
    final app = await openEditProfile(tester);
    expect(
      tester.widget<TextField>(textFieldLabeled('Nombre')).controller!.text,
      'Ana',
    );

    app.container.read(routerProvider).go(AppRoutes.profile);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    current = luis;
    await app.container
        .read(sessionProvider.notifier)
        .logIn(identifier: 'luis', password: 'clave-de-prueba');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar perfil'));
    await tester.pumpAndSettle();

    TextField field(String label) =>
        tester.widget<TextField>(textFieldLabeled(label));
    expect(field('Nombre').controller!.text, 'Luis');
    expect(field('Nombre de usuario').controller!.text, 'luis.rios');
    expect(field('Correo').controller!.text, 'luis@ejemplo.pe');
  });
}

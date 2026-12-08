import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/admin_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/users_repository.dart';
import 'package:memories/views/app_router.dart';

import '../../view_models/users/admin_fakes.dart';
import '../../view_models/users/users_fakes.dart';
import '../signed_in_app.dart';
import '../signed_out_app.dart' show textFieldLabeled;

const _admin = Profile(
  firstName: 'Victor',
  paternalSurname: 'Vergara',
  maternalSurname: null,
  username: 'vic',
  email: 'vic@ejemplo.pe',
  isSuperuser: true,
);

void main() {
  Future<SignedInApp> openProfile(
    WidgetTester tester, {
    Profile profile = _admin,
    FakeAdminRepository? admin,
  }) async {
    final app = await SignedInApp.pump(
      tester,
      users: FakeUsersRepository(profile),
      admin: admin,
    );
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    return app;
  }

  Future<SignedInApp> openAdmin(
    WidgetTester tester, {
    FakeAdminRepository? admin,
  }) async {
    final app = await openProfile(tester, admin: admin);
    await tester.tap(find.text('Administración'));
    await tester.pumpAndSettle();
    return app;
  }

  Finder inSheet(String text) =>
      find.descendant(of: find.byType(BottomSheet), matching: find.text(text));

  /// Escribe el usuario para habilitar "Suspender cuenta" (U5c).
  Future<void> confirm(WidgetTester tester, String username) async {
    await tester.enterText(textFieldLabeled('Confirmar'), username);
    await tester.pump();
  }

  /// La fila de filtros se desliza de lado: primero se trae a la vista.
  Future<void> tapFilter(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, label));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, label));
    await tester.pumpAndSettle();
  }

  bool suspendEnabled(WidgetTester tester) => tester
      .widget<FilledButton>(
        find.ancestor(
          of: inSheet('Suspender cuenta'),
          matching: find.byType(FilledButton),
        ),
      )
      .enabled;

  group('Perfil', () {
    testWidgets('el superusuario ve Administración bajo Cambiar contraseña', (
      tester,
    ) async {
      await openProfile(tester);

      expect(find.text('Solo lo ve el superusuario'), findsOneWidget);
      expect(find.byIcon(Icons.shield_outlined), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Administración')).dy,
        greaterThan(tester.getTopLeft(find.text('Cambiar contraseña')).dy),
      );
      final style = tester.widget<Text>(find.text('Administración')).style;
      expect((style?.fontSize, style?.fontWeight), (15, FontWeight.w800));
    });

    testWidgets('quien no es superusuario no la ve', (tester) async {
      await openProfile(tester, profile: ana);

      expect(find.text('Administración'), findsNothing);
    });

    testWidgets('sin ser superusuario, /profile/admin no existe', (
      tester,
    ) async {
      final app = await openProfile(tester, profile: ana);

      app.container.read(routerProvider).go(AppRoutes.adminAccounts);
      await tester.pumpAndSettle();

      expect(find.text('No encontramos esta página.'), findsOneWidget);
      expect(app.admin.listCalls, isEmpty);
    });
  });

  group('lista', () {
    testWidgets('muestra cada cuenta con su estado y etiquetas', (
      tester,
    ) async {
      await openAdmin(
        tester,
        admin: FakeAdminRepository(
          accounts: [
            account('ana'),
            account('luis', state: AccountState.suspended),
            account('vic', isSuperuser: true),
            account('eva', state: AccountState.pendingDeletion),
          ],
        ),
      );

      expect(find.text('Administración'), findsOneWidget);
      expect(textFieldLabeled('Buscar por usuario o correo'), findsOneWidget);
      expect(find.text('Nombre ana'), findsOneWidget);
      expect(find.text('@ana · ana@correo.com'), findsOneWidget);
      expect(find.text('Activa'), findsNWidgets(2));
      expect(find.text('Suspendida'), findsOneWidget);
      expect(find.text('Superusuario'), findsOneWidget);
      expect(find.text('Se eliminará'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Nombre luis, @luis, luis@correo.com, Suspendida',
        ),
        findsOneWidget,
      );
    });

    testWidgets('busca cuando se deja de escribir', (tester) async {
      final app = await openAdmin(tester);

      await tester.enterText(
        textFieldLabeled('Buscar por usuario o correo'),
        'lu',
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(app.admin.listCalls, hasLength(1));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(app.admin.listCalls.last.search, 'lu');
      expect(find.text('Nombre luis'), findsOneWidget);
      expect(find.text('Nombre ana'), findsNothing);
    });

    testWidgets('sin resultados lo dice', (tester) async {
      await openAdmin(tester);

      await tester.enterText(
        textFieldLabeled('Buscar por usuario o correo'),
        'zz',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(
        find.text('No hay cuentas con ese usuario o correo.'),
        findsOneWidget,
      );
    });

    testWidgets('los filtros piden la lista desde el principio', (
      tester,
    ) async {
      final app = await openAdmin(
        tester,
        admin: FakeAdminRepository(
          accounts: [
            account('ana'),
            account('luis', state: AccountState.suspended),
            account('vic', isSuperuser: true),
          ],
        ),
      );
      expect(app.admin.filterCalls.last, (state: null, superuser: null));

      await tapFilter(tester, 'Suspendidas');
      expect(app.admin.filterCalls.last, (
        state: AccountState.suspended,
        superuser: null,
      ));
      expect(find.text('Nombre luis'), findsOneWidget);
      expect(find.text('Nombre ana'), findsNothing);

      await tapFilter(tester, 'Superusuarios');
      expect(app.admin.filterCalls.last, (state: null, superuser: true));
      expect(find.text('Nombre vic'), findsOneWidget);

      await tapFilter(tester, 'Todas');
      expect(find.text('Nombre ana'), findsOneWidget);
    });

    testWidgets('el filtro marcado se anuncia y se toca con comodidad', (
      tester,
    ) async {
      await openAdmin(tester);

      final semantics = tester.getSemantics(
        find.widgetWithText(ChoiceChip, 'Todas'),
      );
      expect(semantics, isSemantics(isSelected: true));
      expect(
        tester.getSize(find.widgetWithText(ChoiceChip, 'Todas')).height,
        greaterThanOrEqualTo(48),
      );
    });

    testWidgets('búsqueda y filtro sin cuentas lo dicen juntos', (
      tester,
    ) async {
      await openAdmin(tester);

      await tester.enterText(
        textFieldLabeled('Buscar por usuario o correo'),
        'an',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tapFilter(tester, 'Suspendidas');

      expect(
        find.text('No hay cuentas con ese usuario o correo en este filtro.'),
        findsOneWidget,
      );
    });

    testWidgets('un filtro sin cuentas lo dice', (tester) async {
      await openAdmin(tester);

      await tapFilter(tester, 'Desactivadas');

      expect(find.text('No hay cuentas en este filtro.'), findsOneWidget);
    });

    testWidgets('si falla, Reintentar vuelve a pedir', (tester) async {
      final admin = FakeAdminRepository()
        ..onList = (_, _) async => throw const ApiError(ApiErrorCode.network);
      await openAdmin(tester, admin: admin);
      expect(find.text('No pudimos cargar las cuentas.'), findsOneWidget);

      admin.onList = null;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('Nombre ana'), findsOneWidget);
    });

    testWidgets('si la API responde 404 (perdió el rol), no encontrado', (
      tester,
    ) async {
      final admin = FakeAdminRepository()
        ..onList = (_, _) async => throw const ApiError(ApiErrorCode.notFound);
      await openAdmin(tester, admin: admin);

      expect(find.text('No encontramos esta página.'), findsOneWidget);
      expect(find.text('Reintentar'), findsNothing);
    });

    testWidgets('el lector de pantalla puede abrir la hoja de una cuenta', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await openAdmin(tester);

      final card = find.bySemanticsLabel(
        'Nombre ana, @ana, ana@correo.com, Activa',
      );
      expect(
        tester.getSemantics(card),
        isSemantics(isButton: true, hasTapAction: true),
      );
      tester.semantics.tap(
        find.semantics.byLabel('Nombre ana, @ana, ana@correo.com, Activa'),
      );
      await tester.pumpAndSettle();
      expect(find.text('¿Suspender a @ana?'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('Cargar más agrega la página siguiente', (tester) async {
      final admin = FakeAdminRepository()
        ..onList = (_, cursor) async => cursor == null
            ? AccountPage(items: [account('ana')], nextCursor: 'c1')
            : AccountPage(items: [account('luis')], nextCursor: null);
      await openAdmin(tester, admin: admin);

      await tester.tap(find.text('Cargar más'));
      await tester.pumpAndSettle();

      expect(find.text('Nombre ana'), findsOneWidget);
      expect(find.text('Nombre luis'), findsOneWidget);
      expect(find.text('Cargar más'), findsNothing);
    });

    testWidgets('Atrás vuelve a Perfil', (tester) async {
      final app = await openAdmin(tester);

      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();

      expect(app.location, AppRoutes.profile);
    });
  });

  group('hoja de la cuenta', () {
    testWidgets('suspender: explica, suspende, avisa y recarga', (
      tester,
    ) async {
      final app = await openAdmin(tester);

      await tester.tap(find.text('Nombre ana'));
      await tester.pumpAndSettle();
      expect(find.text('¿Suspender a @ana?'), findsOneWidget);
      expect(find.text('Le avisamos por correo.'), findsOneWidget);
      expect(inSheet('Cancelar'), findsOneWidget);

      await confirm(tester, 'ana');
      await tester.tap(inSheet('Suspender cuenta'));
      await tester.pumpAndSettle();

      expect(app.admin.actions, ['suspend id-ana']);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Cuenta suspendida'), findsOneWidget);
      expect(app.admin.listCalls, hasLength(2));
    });

    testWidgets('Suspender se habilita solo al escribir el usuario', (
      tester,
    ) async {
      final app = await openAdmin(tester);
      await tester.tap(find.text('Nombre ana'));
      await tester.pumpAndSettle();
      final field = textFieldLabeled('Confirmar');
      // El usuario se lee tal cual, no en mayúsculas como la etiqueta.
      expect(find.text('Escribe @ana para confirmar'), findsOneWidget);

      expect(suspendEnabled(tester), isFalse);
      await tester.enterText(field, 'an');
      await tester.pump();
      expect(suspendEnabled(tester), isFalse);
      await tester.enterText(field, ' @ANA ');
      await tester.pump();
      expect(suspendEnabled(tester), isTrue);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(app.admin.actions, ['suspend id-ana']);
    });

    testWidgets('sin verificar: se suspende sin correo', (tester) async {
      await openAdmin(
        tester,
        admin: FakeAdminRepository(
          accounts: [account('eva', state: AccountState.unverified)],
        ),
      );

      await tester.tap(find.text('Nombre eva'));
      await tester.pumpAndSettle();

      expect(
        find.text('No le enviamos correo: el suyo no está verificado.'),
        findsOneWidget,
      );
      expect(find.text('Le avisamos por correo.'), findsNothing);
    });

    testWidgets('levantar la suspensión no pide escribir el usuario', (
      tester,
    ) async {
      await openAdmin(
        tester,
        admin: FakeAdminRepository(
          accounts: [account('luis', state: AccountState.suspended)],
        ),
      );

      await tester.tap(find.text('Nombre luis'));
      await tester.pumpAndSettle();

      expect(find.textContaining('para confirmar'), findsNothing);
    });

    testWidgets('suspendida: levantar la suspensión', (tester) async {
      final app = await openAdmin(
        tester,
        admin: FakeAdminRepository(
          accounts: [account('luis', state: AccountState.suspended)],
        ),
      );

      await tester.tap(find.text('Nombre luis'));
      await tester.pumpAndSettle();
      expect(find.text('No le enviamos correo.'), findsOneWidget);
      await tester.tap(inSheet('Levantar suspensión'));
      await tester.pumpAndSettle();

      expect(app.admin.actions, ['lift id-luis']);
      expect(find.text('Suspensión levantada'), findsOneWidget);
    });

    for (final (who, title, reason) in [
      (
        account('vic', isSuperuser: true),
        '@vic es superusuario',
        'No se puede suspender a un superusuario.',
      ),
      (
        account('eva', state: AccountState.pendingDeletion),
        'La cuenta de @eva se eliminará',
        'Se eliminará sola: no se puede suspender.',
      ),
    ]) {
      testWidgets('${who.username}: solo explica y tiene Cerrar', (
        tester,
      ) async {
        await openAdmin(tester, admin: FakeAdminRepository(accounts: [who]));

        await tester.tap(find.text(who.displayName));
        await tester.pumpAndSettle();

        expect(find.text(title), findsOneWidget);
        expect(find.text(reason), findsOneWidget);
        expect(inSheet('Suspender cuenta'), findsNothing);
        await tester.tap(inSheet('Cerrar'));
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing);
      });
    }

    testWidgets('un error se queda en la hoja', (tester) async {
      final admin = FakeAdminRepository()
        ..actionError = const ApiError(ApiErrorCode.cannotSuspendSuperuser);
      await openAdmin(tester, admin: admin);

      await tester.tap(find.text('Nombre ana'));
      await tester.pumpAndSettle();
      await confirm(tester, 'ana');
      await tester.tap(inSheet('Suspender cuenta'));
      await tester.pumpAndSettle();

      expect(
        find.text('No se puede suspender a un superusuario.'),
        findsOneWidget,
      );
      expect(find.byType(BottomSheet), findsOneWidget);
    });

    testWidgets('mientras guarda, atrás y Cancelar no cierran', (tester) async {
      final admin = FakeAdminRepository()..actionGate = Completer<void>();
      await openAdmin(tester, admin: admin);
      await tester.tap(find.text('Nombre ana'));
      await tester.pumpAndSettle();
      await confirm(tester, 'ana');

      await tester.tap(inSheet('Suspender cuenta'));
      await tester.pump();
      await tester.tap(inSheet('Cancelar'), warnIfMissed: false);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(BottomSheet), findsOneWidget);

      admin.actionGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(admin.actions, hasLength(1));
    });
  });
}

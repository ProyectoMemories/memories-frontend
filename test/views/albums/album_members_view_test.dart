import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/album.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/view_models/auth/auth_messages.dart';
import 'package:memories/views/albums/album_card.dart';
import 'package:memories/views/albums/leave_album_sheet.dart';
import 'package:memories/views/app_router.dart';
import 'package:memories/views/widgets/app_buttons.dart';
import 'package:memories/views/widgets/app_segmented.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/albums/invitations_fakes.dart';
import '../../view_models/albums/members_fakes.dart';
import '../signed_in_app.dart';
import 'album_test_helpers.dart';

void main() {
  final viaje = fakeAlbum('Viaje', id: 'a1');
  // La sesión de SignedInApp es Ana Paz (@ana.paz).
  final me = fakeMember(
    'Ana',
    role: AlbumRole.owner,
    username: 'ana.paz',
    paternalSurname: 'Paz',
  );
  final luis = fakeMember('Luis');

  /// "Miembros" del álbum a1 (mío salvo que [album] diga otra cosa), con las
  /// pendientes de [invitations] y las personas de [members].
  Future<SignedInApp> openMembers(
    WidgetTester tester, {
    Album? album,
    FakeInvitationsRepository? invitations,
    FakeMembersRepository? members,
  }) async {
    final shown = album ?? viaje;
    final albums = FakeAlbumsRepository()
      ..onList = ((_) async => AlbumPage(items: [shown], nextCursor: null))
      ..onAlbum = (_) async => shown;
    final app = await SignedInApp.pump(
      tester,
      albums: albums,
      invitations: invitations,
      members:
          members ??
          (FakeMembersRepository()..onMembers = (_) async => [me, luis]),
    );
    await tester.tap(find.byType(AlbumCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Miembros del álbum'));
    await tester.pumpAndSettle();
    return app;
  }

  testWidgets('"⋯" → "Miembros" también lleva a Miembros', (tester) async {
    final albums = FakeAlbumsRepository()
      ..onList = ((_) async => AlbumPage(items: [viaje], nextCursor: null))
      ..onAlbum = (_) async => viaje;
    final app = await SignedInApp.pump(tester, albums: albums);
    await tester.tap(find.byType(AlbumCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Más opciones del álbum'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Miembros'));
    await tester.pumpAndSettle();

    expect(app.location, AppRoutes.albumMembers('a1'));
  });

  testWidgets('Opciones lleva a Miembros: mi fila y las pendientes', (
    tester,
  ) async {
    final app = await openMembers(tester);

    expect(app.location, AppRoutes.albumMembers('a1'));
    expect(find.text('Ana Paz (tú)'), findsOneWidget);
    expect(find.text('Dueño'), findsOneWidget);
    expect(find.text('INVITACIONES PENDIENTES'), findsOneWidget);
    expect(find.text('ana@correo.com · Editor'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Anular la invitación a ana@correo.com'),
      findsOneWidget,
    );
    expect(find.text('Invitar al álbum'), findsOneWidget);
  });

  testWidgets('"Anular" también funciona con el lector de pantalla', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = await openMembers(tester);

    final anular = find.semantics.byLabel(
      'Anular la invitación a ana@correo.com',
    );
    expect(
      anular.evaluate().single.getSemanticsData().hasAction(
        SemanticsAction.tap,
      ),
      isTrue,
    );
    tester.semantics.tap(anular);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anular invitación'));
    await tester.pumpAndSettle();

    expect(app.invitations.revoked, ['inv-ana@correo.com']);
    handle.dispose();
  });

  testWidgets('sin pendientes no aparece la sección', (tester) async {
    await openMembers(
      tester,
      invitations: FakeInvitationsRepository()..onPending = (_) async => [],
    );

    expect(find.text('INVITACIONES PENDIENTES'), findsNothing);
  });

  testWidgets('"Anular" pide confirmar y "Cancelar" no anula', (tester) async {
    final app = await openMembers(tester);

    await tester.tap(find.text('Anular'));
    await tester.pumpAndSettle();

    expect(
      find.text('¿Anular la invitación a ana@correo.com?'),
      findsOneWidget,
    );
    expect(app.invitations.revoked, isEmpty);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(app.invitations.revoked, isEmpty);
    expect(find.text('ana@correo.com · Editor'), findsOneWidget);
  });

  testWidgets('si anular falla, la hoja sigue abierta con el error', (
    tester,
  ) async {
    await openMembers(
      tester,
      invitations: FakeInvitationsRepository()
        ..onRevoke = (_, _) async => throw const ApiError(ApiErrorCode.network),
    );

    await tester.tap(find.text('Anular'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anular invitación'));
    await tester.pumpAndSettle();

    expect(
      find.text('¿Anular la invitación a ana@correo.com?'),
      findsOneWidget,
    );
    expect(find.text(AuthMessages.network), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('ana@correo.com · Editor'), findsOneWidget);
  });

  testWidgets('si el álbum ya no es mío, anular cierra la hoja', (
    tester,
  ) async {
    await openMembers(
      tester,
      invitations: FakeInvitationsRepository()
        ..onRevoke = (_, _) async =>
            throw const ApiError(ApiErrorCode.notFound),
    );

    await tester.tap(find.text('Anular'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anular invitación'));
    await tester.pumpAndSettle();

    expect(find.text('¿Anular la invitación a ana@correo.com?'), findsNothing);
    expect(find.text('Este álbum ya no está disponible.'), findsOneWidget);
  });

  testWidgets('anular la quita y avisa', (tester) async {
    final app = await openMembers(tester);

    await tester.tap(find.text('Anular'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anular invitación'));
    await tester.pumpAndSettle();

    expect(app.invitations.revoked, ['inv-ana@correo.com']);
    expect(find.text('ana@correo.com · Editor'), findsNothing);
    expect(find.text('Invitación anulada'), findsOneWidget);
  });

  testWidgets('un álbum que ya no es mío: "ya no está disponible"', (
    tester,
  ) async {
    await openMembers(
      tester,
      invitations: FakeInvitationsRepository()
        ..onPending = (_) async => throw const ApiError(ApiErrorCode.notFound),
    );

    expect(find.text('Este álbum ya no está disponible.'), findsOneWidget);
    expect(find.text('Volver a Inicio'), findsOneWidget);
  });

  group('Invitar al álbum', () {
    Future<SignedInApp> openInvite(
      WidgetTester tester, {
      FakeInvitationsRepository? invitations,
    }) async {
      final app = await openMembers(tester, invitations: invitations);
      await tester.tap(find.text('Invitar al álbum'));
      await tester.pumpAndSettle();
      return app;
    }

    testWidgets('envía como lector, vuelve a Miembros y avisa', (tester) async {
      final app = await openInvite(tester);

      expect(app.location, AppRoutes.inviteToAlbum('a1'));
      expect(find.text('Sube y genera'), findsOneWidget);
      await tester.enterText(
        fieldLabeled('Correo de la persona'),
        'luis@correo.com',
      );
      await tester.tap(
        find.descendant(
          of: find.byType(AppSegmented<AlbumRole>),
          matching: find.text('Lector'),
        ),
      );
      await tapVisible(tester, find.text('Enviar invitación'));

      expect(app.invitations.invited, [
        ('a1', 'luis@correo.com', AlbumRole.viewer),
      ]);
      expect(app.location, AppRoutes.albumMembers('a1'));
      expect(find.text('luis@correo.com · Lector'), findsOneWidget);
      expect(find.text('Invitación enviada · vence en 24 h'), findsOneWidget);
    });

    testWidgets('el álbum lleno: el error queda en el campo', (tester) async {
      final app = await openInvite(
        tester,
        invitations: FakeInvitationsRepository()
          ..onInvite = (_, _, _) async =>
              throw const ApiError(ApiErrorCode.albumFull),
      );

      await tester.enterText(
        fieldLabeled('Correo de la persona'),
        'luis@correo.com',
      );
      await tapVisible(tester, find.text('Enviar invitación'));

      expect(app.location, AppRoutes.inviteToAlbum('a1'));
      expect(
        find.text('Un álbum puede tener hasta 10 personas.'),
        findsOneWidget,
      );
    });

    testWidgets('correo mal escrito no llama a la API', (tester) async {
      final app = await openInvite(tester);

      await tester.enterText(fieldLabeled('Correo de la persona'), 'luis@');
      await tapVisible(tester, find.text('Enviar invitación'));

      expect(app.invitations.invited, isEmpty);
      expect(find.text('Escribe un correo válido.'), findsOneWidget);
    });
  });

  group('Personas (A3b)', () {
    testWidgets('el dueño ve cuántas hay de 10 y solo los demás llevan "›"', (
      tester,
    ) async {
      await openMembers(tester);

      expect(find.text('PERSONAS · 3 DE 10'), findsOneWidget);
      expect(find.text('Luis Ríos'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('"Hacer lector" cambia el rol sin confirmar y avisa', (
      tester,
    ) async {
      final app = await openMembers(tester);

      await tester.tap(find.text('Luis Ríos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hacer lector'));
      await tester.pumpAndSettle();

      expect(app.members.changed, [('u-Luis', AlbumRole.viewer)]);
      expect(find.text('Luis Ríos ahora es Lector.'), findsOneWidget);
    });

    testWidgets('"Sacar del álbum" pide confirmar, lo saca y avisa', (
      tester,
    ) async {
      final app = await openMembers(tester);

      await tester.tap(find.text('Luis Ríos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sacar del álbum'));
      await tester.pumpAndSettle();
      expect(find.text('¿Sacar a Luis Ríos del álbum?'), findsOneWidget);
      expect(app.members.removed, isEmpty);

      await tapVisible(
        tester,
        find.widgetWithText(PrimaryButton, 'Sacar del álbum'),
      );

      expect(app.members.removed, ['u-Luis']);
      expect(find.text('Luis Ríos'), findsNothing);
      expect(find.text('Sacaste a Luis Ríos del álbum.'), findsOneWidget);
    });

    testWidgets('con 10 personas "Invitar" se apaga y lo explica', (
      tester,
    ) async {
      await openMembers(
        tester,
        members: FakeMembersRepository()
          ..onMembers = (_) async => [
            me,
            for (var i = 0; i < 8; i++) fakeMember('P$i'),
          ],
      );

      expect(find.text('PERSONAS · 10 DE 10'), findsOneWidget);
      expect(
        find.textContaining('El álbum ya tiene 10 personas.'),
        findsOneWidget,
      );
      final invite = tester.widget<PrimaryButton>(
        find.widgetWithText(PrimaryButton, 'Invitar al álbum'),
      );
      expect(invite.onPressed, isNull);
    });

    group('un lector', () {
      final shared = fakeAlbum(
        'Viaje',
        id: 'a1',
        role: AlbumRole.viewer,
        owner: const AlbumOwner(
          firstName: 'Victor',
          paternalSurname: 'Ríos',
          username: 'victor',
        ),
      );
      FakeMembersRepository viewerMembers() => FakeMembersRepository()
        ..onMembers = (_) async => [
          fakeOwner,
          fakeMember(
            'Ana',
            role: AlbumRole.viewer,
            username: 'ana.paz',
            paternalSurname: 'Paz',
          ),
        ];

      testWidgets('ve la lista sin pendientes, sin "›" y con "Salir"', (
        tester,
      ) async {
        await openMembers(tester, album: shared, members: viewerMembers());

        expect(find.text('PERSONAS'), findsOneWidget);
        expect(find.text('Salir del álbum'), findsOneWidget);
        expect(find.text('Ana Paz (tú)'), findsOneWidget);
        expect(find.text('INVITACIONES PENDIENTES'), findsNothing);
        expect(find.byIcon(Icons.chevron_right), findsNothing);
        expect(find.text('Invitar al álbum'), findsNothing);

        await tester.tap(find.text('Victor Ríos'));
        await tester.pumpAndSettle();
        expect(find.text('Hacer lector'), findsNothing);
      });

      testWidgets('"Salir del álbum" pide confirmar y vuelve a Inicio', (
        tester,
      ) async {
        final app = await openMembers(
          tester,
          album: shared,
          members: viewerMembers(),
        );

        await tapVisible(tester, find.text('Salir del álbum'));
        expect(find.text('¿Salir de “Viaje”?'), findsOneWidget);
        expect(app.members.left, isEmpty);

        await tapVisible(
          tester,
          find.descendant(
            of: find.byType(LeaveAlbumSheet),
            matching: find.widgetWithText(PrimaryButton, 'Salir del álbum'),
          ),
        );

        expect(app.members.left, ['a1']);
        expect(app.location, AppRoutes.home);
        expect(find.text('Saliste de Viaje.'), findsOneWidget);
      });
    });
  });
}

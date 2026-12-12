import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/album.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/views/albums/album_card.dart';
import 'package:memories/views/app_router.dart';
import 'package:memories/views/widgets/app_segmented.dart';

import '../../view_models/albums/albums_fakes.dart';
import '../../view_models/albums/invitations_fakes.dart';
import '../signed_in_app.dart';
import 'album_test_helpers.dart';

void main() {
  final viaje = fakeAlbum('Viaje', id: 'a1');

  /// "Miembros" del álbum a1, con las pendientes de [invitations].
  Future<SignedInApp> openMembers(
    WidgetTester tester, {
    FakeInvitationsRepository? invitations,
  }) async {
    final albums = FakeAlbumsRepository()
      ..onList = ((_) async => AlbumPage(items: [viaje], nextCursor: null))
      ..onAlbum = (_) async => viaje;
    final app = await SignedInApp.pump(
      tester,
      albums: albums,
      invitations: invitations,
    );
    await tester.tap(find.byType(AlbumCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Más opciones del álbum'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Miembros'));
    await tester.pumpAndSettle();
    return app;
  }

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

  testWidgets('anular la quita y avisa', (tester) async {
    final app = await openMembers(tester);

    await tester.tap(find.text('Anular'));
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
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/admin_repository.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/auth_repository.dart';
import 'package:memories/repositories/descriptions_repository.dart';
import 'package:memories/repositories/invitations_repository.dart';
import 'package:memories/repositories/legal_repository.dart';
import 'package:memories/repositories/members_repository.dart';
import 'package:memories/repositories/memories_repository.dart';
import 'package:memories/repositories/photo_picker.dart';
import 'package:memories/repositories/photo_saver.dart';
import 'package:memories/repositories/photos_repository.dart';
import 'package:memories/repositories/places_repository.dart';
import 'package:memories/repositories/session/token_store.dart';
import 'package:memories/repositories/users_repository.dart';
import 'package:memories/views/app_router.dart';
import 'package:memories/views/theme/app_theme.dart';

import '../repositories/fake_http_adapter.dart';
import '../view_models/albums/albums_fakes.dart' show FakeAlbumsRepository;
import '../view_models/albums/invitations_fakes.dart'
    show FakeInvitationsRepository;
import '../view_models/albums/members_fakes.dart' show FakeMembersRepository;
import '../view_models/albums/photos_fakes.dart'
    show FakePhotoPicker, FakePhotoSaver, FakePhotosRepository;
import '../view_models/albums/places_fakes.dart' show FakePlacesRepository;
import '../view_models/albums/texts_fakes.dart' show FakeDescriptionsRepository;
import '../view_models/auth/session_notifier_test.dart' show FakeAuthRepository;
import '../view_models/legal/legal_fakes.dart' show FakeLegalRepository;
import '../view_models/memories/memories_fakes.dart'
    show FakeMemoriesRepository;
import '../view_models/users/admin_fakes.dart' show FakeAdminRepository;
import '../view_models/users/users_fakes.dart' show FakeUsersRepository;
import 'albums/map_fakes.dart' show fakeMapTiles;

/// La app completa con una sesión ya guardada, un repositorio de auth falso
/// que cuenta los logout, uno de users que responde con [users] (por
/// defecto, el perfil de Ana) y uno de álbumes ([albums]).
class SignedInApp {
  SignedInApp._(
    this.container,
    this.repository,
    this.users,
    this.admin,
    this.albums,
    this.invitations,
    this.members,
    this.photos,
    this.picker,
    this.places,
    this.saver,
    this.texts,
    this.memories,
  );

  final ProviderContainer container;
  final FakeAuthRepository repository;
  final FakeUsersRepository users;
  final FakeAdminRepository admin;
  final FakeAlbumsRepository albums;
  final FakeInvitationsRepository invitations;
  final FakeMembersRepository members;
  final FakePhotosRepository photos;
  final FakePhotoPicker picker;
  final FakePlacesRepository places;
  final FakePhotoSaver saver;
  final FakeDescriptionsRepository texts;
  final FakeMemoriesRepository memories;
  int logouts = 0;

  static Future<SignedInApp> pump(
    WidgetTester tester, {
    FakeUsersRepository? users,
    FakeAdminRepository? admin,
    FakeAlbumsRepository? albums,
    FakeInvitationsRepository? invitations,
    FakeMembersRepository? members,
    FakePhotosRepository? photos,
    FakePhotoPicker? picker,
    FakePlacesRepository? places,
    FakePhotoSaver? saver,
    FakeDescriptionsRepository? texts,
    FakeMemoriesRepository? memories,
    bool settle = true,
    String? startAt,
  }) async {
    final repository = FakeAuthRepository();
    final usersRepository = users ?? FakeUsersRepository();
    final adminRepository = admin ?? FakeAdminRepository();
    final albumsRepository = albums ?? FakeAlbumsRepository();
    final invitationsRepository = invitations ?? FakeInvitationsRepository();
    final membersRepository = members ?? FakeMembersRepository();
    final photosRepository = photos ?? FakePhotosRepository();
    final photoPicker = picker ?? FakePhotoPicker();
    final placesRepository = places ?? FakePlacesRepository();
    final photoSaver = saver ?? FakePhotoSaver();
    // Sin textos sueltos salvo que el test los pida: así los álbumes de las
    // demás pruebas se ven como antes de A5.
    final textsRepository =
        texts ??
        (FakeDescriptionsRepository()
          ..onList = (_) async =>
              const DescriptionPage(items: [], nextCursor: null));
    final memoriesRepository = memories ?? FakeMemoriesRepository();
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        usersRepositoryProvider.overrideWithValue(usersRepository),
        adminRepositoryProvider.overrideWithValue(adminRepository),
        albumsRepositoryProvider.overrideWithValue(albumsRepository),
        invitationsRepositoryProvider.overrideWithValue(invitationsRepository),
        membersRepositoryProvider.overrideWithValue(membersRepository),
        photosRepositoryProvider.overrideWithValue(photosRepository),
        photoPickerProvider.overrideWithValue(photoPicker),
        placesRepositoryProvider.overrideWithValue(placesRepository),
        photoSaverProvider.overrideWithValue(photoSaver),
        descriptionsRepositoryProvider.overrideWithValue(textsRepository),
        memoriesRepositoryProvider.overrideWithValue(memoriesRepository),
        fakeMapTiles,
        legalRepositoryProvider.overrideWithValue(FakeLegalRepository()),
        tokenStoreProvider.overrideWithValue(
          InMemoryTokenStore(const SessionTokens(accessToken: 'acceso')),
        ),
      ],
    );
    addTearDown(container.dispose);
    final app = SignedInApp._(
      container,
      repository,
      usersRepository,
      adminRepository,
      albumsRepository,
      invitationsRepository,
      membersRepository,
      photosRepository,
      photoPicker,
      placesRepository,
      photoSaver,
      textsRepository,
      memoriesRepository,
    );
    repository.onLogout = () async => app.logouts++;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(
            theme: buildAppTheme(),
            routerConfig: ref.watch(routerProvider),
          ),
        ),
      ),
    );
    if (startAt != null) {
      await tester.pumpAndSettle();
      container.read(routerProvider).go(startAt);
    }
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      // Con un indicador girando no se asienta nunca: unos cuadros alcanzan
      // para llegar a Inicio.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }
    return app;
  }

  String get location => container
      .read(routerProvider)
      .routerDelegate
      .currentConfiguration
      .last
      .matchedLocation;
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/view_models/albums/album_form_view_model.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/my_albums_view_model.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';

const travel = AlbumInput(
  name: '  Viaje de promoción ',
  baseCategory: AlbumBaseCategory.travel,
);

void main() {
  late FakeAlbumsRepository repository;
  late ProviderContainer container;

  AlbumFormViewModel viewModel() =>
      container.read(albumFormViewModelProvider.notifier);

  AlbumFormState state() => container.read(albumFormViewModelProvider);

  setUp(() {
    repository = FakeAlbumsRepository();
    container = ProviderContainer.test(
      overrides: [
        albumsRepositoryProvider.overrideWithValue(repository),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container
      ..listen(albumFormViewModelProvider, (_, _) {})
      ..listen(myAlbumsProvider, (_, _) {});
  });

  group('validateAlbum', () {
    test('formulario vacío: nombre y categoría', () {
      expect(validateAlbum(const AlbumInput()), {
        AlbumField.name: 'Escribe el nombre del álbum.',
        AlbumField.category: 'Elige una categoría.',
      });
    });

    test('personalizada vacía', () {
      expect(
        validateAlbum(
          const AlbumInput(
            name: 'A',
            isCustomCategory: true,
            customCategory: ' ',
          ),
        ),
        {AlbumField.customCategory: 'Escribe el nombre de la categoría.'},
      );
    });

    test('fechas que faltan o al revés', () {
      expect(validateAlbum(travel.copyWith(dateMode: AlbumDateMode.day)), {
        AlbumField.dateStart: 'Elige el día.',
      });
      expect(validateAlbum(travel.copyWith(dateMode: AlbumDateMode.range)), {
        AlbumField.dateStart: 'Elige desde cuándo.',
        AlbumField.dateEnd: 'Elige hasta cuándo.',
      });
      expect(
        validateAlbum(
          travel.copyWith(
            dateMode: AlbumDateMode.range,
            dateStart: DateTime(2026, 3, 16),
            dateEnd: DateTime(2026, 3, 12),
          ),
        ),
        {AlbumField.dateEnd: 'No puede ser antes de la fecha de inicio.'},
      );
    });

    test('"Sin fecha" ignora las fechas elegidas antes', () {
      final input = travel.copyWith(dateStart: DateTime(2026, 3, 12));
      expect(validateAlbum(input), isEmpty);
      expect(input.dates, isNull);
    });
  });

  group('create', () {
    test('manda el borrador limpio, avisa y recarga Inicio', () async {
      await container.read(myAlbumsProvider.future);

      final album = await viewModel().create(
        travel.copyWith(
          dateMode: AlbumDateMode.range,
          dateStart: DateTime(2026, 3, 12),
          dateEnd: DateTime(2026, 3, 16),
          description: '  ',
        ),
      );

      expect(album?.id, 'nuevo');
      final draft = repository.creates.single;
      expect(draft.name, 'Viaje de promoción');
      expect(
        draft.category,
        const AlbumCategory.base(AlbumBaseCategory.travel),
      );
      expect(draft.description, isNull);
      expect(
        draft.dates,
        AlbumDates(DateTime(2026, 3, 12), DateTime(2026, 3, 16)),
      );
      expect(
        container
            .read(albumNoticeProvider.notifier)
            .take(AlbumNoticePlace.album),
        albumCreatedNotice,
      );
      await container.read(myAlbumsProvider.future);
      expect(repository.listCalls, [null, null]);
    });

    test('con errores no envía nada', () async {
      expect(await viewModel().create(const AlbumInput()), isNull);
      expect(state().errors, hasLength(2));
      expect(repository.creates, isEmpty);
    });

    test('409: el error va en el nombre', () async {
      repository.onCreate = (_) async =>
          throw const ApiError(ApiErrorCode.albumNameTaken);

      expect(await viewModel().create(travel), isNull);
      expect(state().errors, {
        AlbumField.name: 'Ya tienes un álbum con ese nombre.',
      });
    });

    test('mientras envía, un segundo toque no hace nada', () async {
      final slow = Completer<Album>();
      repository.onCreate = (_) => slow.future;

      final first = viewModel().create(travel);
      expect(state().isSending, isTrue);
      expect(await viewModel().create(travel), isNull);
      slow.complete(fakeAlbum('Viaje de promoción'));
      await first;

      expect(repository.creates, hasLength(1));
    });
  });

  group('save', () {
    final original = fakeAlbum(
      'Viaje',
      id: 'a1',
      description: 'Cusco',
      dates: AlbumDates(DateTime(2026, 3, 12), DateTime(2026, 3, 16)),
    );

    test('sin cambios no llama a la API', () async {
      final result = await viewModel().save(
        original,
        AlbumInput.fromAlbum(original),
      );

      expect(result, EditAlbumResult.unchanged);
      expect(repository.updates, isEmpty);
    });

    test('con espacios en el original, sin cambios no llama', () async {
      final spaced = fakeAlbum(' Viaje ', id: 'a1', description: ' Cusco ');

      final result = await viewModel().save(
        spaced,
        AlbumInput.fromAlbum(spaced),
      );

      expect(result, EditAlbumResult.unchanged);
      expect(repository.updates, isEmpty);
    });

    test('manda solo lo que cambió y avisa', () async {
      final input = AlbumInput.fromAlbum(original).copyWith(
        isCustomCategory: true,
        customCategory: 'Promo',
        dateMode: AlbumDateMode.none,
        description: '',
      );

      expect(await viewModel().save(original, input), EditAlbumResult.saved);

      final (id, changes) = repository.updates.single;
      expect(id, 'a1');
      expect(changes.name, isNull);
      expect(changes.category, const AlbumCategory.custom('Promo'));
      expect(changes.description, (value: null));
      expect(changes.dates, (value: null));
      expect(
        container
            .read(albumNoticeProvider.notifier)
            .take(AlbumNoticePlace.album),
        albumUpdatedNotice,
      );
    });

    test('pasar de rango a un día manda la fecha nueva', () async {
      final input = AlbumInput.fromAlbum(original)
          .copyWith(dateMode: AlbumDateMode.day);

      await viewModel().save(original, input);

      expect(repository.updates.single.$2.dates, (
        value: AlbumDates(DateTime(2026, 3, 12)),
      ));
    });

    test('403: solo el dueño', () async {
      repository.onUpdate = (_, _) async =>
          throw const ApiError(ApiErrorCode.albumPermissionDenied);

      final result = await viewModel().save(
        original,
        AlbumInput.fromAlbum(original).copyWith(name: 'Otro'),
      );

      expect(result, EditAlbumResult.failed);
      expect(state().errorMessage, 'Solo el dueño puede cambiar este álbum.');
    });

    test('404: el álbum ya no está', () async {
      repository.onUpdate = (_, _) async =>
          throw const ApiError(ApiErrorCode.notFound);

      final result = await viewModel().save(
        original,
        AlbumInput.fromAlbum(original).copyWith(name: 'Otro'),
      );

      expect(result, EditAlbumResult.gone);
      expect(state().errorMessage, isNull);
    });
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memories/repositories/albums_repository.dart';
import 'package:memories/repositories/api_error.dart';
import 'package:memories/repositories/descriptions_repository.dart';
import 'package:memories/view_models/albums/album_notice.dart';
import 'package:memories/view_models/albums/album_texts_view_model.dart';
import 'package:memories/view_models/albums/photo_arrangement_view_model.dart';
import 'package:memories/view_models/albums/text_arrangement_view_model.dart';
import 'package:memories/view_models/auth/session_notifier.dart';

import '../../views/app_router_test.dart' show FakeSessionNotifier;
import 'albums_fakes.dart';
import 'texts_fakes.dart';

const albumId = 'a1';

/// El orden de los textos sueltos (A5b, HU-48, RN-94): como el de las fotos.
void main() {
  late FakeDescriptionsRepository texts;

  Future<ProviderContainer> buildContainer() async {
    final container = ProviderContainer.test(
      overrides: [
        descriptionsRepositoryProvider.overrideWithValue(texts),
        albumsRepositoryProvider.overrideWithValue(FakeAlbumsRepository()),
        sessionProvider.overrideWith(
          () => FakeSessionNotifier(SessionStatus.signedIn),
        ),
      ],
    );
    container
      ..listen(albumTextsProvider(albumId), (_, _) {})
      ..listen(textArrangementProvider(albumId), (_, _) {});
    await container.read(albumTextsProvider(albumId).future);
    return container;
  }

  TextArrangementViewModel vm(ProviderContainer container) =>
      container.read(textArrangementProvider(albumId).notifier);

  TextArrangement stateOf(ProviderContainer container) =>
      container.read(textArrangementProvider(albumId));

  List<String> shown(ProviderContainer container) => [
    for (final text in stateOf(
      container,
    ).arrange(container.read(albumTextsProvider(albumId)).value!.items))
      text.id,
  ];

  setUp(() {
    texts = FakeDescriptionsRepository()
      ..onList = (_) async => DescriptionPage(
        items: [fakeText('a'), fakeText('b'), fakeText('c')],
        nextCursor: null,
      );
  });

  test('mover arma el borrador; volver al orden de antes lo quita', () async {
    final container = await buildContainer();

    vm(container).move(2, 0);
    expect(shown(container), ['c', 'a', 'b']);
    expect(stateOf(container).isDirty, isTrue);

    vm(container).move(0, 2);
    expect(stateOf(container).isDirty, isFalse);
    vm(container).move(0, 3);
    expect(stateOf(container).isDirty, isFalse);
  });

  test('descartar vuelve al orden guardado', () async {
    final container = await buildContainer();
    vm(container).move(2, 0);

    vm(container).discard();

    expect(shown(container), ['a', 'b', 'c']);
  });

  test('guardar pide todas las páginas y manda lo movido y después el '
      'resto', () async {
    texts.onList = (cursor) async => cursor == null
        ? DescriptionPage(
            items: [fakeText('a'), fakeText('b')],
            nextCursor: 'c1',
          )
        : DescriptionPage(items: [fakeText('c')], nextCursor: null);
    final container = await buildContainer();
    vm(container).move(1, 0);

    expect(await vm(container).save(), isTrue);

    expect(texts.arrangements.single.$1, albumId);
    expect(texts.arrangements.single.$2, ['b', 'a', 'c']);
    expect(stateOf(container).isDirty, isFalse);
    expect(shown(container), ['b', 'a']);
    expect(container.read(albumNoticeProvider)?.text, photoOrderSavedNotice);
  });

  test('sin announce no avisa: el pie avisa una vez al final (Pt6)', () async {
    final container = await buildContainer();
    vm(container).move(2, 0);

    await vm(container).save(announce: false);

    expect(container.read(albumNoticeProvider), isNull);
  });

  test('si alguien guardó otro orden mientras se pedían, empieza de '
      'nuevo', () async {
    var calls = 0;
    final container = await buildContainer();
    texts.onList = (cursor) async {
      calls++;
      if (calls == 1) throw const ApiError(ApiErrorCode.textOrderChanged);
      return DescriptionPage(
        items: [fakeText('a'), fakeText('b'), fakeText('c')],
        nextCursor: null,
      );
    };
    vm(container).move(2, 0);

    await vm(container).save();

    expect(texts.arrangements.single.$2, ['c', 'a', 'b']);
  });

  test('409 text_order_outdated: deja el borrador con el mensaje', () async {
    texts.onArrange = (_) async =>
        throw const ApiError(ApiErrorCode.textOrderOutdated);
    final container = await buildContainer();
    vm(container).move(2, 0);

    expect(await vm(container).save(), isFalse);

    expect(stateOf(container).draftIds, ['c', 'a', 'b']);
    expect(stateOf(container).errorMessage, textsChangedWhileArranging);
    expect(stateOf(container).isSaving, isFalse);
  });

  test('403: avisa y quita el borrador', () async {
    texts.onArrange = (_) async =>
        throw const ApiError(ApiErrorCode.albumPermissionDenied);
    final container = await buildContainer();
    vm(container).move(2, 0);

    await vm(container).save();

    expect(stateOf(container).isDirty, isFalse);
    expect(container.read(albumNoticeProvider)?.text, cannotArrangeTextsNotice);
  });

  test('sin conexión: mensaje general y el borrador sigue', () async {
    texts.onArrange = (_) async => throw const ApiError(ApiErrorCode.network);
    final container = await buildContainer();
    vm(container).move(2, 0);

    await vm(container).save();

    expect(stateOf(container).isDirty, isTrue);
    expect(stateOf(container).errorMessage, isNotNull);
  });

  test('sin cambios, guardar no llama a la API', () async {
    final container = await buildContainer();

    expect(await vm(container).save(), isTrue);

    expect(texts.arrangements, isEmpty);
  });
}
